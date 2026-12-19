#!/usr/bin/env python3
"""Writes Modules/Sources/DesignSystem/Resources/Colors.xcassets from the
colour tokens in the Paper file "engineering management control centre".
Edit TOKENS to match Paper, then run: scripts/generate-colors.py"""
import json, pathlib

# name: (light, dark) — Paper tokens --color-<name> and --color-<name>-dark
TOKENS = {
    "Surface": ("FFFFFF", "14191F"),
    "Sidebar": ("EFF2F4", "0F1419"),
    "Subtle": ("F6F8F9", "1B222A"),
    "Line": ("E0E5E9", "2C353F"),
    "Ink": ("111A22", "EEF2F5"),
    "Slate": ("566470", "A3B1BE"),
    "Navy": ("1D3F72", "93B5EE"),
    "NavyTint": ("E5ECF5", "1F2D43"),
    "Red": ("B3261E", "FF938A"),
    "RedTint": ("FBEAE9", "3D201E"),
    "Amber": ("8A5300", "EDB760"),
    "AmberTint": ("FBF0DC", "3A2C13"),
    "Green": ("1F6B47", "74D29C"),
    "OnAccent": ("FFFFFF", "FFFFFF"),
    "AccentFill": ("1D3F72", "2F5C9E"),
    "ControlBorder": ("7F8B96", "6E7C8A"),
}

def color(hex_value):
    r, g, b = (int(hex_value[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return {"color-space": "srgb", "components": {
        "red": f"{r:.3f}", "green": f"{g:.3f}", "blue": f"{b:.3f}", "alpha": "1.000"}}

root = pathlib.Path(__file__).resolve().parent.parent / "Modules/Sources/DesignSystem/Resources/Colors.xcassets"
root.mkdir(parents=True, exist_ok=True)
info = {"info": {"author": "xcode", "version": 1}}
(root / "Contents.json").write_text(json.dumps(info, indent=2) + "\n")
for name, (light, dark) in TOKENS.items():
    folder = root / f"{name}.colorset"
    folder.mkdir(exist_ok=True)
    contents = {"colors": [
        {"color": color(light), "idiom": "universal"},
        {"appearances": [{"appearance": "luminosity", "value": "dark"}], "color": color(dark), "idiom": "universal"},
    ], **info}
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")
print(f"Wrote {len(TOKENS)} colours to {root}")
