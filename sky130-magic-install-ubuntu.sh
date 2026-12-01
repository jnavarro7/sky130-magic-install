#!/bin/bash

# ================================================================================
# SkyWater 130nm Magic Installation Script (Ubuntu)
# ================================================================================
# This script installs the Magic compiler and SkyWater 130nm PDK on Ubuntu.
# For detailed information, see README.md in this directory.
# ================================================================================

set -euo pipefail

prerequisites_install() {
    echo "=== Installing system prerequisites ==="

    sudo apt update

    # Install required development packages
    sudo apt install -y \
        build-essential tar bzip2 m4 tcsh csh libx11-dev tcl-dev tk-dev \
        libcairo2-dev mesa-common-dev libglu1-mesa-dev libncurses-dev gawk python3-pip wget

    echo "✓ Prerequisites installation complete"
}
cleaning() {
    echo "=== Cleaning ==="
    echo "Removing previous installations..."

    if [ -d "$HOME/miniconda3" ]; then
        rm -rf $HOME/miniconda3
    fi
    if [ -d "$HOME/magic" ]; then
        rm -rf $HOME/magic
    fi
    if [ -d "$HOME/skywater-pdk" ]; then
        rm -rf $HOME/skywater-pdk
    fi
    if [ -d "$HOME/open_pdks" ]; then
        rm -rf $HOME/open_pdks
    fi

    echo "✓ Clean complete"
}
install_conda() {
    echo "=== Installing Miniconda ==="
    cd "$HOME"

    if [ ! -d "miniconda3" ]; then
        echo "Miniconda not found, downloading..."
        wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
        bash Miniconda3-latest-Linux-x86_64.sh -b -p "$HOME/miniconda3"
        rm Miniconda3-latest-Linux-x86_64.sh
        
        # Initialize conda for bash
        "$HOME/miniconda3/bin/conda" init bash
    fi

    echo "✓ Miniconda installation complete"
    
    # Reload bashrc to activate conda
    source ~/.bashrc
}

install_magic() {
    echo "=== Installing Magic compiler ==="
    set -e
    git clone https://github.com/RTimothyEdwards/magic.git
    cd magic
    ./configure
    make
    sudo make install
    echo "✓ Magic installation complete"
    cd ..
}

accept_conda_tos() {
    echo "=== Accepting Conda terms of service ==="
    set -e
    
    # Accept TOS for SkyWater
    conda register --override-channels --channel https://repo.anaconda.com/pkgs/main
    conda register --override-channels --channel https://repo.anaconda.com/pkgs/r

    echo "✓ Conda TOS accepted"
}

install_skywater130() {
    echo "=== Installing SkyWater 130nm PDK ==="
    set -e
    cd "$HOME"
    
    git clone https://github.com/google/skywater-pdk.git
    cd skywater-pdk
    
    # Download additional data files
    wget http://opencircuitdesign.com/open_pdks/archive/open_pdks-1.0.535.tgz
    tar -xvf open_pdks-1.0.535.tgz
    
    pushd open_pdks-1.0.535
    ./configure --enable-sky130-pdk="$HOME/skywater-pdk"
    
    make
    sudo make install
    popd
    
    pushd skywater-pdk
    # Comment out RST includes from requirements.txt to avoid build warnings
    sed -i 's/^rst_include$/# rst_include/' requirements.txt
    
    echo "Note: Running 'make timing' to download all data (optional, default is minimal)"
    make timing 2>/dev/null || true
    popd
    
    echo "✓ SkyWater PDK installation complete"
}

set_environment_variables() {
    echo "=== Setting environment variables ==="
    set -e
    
    # Add PDK_ROOT to bashrc if not present
    if ! grep -q 'PDK_ROOT=' "$HOME/.bashrc"; then
        echo 'export PDK_ROOT="$HOME/skywater-pdk"' >> "$HOME/.bashrc"
    fi
    
    # Then source it for the current shell
    # shellcheck source=/dev/null
    source "$HOME/.bashrc"
    
    echo "✓ Environment variables set"
}

test_magic() {
    echo "=== Testing Magic installation ==="
    set -e
    
    if magic --version >/dev/null 2>&1; then
        echo "✓ Magic is installed and reachable in PATH"
    else
        echo "✗ Magic test failed, checking installation..." >&2
        # Try with full path for debugging
        if [ -x "$HOME/magic/bin/magic" ]; then
            echo "  (Note: Try 'export PATH=:$HOME/magic/bin:$PATH')"
        fi
        exit 1
    fi
    
    echo "Launch Magic with the following command:"
    echo "  magic -rcfile $HOME/skywater-pdk/env/conda/envs/skywater-pdk-scripts/share/pdk/sky130A/libs.tech/magic/sky130A.magicrc"
}

post_cleaning() {
    echo "=== Cleaning up ==="
    # Disable auto-activation for conda in shell
    conda config --set auto_activate false
    
    echo "✓ Cleanup complete"
}

# ================================================================================
# MAIN EXECUTION
# ================================================================================

main() {
    echo "SkyWater 130nm Magic Installation Script (Ubuntu)"
    echo ""
    case "${1:-}" in
        test)
            prerequisites_install
            cleaning
            install_conda
            install_magic
            accept_conda_tos
            install_skywater130
            set_environment_variables
            test_magic
            post_cleaning
            echo "Done!"
            ;;
        *)
            prerequisites_install
            cleaning
            install_conda
            install_magic
            accept_conda_tos
            install_skywater130
            set_environment_variables
            test_magic
            post_cleaning
            echo "Installation complete. Run 'magic --version' to verify."
            ;;
    esac
}

main "$@"