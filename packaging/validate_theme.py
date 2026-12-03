#!/usr/bin/env python3

# This file is part of the "Themes for vscode" project
# Copyright (C) 2024 Floris Robart <florobart.github@gmail.com>

"""
Checks that a VS Code color theme file only contains valid colors.

VS Code silently ignores an invalid color (for example "75B6FF" without the
leading "#"), so this kind of mistake is invisible until someone notices the
wrong color on screen. Running this check before each build catches it early.

Usage: validate_theme.py <theme.json>
"""

import json
import re
import sys


# VS Code accepts #RGB, #RGBA, #RRGGBB and #RRGGBBAA.
HEXADECIMAL_COLOR_PATTERN = re.compile(r"^#([0-9a-fA-F]{3,4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$")
TOKEN_COLOR_SETTING_NAMES = ("foreground", "background")


def is_valid_color(value):
    return isinstance(value, str) and HEXADECIMAL_COLOR_PATTERN.match(value) is not None


def find_invalid_workbench_colors(theme):
    return [
        f'colors."{color_name}" = {color_value!r}'
        for color_name, color_value in theme.get("colors", {}).items()
        if not is_valid_color(color_value)
    ]


def find_invalid_token_colors(theme):
    errors = []

    for rule_index, rule in enumerate(theme.get("tokenColors", [])):
        settings = rule.get("settings", {})

        for setting_name in TOKEN_COLOR_SETTING_NAMES:
            if setting_name in settings and not is_valid_color(settings[setting_name]):
                errors.append(f"tokenColors[{rule_index}].settings.{setting_name} = {settings[setting_name]!r}")

    return errors


def main():
    if len(sys.argv) != 2:
        print(__doc__.strip(), file=sys.stderr)
        return 2

    theme_path = sys.argv[1]

    with open(theme_path, encoding="utf-8") as theme_file:
        theme = json.load(theme_file)

    errors = find_invalid_workbench_colors(theme) + find_invalid_token_colors(theme)

    for error in errors:
        print(f"{theme_path}: invalid color: {error}", file=sys.stderr)

    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
