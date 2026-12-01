# sky130-magic-install

Install Magic compiler and SkyWater 130nm PDK on Ubuntu or Fedora Linux.

## Prerequisites

### Ubuntu (Ubuntu 20.04+)

```bash
sudo apt install -y build-essential tar bzip2 m4 tcsh csh libx11-dev tcl-dev tk-dev libcairo2-dev mesa-common-dev libglu1-mesa-dev libncurses-dev
```

### Fedora (Fedora 35+)

```bash
sudo dnf install -y @development-tools gcc-c++ git tcl-devel tk-devel libX11-devel libXExt-devel libXrender-devel libXScrnSaver-devel mesa-libGL-devel cairo-devel python3 python3-pip wget bison flex gawk
```

## Installation (Ubuntu)

```bash
chmod +x sky130-magic-install-ubuntu.sh
./sky130-magic-install-ubuntu.sh
```

This script will install system prerequisites, Miniconda3 environment, Magic compiler, SkyWater 130nm PDK, and configure shell environment variables.

## Installation (Fedora)

```bash
chmod +x sky130-magic-install-fedora.sh
./sky130-magic-install-fedora.sh
```

This script will install system prerequisites, Miniconda3 environment, Magic compiler, SkyWater 130nm PDK, and configure shell environment variables.

## Usage

### Test installation

```bash
./sky130-magic-install-ubuntu.sh test   # Ubuntu
./sky130-magic-install-fedora.sh test   # Fedora
```

### Command reference for Magic compiler

| Option | Description |
|--------|-------------|
| `--version` | Show version information |
| `--rcfile <filename>` | Specify the library configuration file to use |
| `-p <device_name>` | Specify a device |
| `-t <top_cell_ref>` | Specify the top-level cell reference |

### Example: Generate GDSII

```bash
magic -rcfile ~/skywater-pdk/env/conda/envs/skywater-pdk-scripts/share/pdk/sky130A/libs.tech/magic/sky130A.magicrc your_design.db *.db
```

This will generate all cell netlists and the full GDSII file.

### Verify installation

```bash
magic --version
echo $PDK_ROOT
ls $PDK_ROOT/
```

## Troubleshooting

**Installation fails with "command not found"**: Make sure all required packages are installed. Run the script with `sudo` or adjust file permissions.

**Environment variable not found**: The script sets `PDK_ROOT` in `.bashrc`. Source it: `source ~/.bashrc`. 

---

**AI-Created Note**: This repository has been co-created with artificial intelligence assistance. The content was generated and improved by AI tools to help maintain high-quality, technical documentation standards. 
