#!/bin/bash

# This file is part of the "Themes for vscode" project
# Copyright (C) 2024 Floris Robart <florobart.github@gmail.com>

#
# Builds the theme packages into the "dist" directory:
#   - a VS Code extension (.vsix), installable on any system with "code --install-extension";
#   - a Debian package (.deb), which installs that extension for the users of the computer.
#
# Usage: ./build.sh [vsix|deb]
#   vsix : build only the VS Code extension
#   deb  : build the VS Code extension and the Debian package (default)
#
# The paths of the built files are printed on the standard output, the logs on the error output.
#
# Requirements: python3 (and dpkg-deb for the Debian package), both installed by default on Debian / Ubuntu.
#

set -euo pipefail

# Every built file must be readable by everyone, as required in a Debian package
umask 022


#=======#
# Paths #
#=======#
PROJECT_DIRECTORY="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_DIRECTORY
readonly BUILD_DIRECTORY="$PROJECT_DIRECTORY/build"
readonly DIST_DIRECTORY="$PROJECT_DIRECTORY/dist"

readonly THEME_FILE="$PROJECT_DIRECTORY/Themes/dark-perso.json"
readonly LICENSE_FILE="$PROJECT_DIRECTORY/COPYING.md"
readonly THEME_VALIDATOR="$PROJECT_DIRECTORY/packaging/validate_theme.py"
readonly PROFILE_LISTER="$PROJECT_DIRECTORY/packaging/list_vscode_profiles.py"
readonly EXTENSION_MANIFEST="$PROJECT_DIRECTORY/packaging/vscode-extension/package.json"
readonly DEBIAN_SOURCES_DIRECTORY="$PROJECT_DIRECTORY/packaging/debian"


#===================================#
# Extension manifest (package.json) #
#===================================#

# Prints a top-level field of the extension manifest, escaped for XML.
# The manifest is the single source of truth for the name and the version of the theme.
read_extension_manifest_field()
{
    python3 -I -c 'import html, json, sys; print(html.escape(json.load(open(sys.argv[1]))[sys.argv[2]]))' \
        "$EXTENSION_MANIFEST" "$1"
}

EXTENSION_NAME="$(read_extension_manifest_field name)"
EXTENSION_PUBLISHER="$(read_extension_manifest_field publisher)"
EXTENSION_VERSION="$(read_extension_manifest_field version)"
EXTENSION_DISPLAY_NAME="$(read_extension_manifest_field displayName)"
EXTENSION_DESCRIPTION="$(read_extension_manifest_field description)"
readonly EXTENSION_NAME EXTENSION_PUBLISHER EXTENSION_VERSION EXTENSION_DISPLAY_NAME EXTENSION_DESCRIPTION

readonly DEBIAN_PACKAGE_NAME="vscode-theme-$EXTENSION_NAME"
readonly VSIX_PATH="$DIST_DIRECTORY/$EXTENSION_NAME-$EXTENSION_VERSION.vsix"
readonly DEB_PATH="$DIST_DIRECTORY/${DEBIAN_PACKAGE_NAME}_${EXTENSION_VERSION}_all.deb"


log()
{
    echo "[build] $*" >&2
}


#===========================#
# VS Code extension (.vsix) #
#===========================#

# A .vsix file is a zip archive: the extension itself goes in the "extension" folder,
# next to two small XML files describing the package.
build_vsix()
{
    local staging_directory="$BUILD_DIRECTORY/vsix"

    log "Checking the colors of $THEME_FILE"
    python3 -I "$THEME_VALIDATOR" "$THEME_FILE"

    log "Building $VSIX_PATH"
    rm -rf "$staging_directory"
    mkdir -p "$staging_directory/extension/themes" "$DIST_DIRECTORY"

    cp "$EXTENSION_MANIFEST" "$staging_directory/extension/package.json"
    cp "$THEME_FILE" "$staging_directory/extension/themes/dark-perso.json"
    cp "$LICENSE_FILE" "$staging_directory/extension/LICENSE.md"
    write_vsix_content_types "$staging_directory/[Content_Types].xml"
    write_vsix_manifest "$staging_directory/extension.vsixmanifest"

    rm -f "$VSIX_PATH"
    (cd "$staging_directory" && python3 -I -m zipfile -c "$VSIX_PATH" "[Content_Types].xml" extension.vsixmanifest extension)
}

