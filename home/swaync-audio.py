import json
import os
import subprocess
import sys
from collections import Counter


def available_devices(kind):
    output = subprocess.check_output(
        ["pactl", "--format=json", "list", f"{kind}s"],
        text=True,
        env={**os.environ, "LC_ALL": "C"},
    )
    devices = []
    for device in json.loads(output):
        if kind == "source" and (
            device["name"].endswith(".monitor") or device.get("monitor_of_sink")
        ):
            continue
        if any(
            port["name"] == device.get("active_port")
            and port["availability"] == "not available"
            for port in device.get("ports", [])
        ):
            continue
        devices.append(device)
    return devices


def notify(message):
    subprocess.run(["notify-send", "--", "Audio devices", message], check=False)


def pick_device(kind, label):
    devices = available_devices(kind)
    if not devices:
        notify(f"No available {label.lower()} devices.")
        return

    default = subprocess.check_output(["pactl", f"get-default-{kind}"], text=True).strip()
    descriptions = [" ".join(device["description"].split()) for device in devices]
    names = [
        " ".join(device.get("properties", {}).get("node.nick", "").split()) or description
        for device, description in zip(devices, descriptions)
    ]
    counts = Counter(names)
    rows = []
    for device, name, description in zip(devices, names, descriptions):
        title = description if counts[name] > 1 else name
        marker = "✓ " if device["name"] == default else ""
        rows.append(f"{marker}{title}")

    # The control center grabs the keyboard while it is open.
    subprocess.run(["swaync-client", "--close-panel"], check=True)
    result = subprocess.run(
        [
            "wofi", "--dmenu", "--no-custom-entry", "--define", "dmenu-print_line_num=true",
            "--cache-file", "/dev/null", "--width", "520", "--height", "240", "--prompt", label,
        ],
        input="\n".join(rows) + "\n",
        capture_output=True,
        text=True,
    )
    selection = result.stdout.strip()
    if result.returncode != 0:
        if result.returncode != 1 or result.stderr:
            print(result.stderr, file=sys.stderr)
            notify("Could not open the device picker.")
        return
    if not selection.isdecimal() or int(selection) >= len(devices):
        notify("Could not read the selected device.")
        return

    name = devices[int(selection)]["name"]
    if not any(device["name"] == name for device in available_devices(kind)):
        notify("The selected device is no longer available.")
        return
    subprocess.run(["pactl", f"set-default-{kind}", name], check=True)


if __name__ == "__main__":
    kind, = sys.argv[1:]
    label = {"sink": "Output", "source": "Microphone"}[kind]
    try:
        pick_device(kind, label)
    except (OSError, subprocess.CalledProcessError, json.JSONDecodeError) as error:
        print(error, file=sys.stderr)
        notify(f"Could not select a default {label.lower()} device.")
