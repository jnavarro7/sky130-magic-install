#!/bin/bash

# ================================================================================
# SkyWater 130nm Magic Installation Script (Fedora)
# ================================================================================
# This script installs the Magic compiler and SkyWater 130nm PDK on Fedora Linux.
# For detailed information, see README.md in this directory.
# ================================================================================

set -euo pipefail

prerequisites_install() {
    echo "=== Installing system prerequisites ==="

    # Install development packages (fallback for missing packages)
    sudo dnf install -y \
        @development-tools gcc-c++ git tcl-devel tk-devel libX11-devel \
        libXExt-devel libXrender-devel libXScrnSaver-devel mesa-libGL-devel \
        cairo-devel python3 python3-pip wget bison flex gawk

    echo "✓ Prerequisites installation complete"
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

# ================================================================================
# MAIN EXECUTION
# ================================================================================

main() {
    echo "SkyWater 130nm Magic Installation Script (Fedora)"
    echo ""
    case "${1:-}" in
        test)
            prerequisites_install
            install_conda
            install_magic
            accept_conda_tos
            install_skywater130
            set_environment_variables
            test_magic
            echo "Done!"
            ;;
        *)
            prerequisites_install
            install_conda
            install_magic
            accept_conda_tos
            install_skywater130
            set_environment_variables
            test_magic
            echo "Installation complete. Run 'magic --version' to verify."
            ;;
    esac
}

main "$@"
