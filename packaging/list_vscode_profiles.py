#!/usr/bin/env python3

# This file is part of the "Themes for vscode" project
# Copyright (C) 2024 Floris Robart <florobart.github@gmail.com>

"""
Prints the names of the VS Code profiles of the current user, one per line.

"code --install-extension" only installs an extension in the default profile, so
the theme must be installed once per profile with "code --profile <name> ...".
The default profile has no name: it is printed first, as an empty line.

Usage: list_vscode_profiles.py
"""

import json
import os


def get_vscode_storage_path():
    configuration_directory = os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")
    return os.path.join(configuration_directory, "Code", "User", "globalStorage", "storage.json")


def read_profile_names():
    try:
        with open(get_vscode_storage_path(), encoding="utf-8") as storage_file:
            storage = json.load(storage_file)
    except (OSError, ValueError):
        # VS Code was never started, or its storage is unreadable: only the default profile exists
        return []

    return [profile["name"] for profile in storage.get("userDataProfiles", [])]


def main():
    print("")

    for profile_name in read_profile_names():
        print(profile_name)


if __name__ == "__main__":
    main()
