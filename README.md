# optimus-manager-void

Void Linux XBPS packaging for
[Askannz/optimus-manager](https://github.com/Askannz/optimus-manager).

This repository contains the XBPS package template, configuration
files, runit service definitions, and patches required to build
optimus-manager on Void Linux.

This is an independent packaging project, not an official Void Linux
package repository.

## Upstream

- Project: https://github.com/Askannz/optimus-manager
- Upstream commit: `75b82c5d68aac91204588eeb30af8dad91a339aa`
- Package version: `0_10`

The package uses a pinned upstream commit.

## Repository structure

    srcpkgs/
    └── optimus-manager/
        ├── template
        ├── files/
        └── patches/
            ├── 0001-void-runit-support.patch
            ├── 0002-pci-bridge-d3cold-recovery.patch
            └── 0003-quiet-success-switch-output.patch

## Patches

### 0001 - Void Linux runit support

Adds runit support to the system checks used by optimus-manager.

### 0002 - PCI bridge D3cold recovery

Adds PCI bridge power recovery and downstream PCI bus rescan
handling to improve NVIDIA GPU detection when switching back
from integrated to hybrid mode.

### 0003 - Quiet successful switch output

Suppresses successful GPU switching messages on the console
while retaining informational logs in the log file and displaying
errors on the console.

## Build instructions

Clone the official Void Linux package repository:

    git clone https://github.com/void-linux/void-packages.git
    cd void-packages

Copy the package directory from this repository:

    cp -a /path/to/optimus-manager-void/srcpkgs/optimus-manager srcpkgs/

Initialize the XBPS build environment if necessary:

    ./xbps-src binary-bootstrap

Build the package:

    ./xbps-src pkg optimus-manager

The resulting package will be available under:

    hostdir/binpkgs

## Testing

Package build and GPU switching have been tested on:

- Laptop: ASUS FX506LU
- Operating system: Void Linux
- Init system: runit
- Desktop: XFCE on X11
- GPU: NVIDIA GeForce GTX 1660 Ti Mobile
- NVIDIA driver: 620.85.02

Hardware and driver compatibility may vary.

## Maintenance

- Keep the upstream source commit pinned.
- Update the checksum when changing the upstream source.
- Review and update patches when changing the upstream commit.
- Rebuild and test the package after modifying its files.
