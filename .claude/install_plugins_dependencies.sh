#!/bin/bash

# This script installs the programs that the Claude Code plugins need but do not include.
# The language server plugins only tell Claude Code how to start a server,
# the server then reports code errors to Claude after each edit.
#
# Installed programs:
#   - gopls: required by plugin gopls-lsp, checks Go code.
#   - pyright: required by plugin pyright-lsp, checks Python code.
#   - typescript-language-server: required by plugin typescript-lsp,
#     checks JavaScript and TypeScript code.
#   - typescript (version 6): required by typescript-language-server,
#     which runs the tsserver that TypeScript 7 no longer includes.
#
# Must be installed beforehand, the script only checks them:
#   - Go: to install gopls.
#   - Node.js: to install and run the other programs.
#
# A missing program is installed.
# An existing one is never changed: an update is only suggested.

# typescript-language-server has the highest requirement of the npm packages below.
MIN_NODE_VERSION="22.22.2"

compare_versions() {
    local name="$1" installed="$2" recommended="$3" update_command="$4"
    if [[ -z "$recommended" ]]; then
        echo "$name $installed: cannot check the latest version"
    elif [[ "$installed" == "$recommended" ]]; then
        echo "$name $installed: up to date"
    else
        echo "$name $installed: recommended version is $recommended, to change it run: $update_command"
    fi
}

install_gopls() {
    if ! command -v go > /dev/null; then
        echo "SKIPPED gopls: Go is missing, install it from https://go.dev/dl then run this script again"
        return 1
    fi
    local package="golang.org/x/tools/gopls"
    if ! command -v gopls > /dev/null; then
        echo "gopls: installing"
        go install "$package@latest" || return 1
        if ! command -v gopls > /dev/null; then
            echo "gopls: installed, but Claude Code cannot find it: add $(go env GOPATH)/bin to PATH"
            return 1
        fi
        return
    fi
    local installed latest
    installed="$(gopls version | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+' | head -1)"
    # Run outside any Go module, so that the module in the current directory has no effect.
    latest="$(cd / && go list -m -f '{{.Version}}' "$package@latest" 2> /dev/null)"
    compare_versions "gopls" "$installed" "$latest" "go install $package@latest"
}

check_node() {
    if ! command -v node > /dev/null || ! command -v npm > /dev/null; then
        echo "SKIPPED npm packages: Node.js is missing," \
            "install version $MIN_NODE_VERSION or later from https://nodejs.org then run this script again"
        return 1
    fi
    local installed
    installed="$(node --version | tr -d v)"
    if [[ "$(printf '%s\n' "$MIN_NODE_VERSION" "$installed" | sort -V | head -1)" != "$MIN_NODE_VERSION" ]]; then
        echo "SKIPPED npm packages: Node.js $installed is too old," \
            "install version $MIN_NODE_VERSION or later from https://nodejs.org then run this script again"
        return 1
    fi
    echo "Node.js $installed: OK"
}

install_npm_package() {
    local name="$1" version_range="$2"
    local global_dir npm_command="npm"
    global_dir="$(npm root -g)"
    # On Mac and Linux, the global directory often belongs to root.
    # On Windows it belongs to the user, but may not exist before the first install.
    if [[ "${OS:-}" != "Windows_NT" && ! -w "$global_dir" ]]; then
        npm_command="sudo npm"
    fi
    local install_command="$npm_command install -g $name@$version_range"

    if [[ ! -f "$global_dir/$name/package.json" ]]; then
        echo "$name: installing with: $install_command"
        $install_command
        return
    fi
    local installed recommended
    installed="$(node -p 'require(process.argv[1]).version' "$global_dir/$name/package.json")"
    # A range that matches many versions prints one line for each, the newest last.
    recommended="$(npm view "$name@$version_range" version 2> /dev/null \
        | tail -1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | tail -1)"
    compare_versions "$name" "$installed" "$recommended" "$install_command"
}

exit_code=0
install_gopls || exit_code=1
if check_node; then
    install_npm_package pyright latest || exit_code=1
    install_npm_package typescript-language-server latest || exit_code=1
    install_npm_package typescript 6 || exit_code=1
else
    exit_code=1
fi
exit $exit_code
