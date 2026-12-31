# optimus-manager-void

Void Linux downstream packaging and integration project for
[Askannz/optimus-manager](https://github.com/Askannz/optimus-manager).

This repository is the primary development source for the
Void Linux XBPS package, including Void-specific patches,
configuration files, runit services, and display manager integration.

This is an independent community project, not an official Void Linux
package repository.

## Repository organization

The project is maintained across three repositories:

- **optimus-manager**: downstream source fork for Void Linux
  compatibility changes at the application source level.
- **optimus-manager-void**: primary repository for Void Linux
  packaging and downstream integration development.
- **void-packages**: Void Linux package build environment used
  to build and test the XBPS package.

The package directory in this repository is the source of truth:

    srcpkgs/optimus-manager/

Changes to package templates, patches, configuration, service
definitions, and session helpers should be developed here first.

## Upstream

- Project: https://github.com/Askannz/optimus-manager
- Upstream commit: `75b82c5d68aac91204588eeb30af8dad91a339aa`
- Package version: `0_20` (version 0, revision 20)

The package uses a pinned upstream commit.

## Repository structure

    srcpkgs/
    └── optimus-manager/
        ├── template
        ├── INSTALL
        ├── REMOVE
        ├── files/
        │   ├── etc/
        │   ├── gdm-optimus-manager/
        │   ├── optimus-manager/
        │   └── usr/
        └── patches/
            ├── 0001-void-runit-support.patch
            ├── 0002-pci-bridge-d3cold-recovery.patch
            ├── 0003-quiet-success-switch-output.patch
            ├── 0004-wayland-support.patch
            └── 0005-session-aware-support.patch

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

### 0004 - Wayland support

Adds Wayland-related support to the Optimus Manager source and
session integration.

### 0005 - Session-aware support

Adds session-aware startup and handling logic for the supported
display manager and desktop session configurations.

## Void Linux integrations

### runit

- Optimus Manager daemon service.
- Display manager-aware startup.
- Startup hook selection based on the active display manager.
- PCI bridge recovery support.

### LightDM

Tested desktop sessions:

- XFCE on X11
- GNOME on Wayland

The GNOME Wayland helper uses `dbus-run-session` to provide a
session D-Bus before starting GNOME.

The helper also verifies that Optimus Manager has completed
initialization in hybrid GPU mode.

### GDM

GDM session integration and PostSession wrapper support are
included in the package.

The PostSession integration preserves the original GDM script
during package upgrades and restores it during package removal.

GDM integration is retained in the package, but LightDM is the
currently tested primary display manager.

## Tested configuration

- Laptop: ASUS FX506LU
- Operating system: Void Linux
- Init system: runit
- Primary display manager: LightDM
- Desktop sessions: XFCE on X11 and GNOME on Wayland
- GPU: NVIDIA GeForce GTX 1660 Ti Mobile
- NVIDIA driver: 620.85.02
- Tested GPU mode: hybrid

Both LightDM sessions have been tested successfully with
optimus-manager-0_20.

### Known limitation

GNOME's Super+L shortcut did not produce a lock screen when
GNOME Wayland was managed by LightDM.

The exact cause has not been independently verified on this system.
See `docs/lightdm-integration.md` for diagnostic findings and
the current assessment.

Hardware and driver compatibility may vary.

## Documentation

- `docs/lightdm-integration.md` — LightDM integration, GNOME
  Wayland startup, D-Bus fix, test results, and known limitations.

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

For an existing void-packages checkout, preserve any local package
changes before replacing its package directory.

## Maintenance

- Keep the upstream source commit pinned.
- Update the checksum when changing the upstream source.
- Review and update patches when changing the upstream commit.
- Keep the five active patches in numerical order.
- Do not place historical patch backups in the active patches directory.
- Develop package changes in this repository first.
- Synchronize the package directory to void-packages for build and testing.
- Rebuild and test the package after modifying its files.
