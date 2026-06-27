#!/usr/bin/env python3
"""Generate app icon PNG files for It's in Hà Nội"""
import struct
import zlib
import os


def create_png(width, height, bg_color, text_pixels=None):
    """Create a simple PNG with background color."""
    r, g, b = bg_color
    raw_data = b""
    for y in range(height):
        raw_data += b"\x00"  # filter: none
        for x in range(width):
            raw_data += struct.pack("BBB", r, g, b)

    def chunk(chunk_type, data):
        c = chunk_type + data
        crc = struct.pack(">I", zlib.crc32(c) & 0xFFFFFFFF)
        return struct.pack(">I", len(data)) + c + crc

    signature = b"\x89PNG\r\n\x1a\n"
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    compressed = zlib.compress(raw_data)

    return (
        signature
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", compressed)
        + chunk(b"IEND", b"")
    )


def create_icon_with_circle(size, bg_color=(212, 36, 42)):
    """Create an icon with the Hà Nội red background and a white circle with HN text pattern."""
    r, g, b = bg_color
    raw_data = b""
    cx, cy = size // 2, size // 2
    outer_r = int(size * 0.35)
    inner_r = int(size * 0.30)

    # Simple "H" letter pattern
    h_left = int(size * 0.35)
    h_right = int(size * 0.65)
    h_mid_top = int(size * 0.45)
    h_mid_bot = int(size * 0.55)
    h_top = int(size * 0.30)
    h_bot = int(size * 0.70)
    bar_w = int(size * 0.06)

    for y in range(size):
        raw_data += b"\x00"
        for x in range(size):
            dist = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5

            # White circle border
            if outer_r - 2 <= dist <= outer_r + 2:
                raw_data += struct.pack("BBB", 255, 255, 255)
            # "H" letter (white on red)
            elif (
                (h_top <= y <= h_bot and h_left - bar_w <= x <= h_left + bar_w)
                or (h_top <= y <= h_bot and h_right - bar_w <= x <= h_right + bar_w)
                or (h_mid_top <= y <= h_mid_bot and h_left <= x <= h_right)
            ):
                raw_data += struct.pack("BBB", 255, 255, 255)
            else:
                raw_data += struct.pack("BBB", r, g, b)

    def chunk(chunk_type, data):
        c = chunk_type + data
        crc = struct.pack(">I", zlib.crc32(c) & 0xFFFFFFFF)
        return struct.pack(">I", len(data)) + c + crc

    signature = b"\x89PNG\r\n\x1a\n"
    ihdr = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    compressed = zlib.compress(raw_data)

    return (
        signature
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", compressed)
        + chunk(b"IEND", b"")
    )


if __name__ == "__main__":
    icons_dir = os.path.join(os.path.dirname(__file__), "assets", "icons")
    os.makedirs(icons_dir, exist_ok=True)

    # Main app icon (1024x1024)
    print("Generating app_icon.png (1024x1024)...")
    icon = create_icon_with_circle(1024)
    with open(os.path.join(icons_dir, "app_icon.png"), "wb") as f:
        f.write(icon)

    # Adaptive foreground (1024x1024) — same as main
    print("Generating app_icon_foreground.png (1024x1024)...")
    with open(os.path.join(icons_dir, "app_icon_foreground.png"), "wb") as f:
        f.write(icon)

    print("Done! Icons generated in assets/icons/")
