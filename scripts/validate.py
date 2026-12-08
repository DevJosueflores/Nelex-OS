#!/usr/bin/env python3
"""Validate the Nelex OS scaffold locally. No ISO download, no build.

Checks structure, kickstart sections, overlay identity files, JSON/SVG/PNG
assets, the local home page, and that build.sh parses. Exit 1 on any failure.
"""
import json
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FAILURES = []


def check(cond, label):
    print(("ok   " if cond else "FAIL ") + label)
    if not cond:
        FAILURES.append(label)


def png_info(path):
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    width = int.from_bytes(data[16:20], "big")
    height = int.from_bytes(data[20:24], "big")
    color_type = data[25]  # 6 = RGBA (transparent), 2 = RGB
    return width, height, color_type


# Required files
required = [
    "README.md", "docs/ARCHITECTURE.md", "docs/VISUAL-SPEC.md",
    "docs/TEST-PLAN.md", "docs/SOURCES.md",
    "kickstart/nelex-os.ks.tmpl", "scripts/build.sh",
    "scripts/generate_assets.py",
    "overlay/usr/lib/nelex/os-release",
    "overlay/etc/plymouth/plymouthd.conf",
    "overlay/usr/share/plymouth/themes/nelex/nelex.plymouth",
    "overlay/usr/share/plymouth/themes/nelex/nelex.script",
    "overlay/usr/share/plymouth/themes/nelex/logo.png",
    "overlay/etc/xdg/kdeglobals",
    "overlay/etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc",
    "overlay/etc/skel/.config/autostart/nelex-home.desktop",
    "overlay/etc/skel/Desktop/README.txt",
    "overlay/etc/skel/Pentest/README.txt",
    "overlay/usr/share/nelex/home/index.html",
    "overlay/usr/share/nelex/branding/logo.png",
    "overlay/usr/share/nelex/branding/wallpaper.png",
    "overlay/usr/share/wallpapers/Nelex/contents/images/1920x1080.png",
    "overlay/usr/share/icons/hicolor/scalable/apps/nelex-logo.svg",
    "overlay/etc/brave/policies/managed/nelex.json",
    "docs/PENTEST.md",
    "packaging/nelex-pentest.spec",
    "overlay/usr/bin/nelex-pentest",
    "overlay/usr/share/applications/nelex-pentest-lab.desktop",
]
for rel in required:
    check((ROOT / rel).is_file(), f"exists: {rel}")
check((ROOT / "overlay/etc/skel/Desktop/Documents").is_dir(),
      "exists: overlay/etc/skel/Desktop/Documents/")
check((ROOT / "overlay/etc/skel/Desktop/Pentest").is_dir(),
      "exists: overlay/etc/skel/Desktop/Pentest/")

# Kickstart template sanity
ks = (ROOT / "kickstart/nelex-os.ks.tmpl").read_text()
for token in ["__NELEX_OVERLAY_B64__", "%packages", "%post", "%end",
              "@kde-desktop", "livesys-scripts", "anaconda-live",
              "plasma-login-manager", "brave-browser", "quiet splash",
              "repo=fedora-45", "updates-released-f45"]:
    check(token in ks, f"kickstart contains: {token}")
check(ks.count("%end") >= 2, "kickstart sections closed (%end x2)")

# Identity content
osrel = (ROOT / "overlay/usr/lib/nelex/os-release").read_text()
check('NAME="Nelex OS"' in osrel and "ID=nelex" in osrel,
      "os-release identifies Nelex OS")
plymouth = (ROOT / "overlay/usr/share/plymouth/themes/nelex/nelex.script").read_text()
check("SetBackgroundTopColor(1.0, 1.0, 1.0)" in plymouth,
      "Plymouth background is white")
check("Theme=nelex" in (ROOT / "overlay/etc/plymouth/plymouthd.conf").read_text(),
      "Plymouth default theme is nelex")

home = (ROOT / "overlay/usr/share/nelex/home/index.html").read_text()
for token in ["NELEX OS", "Documentation", "Downloads", "Community",
              "Pentest Lab", "Search the web or enter address"]:
    check(token in home, f"home page contains: {token}")

policy = json.loads(
    (ROOT / "overlay/etc/brave/policies/managed/nelex.json").read_text())
check(policy.get("HomepageLocation", "").endswith("/nelex/home/index.html"),
      "Brave policy homepage is the local Nelex home")

# Assets
logo = png_info(ROOT / "overlay/usr/share/nelex/branding/logo.png")
check(logo is not None and logo[2] == 6, f"logo PNG transparent RGBA {logo}")
wall = png_info(ROOT / "overlay/usr/share/wallpapers/Nelex/contents/images/1920x1080.png")
check(wall is not None and wall[:2] == (1920, 1080), f"wallpaper PNG 1920x1080 {wall}")
try:
    ET.parse(ROOT / "overlay/usr/share/icons/hicolor/scalable/apps/nelex-logo.svg")
    check(True, "launcher icon SVG is well-formed XML")
except ET.ParseError:
    check(False, "launcher icon SVG is well-formed XML")

# Panel config carries the reference launchers
panel = (ROOT / "overlay/etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc").read_text()
for token in ["org.kde.plasma.kickoff", "icon=nelex-logo", "brave-browser.desktop",
              "org.kde.dolphin.desktop", "org.kde.konsole.desktop",
              "systemsettings.desktop", "org.kde.plasma.systemtray",
              "org.kde.plasma.digitalclock", "1920x1080.png"]:
    check(token in panel, f"panel/desktop config contains: {token}")

# Pentest layers: essentials verified for Nelex OS 45.0, heavy tools off-ISO
pentest_doc = (ROOT / "docs/PENTEST.md").read_text()
for token in ["nmap", "tcpdump", "hydra", "whatweb", "wireshark",
              "aircrack-ng", "hashcat", "fora da ISO"]:
    check(token in pentest_doc, f"PENTEST.md contains: {token}")
spec = (ROOT / "packaging/nelex-pentest.spec").read_text()
check("nelex-pentest" in spec and "essentials" in spec and "full" in spec,
      "metapackage spec defines essentials + full")
check("wireshark" not in ks and "hashcat" not in ks,
      "kickstart does not preinstall heavy pentest tools (ISO ceiling)")
mode = (ROOT / "overlay/usr/bin/nelex-pentest").stat().st_mode
check(mode & 0o111 == 0o111 and mode & 0o444 == 0o444,
      f"nelex-pentest is world-readable/executable in overlay ({oct(mode)[-3:]})")

# build.sh and nelex-pentest parse
for script in ["scripts/build.sh", "overlay/usr/bin/nelex-pentest"]:
    r = subprocess.run(["bash", "-n", str(ROOT / script)],
                       capture_output=True, text=True)
    check(r.returncode == 0, f"{script} passes bash -n")

print()
if FAILURES:
    print(f"VALIDATION FAILED: {len(FAILURES)} problem(s)")
    sys.exit(1)
print("VALIDATION PASSED")
