#!/usr/bin/env python3
"""Print a monitors.xml that keeps the laptop screen at 100 % in GDM.

GNOME otherwise enlarges the login screen by itself on dense screens.
"""
import glob
import sys


def describe(edid):
    code = edid[8] << 8 | edid[9]
    vendor = "".join(chr(64 + (code >> shift & 31)) for shift in (10, 5, 0))
    product = f"0x{edid[11] << 8 | edid[10]:04x}"
    serial = f"0x{int.from_bytes(edid[12:16], 'little'):08x}"
    for start in range(54, 126, 18):  # names, when the screen gives them
        block = edid[start:start + 18]
        if block[:3] == b"\0\0\0" and block[3] in (0xFC, 0xFF):
            text = block[5:].split(b"\n")[0].decode("ascii", "replace").strip()
            if block[3] == 0xFC:
                product = text or product
            else:
                serial = text or serial

    # First detailed timing: the native mode
    t = edid[54:72]
    clock = (t[1] << 8 | t[0]) * 10000
    width, hblank = t[2] | (t[4] & 0xF0) << 4, t[3] | (t[4] & 0x0F) << 8
    height, vblank = t[5] | (t[7] & 0xF0) << 4, t[6] | (t[7] & 0x0F) << 8
    return vendor, product, serial, width, height, clock / ((width + hblank) * (height + vblank))


def config(connector, vendor, product, serial, width, height, rate):
    return f"""<monitors version="2">
  <configuration>
    <layoutmode>logical</layoutmode>
    <logicalmonitor>
      <x>0</x>
      <y>0</y>
      <scale>1</scale>
      <primary>yes</primary>
      <monitor>
        <monitorspec>
          <connector>{connector}</connector>
          <vendor>{vendor}</vendor>
          <product>{product}</product>
          <serial>{serial}</serial>
        </monitorspec>
        <mode>
          <width>{width}</width>
          <height>{height}</height>
          <rate>{rate:.3f}</rate>
        </mode>
      </monitor>
    </logicalmonitor>
  </configuration>
</monitors>"""


if __name__ == "__main__":
    for path in sorted(glob.glob("/sys/class/drm/card*-eDP-*/edid")):
        with open(path, "rb") as f:
            edid = f.read()
        if len(edid) >= 128:
            print(config(path.split("/")[-2].split("-", 1)[1], *describe(edid)))
            break
    else:
        sys.exit("No laptop screen found")
