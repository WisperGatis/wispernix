#!/usr/bin/env python3
"""Render the pixel-art emblem with fastfetch categories in square boxes.

Usage: box.py <logo.txt> <config.jsonc> <fastfetch-binary> [noctalia-theme.jsonc]

The logo uses $1 placeholders, filled from the Noctalia theme's logo.color.1,
so the emblem follows matugen/Noctalia colors.

Layout: fastfetch's output is split at each separator line into groups, and
each group becomes its own rounded box (software, then hardware, then the
palette box labelled "colors"). The keys (icon + name) sit inside the box,
their values are printed to the right of it.

fastfetch's config sets display.separator to U+2063 (an invisible separator),
which lets this script split each line into key and value.
"""
import json
import re
import subprocess
import sys

ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")
SEPARATOR_LINE = re.compile(r"^-{3,}$")
KEY_VALUE_MARK = "⁣"
COLORS_LABEL = "\U000f03d8 colors"  # nf-md-palette, matches the reference's palette icon
GAP = 4        # space between the logo and the key box
VALUE_GAP = 2  # space between the key box and the values


FALLBACK_LOGO_COLOR = "\x1b[31m"  # terminal palette red, if no theme is set


def logo_color(theme_path):
    """Logo color from the Noctalia fastfetch theme (logo.color.1), as truecolor.

    Falls back to the palette red when the theme file is missing or unreadable.
    """
    try:
        with open(theme_path, encoding="utf-8") as f:
            value = json.load(f)["logo"]["color"]["1"].lstrip("#")
        r, g, b = (int(value[i:i + 2], 16) for i in (0, 2, 4))
        return f"\x1b[38;2;{r};{g};{b}m"
    except (OSError, ValueError, KeyError, TypeError):
        return FALLBACK_LOGO_COLOR


def vis(s):
    return len(ANSI.sub("", s))


def dotify(palette_line):
    """Turn fastfetch's background swatches into small colored dots.

    Each swatch is a background-colored block (ESC[4Xm plus spaces); keep its
    color but draw a "●" in the foreground instead, as in the reference.
    """
    return re.sub(r"\x1b\[4([0-7])m +", lambda m: f"\x1b[3{m.group(1)}m● ", palette_line)


def trim_blank(lines):
    # Only drop truly empty lines: the palette row is spaces with background
    # colors, which look blank once ANSI codes are stripped but must be kept.
    while lines and not ANSI.sub("", lines[0]):
        lines = lines[1:]
    while lines and not ANSI.sub("", lines[-1]):
        lines = lines[:-1]
    return lines


def group_items(lines):
    """Turn one group of raw fastfetch lines into (key, value) pairs.

    Blank lines are dropped. Palette rows have no key, so only the first one
    is kept, labelled "colors"; fastfetch prints the palette as two rows and
    the reference shows one row of dots.
    """
    items = []
    palette_rows = 0
    for line in lines:
        if KEY_VALUE_MARK in line:
            key, value = line.split(KEY_VALUE_MARK, 1)
            items.append((key, value))
        elif ANSI.sub("", line):
            palette_rows += 1
            if palette_rows == 1:
                items.append((COLORS_LABEL, dotify(line)))
    return items


def split_groups(raw):
    """Split fastfetch output at separator lines into trimmed, non-empty groups."""
    groups, current = [], []
    for line in raw:
        if SEPARATOR_LINE.match(ANSI.sub("", line).strip()):
            groups.append(current)
            current = []
        else:
            current.append(line)
    groups.append(current)
    return [g for g in (trim_blank(g) for g in groups) if g]


def frame_row(content, key_width, value=""):
    pad = " " * (key_width - vis(content))
    return ("│ " + content + pad + " │", value)


def box_rows(items, key_width):
    """One rounded box around a group's keys.

    Returns (box_part, value_part) pairs; values sit outside the box.
    """
    width = key_width + 2
    rows = [("╭" + "─" * width + "╮", "")]
    rows += [frame_row(key, key_width, value) for key, value in items]
    rows.append(("╰" + "─" * width + "╯", ""))
    return rows


def main():
    logo_path, cfg, ff = sys.argv[1], sys.argv[2], sys.argv[3]
    theme = sys.argv[4] if len(sys.argv) > 4 else ""

    # The box draws the logo itself, so fastfetch's own logo is turned off.
    raw = subprocess.run(
        [ff, "-c", cfg, "--logo", "none", "--pipe", "false"],
        capture_output=True, text=True, check=True,
    ).stdout.splitlines()

    # One box per group; all boxes share one key width so the edges line up.
    groups = [items for items in (group_items(g) for g in split_groups(raw)) if items]
    key_width = max([vis(k) for items in groups for k, _ in items if k] or [0])

    rows = []
    for n, items in enumerate(groups):
        if n:
            rows.append(("", ""))  # gap between boxes
        rows += box_rows(items, key_width)

    with open(logo_path, encoding="utf-8") as f:
        logo = f.read().rstrip("\n").split("\n")
    color = logo_color(theme)
    logo = [line.replace("$1", color) for line in logo]
    logo_w = max(vis(l) for l in logo)

    out = []
    for i in range(max(len(logo), len(rows))):
        left = logo[i] if i < len(logo) else ""
        box, value = rows[i] if i < len(rows) else ("", "")
        line = left + " " * (logo_w - vis(left))
        if box:
            line += " " * GAP + box
        if value:
            line += " " * VALUE_GAP + value
        out.append(line)
    print("\n".join(out) + "\x1b[0m")


if __name__ == "__main__":
    main()
