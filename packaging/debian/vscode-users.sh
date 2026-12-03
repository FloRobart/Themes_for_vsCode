# This file is part of the "Themes for vscode" project
# Copyright (C) 2024 Floris Robart <florobart.github@gmail.com>

#
# Helpers shared by the "postinst" and "prerm" scripts of the Debian package.
# This file is sourced by those scripts, it is not meant to be executed.
#
# VS Code extensions are installed per user (in ~/.vscode/extensions) and per
# VS Code profile, so the package runs the VS Code command line tool as each
# user concerned, once for each of their profiles. The users concerned are:
#   - the user who launched the installation (through sudo or pkexec);
#   - every local user who already uses VS Code (has a ~/.vscode directory).
# Network accounts (LDAP...) cannot be listed, they are only handled when they
# launch the installation themselves.
#

readonly PACKAGE_NAME="vscode-theme-github-dark-perso"
readonly PACKAGE_DATA_DIRECTORY="/usr/share/$PACKAGE_NAME"
readonly THEME_EXTENSION_ID="florobart.github-dark-perso"
readonly THEME_VSIX_PATH="$PACKAGE_DATA_DIRECTORY/github-dark-perso.vsix"
readonly PROFILE_LISTER_PATH="$PACKAGE_DATA_DIRECTORY/list_vscode_profiles.py"

# Range of the regular (human) accounts, as defined by default in /etc/login.defs
readonly FIRST_REGULAR_USER_ID=1000
readonly LAST_REGULAR_USER_ID=59999


print_warning()
{
    echo "$PACKAGE_NAME : attention : $*" >&2
}

# Prints a name to display for a VS Code profile, the default profile having no name
print_profile_label()
{
    echo "${1:-par défaut}"
}


#===========================#
# VS Code command line tool #
#===========================#

# Prints the path of the VS Code command line tool, installed with apt or with snap
find_vscode_cli()
{
    for candidate_path in /usr/bin/code /snap/bin/code
    do
        if [ -x "$candidate_path" ]; then
            echo "$candidate_path"
            return 0
        fi
    done

    return 1
}

# Runs a command as the given user, with their home directory
run_as_user()
{
    local user_name="$1"
    local user_home
    shift

    user_home="$(getent passwd "$user_name" | cut -d : -f 6)"

    # Run from "/" because the current directory of dpkg may not be readable by the user
    (cd / && runuser -u "$user_name" -- env HOME="$user_home" "$@")
}

# Runs the VS Code command line tool as the given user, in the given profile ("" for the default profile).
# The standard input is closed because these commands run inside "while read" loops.
run_vscode_as_user()
{
    local user_name="$1"
    local profile_name="$2"
    local vscode_cli
    shift 2

    vscode_cli="$(find_vscode_cli)" || return 1

    if [ -z "$profile_name" ]; then
        run_as_user "$user_name" "$vscode_cli" "$@" < /dev/null
        return
    fi

    run_as_user "$user_name" "$vscode_cli" --profile "$profile_name" "$@" < /dev/null
}

# Prints the VS Code profiles of the given user, one per line (an empty line for the default profile)
list_vscode_profiles()
{
    run_as_user "$1" python3 -I "$PROFILE_LISTER_PATH" 2> /dev/null && return 0

    print_warning "impossible de lire les profils VS Code de $1, seul le profil par défaut sera modifié"
    echo ""
}


#==============#
# Target users #
#==============#

# Prints the users whose VS Code must be updated, one per line, without duplicates
list_target_users()
{
    {
        print_invoking_user
        print_local_vscode_users
    } | grep -v -x -e "" -e "root" | sort -u
}

# Prints the login name of the user who launched the installation, when it is known
print_invoking_user()
{
    if [ -n "${SUDO_USER:-}" ]; then
        echo "$SUDO_USER"
        return 0
    fi

    if [ -n "${PKEXEC_UID:-}" ]; then
        getent passwd "$PKEXEC_UID" | cut -d : -f 1
    fi
}

# Prints every local regular user who already has a VS Code directory in their home
print_local_vscode_users()
{
    getent passwd | while IFS=: read -r user_name _password user_id _group_id _comment user_home _shell
    do
        if [ "$user_id" -ge "$FIRST_REGULAR_USER_ID" ] && [ "$user_id" -le "$LAST_REGULAR_USER_ID" ] && [ -d "$user_home/.vscode" ]; then
            echo "$user_name"
        fi
    done
}
