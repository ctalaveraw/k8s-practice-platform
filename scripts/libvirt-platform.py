#!/usr/bin/env python3

"""Configure or verify persistent libvirt platform resources."""

# Use standard-library tools only.
import argparse
import ipaddress
import json
import re
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

from pathlib import Path


# Raise an explicit error whenever an invariant fails.
def require(condition, message):
    if not condition:
        raise ValueError(message)


# Run a command and reject unsuccessful execution.
def run(*args):
    result = subprocess.run(
        args,
        check=True,
        text=True,
        capture_output=True,
    )

    return result.stdout.strip()


# Always operate against the system libvirt instance.
def virsh(*args):
    return run("virsh", "-c", "qemu:///system", *args)


# Retrieve resource names without parsing formatted tables.
def names(kind, *options):
    return set(
        virsh(f"{kind}-list", "--name", *options).splitlines()
    )


# Retrieve and parse an existing libvirt XML definition.
def definition(kind, name, inactive=False):
    options = ["--inactive"] if inactive else []

    return ET.fromstring(
        virsh(f"{kind}-dumpxml", *options, name)
    )


# Determine whether two directory trees overlap.
def overlapping_paths(first, second):
    return (
        first == second
        or first in second.parents
        or second in first.parents
    )


# Verify the type and location of an existing storage pool.
def verify_pool(xml, path):
    require(
        xml.get("type") == "dir",
        "Existing storage pool is not directory-backed.",
    )

    require(
        xml.findtext("target/path") == str(path),
        "Existing storage pool points to an unexpected directory.",
    )


# Reject directories owned by another storage pool.
def check_pool_conflicts(name, path):
    for other in names("pool", "--all") - {name}:

        # Inspect the other pool's configuration.
        xml = definition("pool", other)

        # Only compare filesystem-backed pool directories.
        if xml.get("type") not in {"dir", "fs", "netfs"}:
            continue

        target = xml.findtext("target/path")

        # Refuse overlapping storage ownership.
        if target:
            require(
                not overlapping_paths(
                    path,
                    Path(target).resolve(),
                ),
                f"Storage path overlaps existing pool: {other}",
            )


# Extract an IPv4 interface from a libvirt IP definition.
def ipv4_interface(element):

    # Libvirt supports either a netmask or a prefix length.
    mask = element.get("netmask") or element.get("prefix")

    return ipaddress.IPv4Interface(
        f"{element.get('address')}/{mask}"
    )


# Extract the network attributes owned by our platform.
def network_signature(xml):

    forward = xml.find("forward")
    bridge = xml.find("bridge")
    addresses = xml.findall("ip")

    # Require the expected simple NAT network structure.
    require(forward is not None, "Missing forwarding definition.")
    require(bridge is not None, "Missing bridge definition.")
    require(len(addresses) == 1, "Expected one IPv4 network.")

    # Extract the DHCP allocation ranges.
    ranges = tuple(
        (item.get("start"), item.get("end"))
        for item in addresses[0].findall("dhcp/range")
    )

    # Compare relevant semantics rather than generated XML fields.
    return (
        forward.get("mode"),
        bridge.get("name"),
        ipv4_interface(addresses[0]),
        ranges,
    )


# Reject subnet or bridge collisions on the host.
def check_network_conflicts(name, expected, active):

    _, bridge, interface, _ = network_signature(expected)
    subnet = interface.network

    # Inspect existing host routes using structured JSON.
    routes = json.loads(
        run("ip", "-j", "-4", "route", "show", "table", "all")
    )

    for route in routes:

        destination = route.get("dst", "default")

        # A default route is not a competing local subnet.
        if destination == "default":
            continue

        # An already verified active network owns its own routes.
        if active and route.get("dev") == bridge:
            continue

        existing = ipaddress.IPv4Network(
            destination,
            strict=False,
        )

        require(
            not subnet.overlaps(existing),
            f"Platform subnet overlaps host route: {existing}",
        )

    # Reject accidental reuse of an existing interface.
    links = json.loads(run("ip", "-j", "link", "show"))
    interfaces = {link["ifname"] for link in links}

    require(
        active or bridge not in interfaces,
        f"Bridge already exists outside the platform: {bridge}",
    )

    # Inspect other libvirt networks, including inactive networks.
    for other in names("net", "--all") - {name}:

        xml = definition("net", other)

        # Reject another network using the desired bridge.
        other_bridge = xml.find("bridge")

        require(
            other_bridge is None
            or other_bridge.get("name") != bridge,
            f"Bridge belongs to existing network: {other}",
        )

        # Reject another network claiming the desired subnet.
        for address in xml.findall("ip"):

            if address.get("family") == "ipv6":
                continue

            require(
                not subnet.overlaps(ipv4_interface(address).network),
                f"Subnet overlaps existing network: {other}",
            )