write_vsix_content_types()
{
    cat > "$1" <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension=".json" ContentType="application/json"/>
  <Default Extension=".md" ContentType="text/markdown"/>
  <Default Extension=".vsixmanifest" ContentType="text/xml"/>
</Types>
EOF
}

write_vsix_manifest()
{
    cat > "$1" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
  <Metadata>
    <Identity Language="en-US" Id="$EXTENSION_NAME" Version="$EXTENSION_VERSION" Publisher="$EXTENSION_PUBLISHER"/>
    <DisplayName>$EXTENSION_DISPLAY_NAME</DisplayName>
    <Description xml:space="preserve">$EXTENSION_DESCRIPTION</Description>
    <Categories>Themes</Categories>
  </Metadata>
  <Installation>
    <InstallationTarget Id="Microsoft.VisualStudio.Code"/>
  </Installation>
  <Dependencies/>
  <Assets>
    <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/>
    <Asset Type="Microsoft.VisualStudio.Services.Content.License" Path="extension/LICENSE.md" Addressable="true"/>
  </Assets>
</PackageManifest>
EOF
}


#=======================#
# Debian package (.deb) #
#=======================#

# The package ships the .vsix file and its helpers: the "postinst" script installs it in VS Code
# for each user and each profile, and the "prerm" script removes it when the package is removed.
build_deb()
{
    local package_root="$BUILD_DIRECTORY/deb"
    local data_directory="$package_root/usr/share/$DEBIAN_PACKAGE_NAME"
    local documentation_directory="$package_root/usr/share/doc/$DEBIAN_PACKAGE_NAME"

    check_debian_changelog_version

    log "Building $DEB_PATH"
    rm -rf "$package_root"
    mkdir -p "$package_root/DEBIAN" "$data_directory" "$documentation_directory"

    install -m 644 "$VSIX_PATH" "$data_directory/$EXTENSION_NAME.vsix"
    install -m 644 "$DEBIAN_SOURCES_DIRECTORY/vscode-users.sh" "$PROFILE_LISTER" "$data_directory/"
    install -m 644 "$DEBIAN_SOURCES_DIRECTORY/copyright" "$documentation_directory/"
    gzip -9 --no-name < "$DEBIAN_SOURCES_DIRECTORY/changelog" > "$documentation_directory/changelog.gz"

    install -m 755 "$DEBIAN_SOURCES_DIRECTORY/postinst" "$DEBIAN_SOURCES_DIRECTORY/prerm" "$package_root/DEBIAN/"
    write_debian_control "$package_root"
    write_debian_md5sums "$package_root"

    dpkg-deb --root-owner-group --build "$package_root" "$DEB_PATH" >&2
}

# The Debian changelog repeats the version: make sure it was updated with the extension manifest
check_debian_changelog_version()
{
    local changelog_version
    changelog_version="$(head -n 1 "$DEBIAN_SOURCES_DIRECTORY/changelog" | sed -E 's/^[^(]*\(([^)]*)\).*$/\1/')"

    if [[ $changelog_version != "$EXTENSION_VERSION" ]]; then
        log "Error: version $EXTENSION_VERSION in $EXTENSION_MANIFEST but $changelog_version in $DEBIAN_SOURCES_DIRECTORY/changelog"
        return 1
    fi
}

write_debian_control()
{
    local package_root="$1"
    local installed_size_in_kilobytes
    installed_size_in_kilobytes="$(du -sk "$package_root/usr" | cut -f 1)"

    sed -e "s/@PACKAGE_NAME@/$DEBIAN_PACKAGE_NAME/" \
        -e "s/@VERSION@/$EXTENSION_VERSION/" \
        -e "s/@INSTALLED_SIZE@/$installed_size_in_kilobytes/" \
        "$DEBIAN_SOURCES_DIRECTORY/control" > "$package_root/DEBIAN/control"
}

# Lets "debsums" check that the installed files were not modified
write_debian_md5sums()
{
    local package_root="$1"

    (cd "$package_root" && find usr -type f -exec md5sum {} + | sort -k 2) > "$package_root/DEBIAN/md5sums"
    chmod 644 "$package_root/DEBIAN/md5sums"
}


#======#
# Main #
#======#
main()
{
    local target="${1:-deb}"

    case "$target" in
        vsix)
            build_vsix
            echo "$VSIX_PATH"
            ;;
        deb)
            build_vsix
            build_deb
            echo "$VSIX_PATH"
            echo "$DEB_PATH"
            ;;
        *)
            echo "Usage: $0 [vsix|deb]" >&2
            return 2
            ;;
    esac
}

main "$@"
