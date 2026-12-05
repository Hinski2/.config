#!/usr/bin/env python3
"""Przełącza tryb dla hyprland.lua (nvidia / intel / desktop2).

Config Lua sam wybiera sekcje na podstawie pliku ~/.config/hypr/mode,
więc ten skrypt tylko zapisuje tryb i przeładowuje Hyprlanda.
"""
import os
import subprocess
import sys
from enum import Enum


class Mode(Enum):
    NVIDIA = "nvidia"
    INTEL = "intel"
    DESKTOP2 = "desktop2"
    # TODO: DESKTOP1, GAME, PRESENT (dopisz też wpis w MODES w hyprland.lua)


CONFIG_DIR = os.path.dirname(os.path.abspath(__file__))
MODE_FILE = os.path.join(CONFIG_DIR, "mode")


def main():
    valid = {m.value: m for m in Mode}
    if len(sys.argv) != 2 or sys.argv[1] not in valid:
        current = "?"
        if os.path.exists(MODE_FILE):
            with open(MODE_FILE) as f:
                current = f.read().strip()
        print(f"Usage: mode.py [{'|'.join(valid)}]   (current: {current})")
        sys.exit(1)

    mode = valid[sys.argv[1]]

    with open(MODE_FILE, "w") as f:
        f.write(mode.value + "\n")

    print(f"Switched Hyprland to {mode.value} config.")

    result = subprocess.run(["hyprctl", "reload"], capture_output=True, text=True)
    if result.returncode == 0:
        print("Hyprland reloaded.")
    else:
        print(f"hyprctl reload failed: {result.stderr.strip()}")


if __name__ == "__main__":
    main()
