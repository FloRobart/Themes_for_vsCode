#!/bin/bash

# This file is part of the "Themes for vscode" project
# Copyright (C) 2024 Floris Robart <florobart.github@gmail.com>

#
# Installs the "GitHub Dark Perso" theme in VS Code for the current user, on any Linux distribution.
# On Debian / Ubuntu, the .deb package does the same thing (see README.md).
#
# The theme is built as a small VS Code extension (see build.sh) and installed with
# "code --install-extension", the official way to add a theme to VS Code. VS Code also installs
# the GitHub Theme extension, declared as a dependency of the theme.
#
# The previous version of this script copied the theme inside the GitHub Theme extension and
# edited its package.json: the theme disappeared at every update of that extension.
#

set -uo pipefail

PROJECT_DIRECTORY="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_DIRECTORY
readonly PROFILE_LISTER="$PROJECT_DIRECTORY/packaging/list_vscode_profiles.py"


# Asks a yes / no question, succeeds when the answer is yes
ask_yes_no()
{
    local answer

    read -r -p "$1 (y/n) " answer
    [[ $answer =~ ^[yY]([eE][sS])?$ ]]
}

# Makes sure VS Code is installed, offers to install it with snap otherwise
ensure_vscode_is_installed()
{
    if command -v code > /dev/null; then
        echo "Visual Studio Code est déjà installé"
        return 0
    fi

    if ! ask_yes_no "Visual Studio Code n'est pas installé, voulez-vous l'installer avec snap ?"; then
        echo "Visual Studio Code ne sera pas installé"
        return 1
    fi

    sudo snap install code --classic && hash -r && return 0

    echo "Une erreur s'est produite lors de l'installation de Visual Studio Code" >&2
    return 1
}

# Builds the theme extension then installs it in every VS Code profile
install_theme()
{
    local vsix_path
    local profile_name

    if ! vsix_path="$("$PROJECT_DIRECTORY/build.sh" vsix)"; then
        echo "Une erreur s'est produite lors de la construction du thème" >&2
        return 1
    fi

    while IFS= read -r profile_name
    do
        install_theme_in_profile "$vsix_path" "$profile_name" || return 1
    done < <(python3 -I "$PROFILE_LISTER")
}

# Installs the theme extension in one VS Code profile ("" for the default profile)
install_theme_in_profile()
{
    local vsix_path="$1"
    local profile_name="$2"
    local profile_arguments=()

    if [[ -n $profile_name ]]; then
        profile_arguments=(--profile "$profile_name")
    fi

    echo "Installation du thème dans le profil VS Code « ${profile_name:-par défaut} »..."

    # --force reinstalls the theme after a modification of the colors, even with the same version number.
    # The standard input is closed because this command runs inside a "while read" loop.
    code "${profile_arguments[@]}" --install-extension "$vsix_path" --force < /dev/null && return 0

    echo "Une erreur s'est produite lors de l'installation du thème dans Visual Studio Code" >&2
    return 1
}


#======#
# Main #
#======#
main()
{
    ensure_vscode_is_installed || exit 1

    if ! ask_yes_no "Voulez-vous installer le thème personnalisé (et l'extension GitHub Theme dont il dépend) ?"; then
        echo "Le thème personnalisé ne sera pas installé"
        exit 0
    fi

    install_theme || exit 1

    echo "Installation réussie : relancez Visual Studio Code puis choisissez le thème « GitHub Dark Perso » (Ctrl+K Ctrl+T)"
}

main "$@"