# Validate rendered network XML against the native libvirt schema.
def validate_network_xml(xml_text):

    # Create a temporary XML file that is automatically cleaned up.
    with tempfile.NamedTemporaryFile(
        mode="w",
        suffix=".xml",
    ) as temporary:

        # Write the supplied XML string into the temporary file.
        temporary.write(xml_text)

        # Ensure buffered data is written before another process reads it.
        temporary.flush()

        # Invoke the native libvirt XML schema validator.
        run("virt-xml-validate", temporary.name, "network")

# Define a missing network from native XML.
def define_network(xml_text):

    # Stage the rendered definition in a private temporary file.
    with tempfile.NamedTemporaryFile(
        mode="w",
        suffix=".xml",
    ) as temporary:

        temporary.write(xml_text)
        temporary.flush()

        virsh("net-define", temporary.name)

# Validate rendered network XML against the native libvirt schema.
def validate_network_xml(xml_text):

    # Create a temporary file for the rendered XML definition.
    with tempfile.NamedTemporaryFile(
        mode="w",
        suffix=".xml",
    ) as temporary:

        # Write the rendered network configuration.
        temporary.write(xml_text)

        # Flush buffered content before invoking the validator.
        temporary.flush()

        # Validate the definition using libvirt's native schema.
        run("virt-xml-validate", temporary.name, "network")

# Reconcile or verify the requested resource.
def main():

    # Define the supported command-line operations.
    parser = argparse.ArgumentParser()

    parser.add_argument("operation", choices=["ensure", "verify"])
    parser.add_argument("kind", choices=["pool", "net"])
    parser.add_argument("name")
    parser.add_argument("path", nargs="?")

    args = parser.parse_args()

    # Reject invalid resource names.
    require(
        re.fullmatch(r"[A-Za-z0-9_-]+", args.name),
        "Invalid libvirt resource name.",
    )

    # Determine whether changes are authorized.
    ensure = args.operation == "ensure"
    kind = args.kind
    name = args.name

    # Discover current state before performing any mutation.
    exists = name in names(kind, "--all")
    active = name in names(kind)
    changed = False

    # Never adopt an existing transient resource.
    if exists:
        require(
            name in names(kind, "--all", "--persistent"),
            "Existing resource is not persistent.",
        )

    # Verification must not create missing resources.
    require(
        ensure or exists,
        f"Required {kind} does not exist: {name}",
    )

    if kind == "pool":

        # Require an explicit, absolute storage directory.
        require(args.path is not None, "Storage path is required.")

        path = Path(args.path)

        require(
            path.is_absolute() and path.resolve() == path,
            "Storage path must be absolute and contain no symlinks.",
        )

        # Check ownership against all other storage pools.
        check_pool_conflicts(name, path)

        if exists:

            # Validate persistent and current pool configuration.
            verify_pool(definition(kind, name, inactive=True), path)
            verify_pool(definition(kind, name), path)

            require(path.is_dir(), "Storage directory is missing.")

        else:

            # Do not adopt an unrelated nonempty directory.
            if path.exists():
                require(
                    path.is_dir() and not any(path.iterdir()),
                    "Unregistered storage directory is not empty.",
                )
            else:
                path.mkdir(mode=0o711)

            # Define the pool without formatting any storage.
            virsh(
                "pool-define-as",
                name,
                "dir",
                "--target",
                str(path),
            )

            changed = True

    else:

        # Read the rendered network XML supplied by Ansible.
        xml_text = sys.stdin.read()

        # Validate the XML against libvirt's native network schema.
        validate_network_xml(xml_text)

        # Parse the validated XML into a structured Python object.
        expected = ET.fromstring(xml_text)

        require(
            expected.findtext("name") == name,
            "Network definition name does not match configuration.",
        )

        # Require existing network configuration to match.
        if exists:
            require(
                network_signature(
                    definition(kind, name, inactive=True)
                )
                == network_signature(expected),
                "Persistent network configuration differs.",
            )

            require(
                network_signature(definition(kind, name))
                == network_signature(expected),
                "Current network configuration differs.",
            )

        # Check host routes and existing network definitions.
        check_network_conflicts(name, expected, active)

        # Only define the network when it is missing.
        if not exists:
            define_network(xml_text)
            changed = True

    # Activate the resource only when explicitly authorized.
    if not active:

        require(ensure, f"Resource is inactive: {name}")

        virsh(f"{kind}-start", name)
        changed = True

    # Enable persistent automatic activation when necessary.
    if name not in names(kind, "--all", "--autostart"):

        require(ensure, f"Autostart is disabled: {name}")

        virsh(f"{kind}-autostart", name)
        changed = True

    # Report whether Ansible should record a change.
    print("CHANGED" if changed else "OK")


# Provide readable failures instead of ignoring command errors.
if __name__ == "__main__":
    try:
        main()

    except subprocess.CalledProcessError as error:
        sys.exit(f"[ERROR] {error.stderr or error}")

    except (OSError, ValueError, ET.ParseError) as error:
        sys.exit(f"[ERROR] {error}")
