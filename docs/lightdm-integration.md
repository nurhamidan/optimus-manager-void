# Void Linux: LightDM, XFCE X11, dan GNOME Wayland

Last documented: 2026-12-31
Last tested: 2026-12-30

## 1. Project goal

Menggunakan LightDM sebagai satu-satunya display manager dengan dua
desktop session yang tersedia:

- XFCE on X11
- GNOME on Wayland

XFCE Wayland dan GNOME Xorg bukan target konfigurasi.

Optimus Manager digunakan untuk mempertahankan konfigurasi GPU hybrid.

## 2. System configuration

- Distribution: Void Linux
- Init/service manager: runit
- Display manager: LightDM
- LightDM version: 1.33.1
- Optimus Manager: 0_20
- GNOME display protocol: Wayland
- XFCE display protocol: X11
- GPU mode: hybrid

LightDM configuration:

/etc/lightdm/lightdm.conf.d/20-optimus-manager.conf

Session directories:

/usr/share/optimus-manager/lightdm/sessions
/usr/share/optimus-manager/lightdm/wayland-sessions

Session wrapper:

/usr/libexec/optimus-manager/lightdm-session-wrapper

GNOME Wayland helper:

/usr/libexec/optimus-manager/gnome-wayland-session

## 3. GNOME Wayland startup and D-Bus fix

### Initial problem

LightDM successfully created a Wayland display server and selected
the GNOME session, but GNOME exited with status 1.

The diagnostic log showed:

- XDG_SESSION_TYPE=wayland
- XDG_SESSION_DESKTOP=gnome
- XDG_CURRENT_DESKTOP=GNOME
- DBUS_SESSION_BUS_ADDRESS was unset
- WAYLAND_DISPLAY was unset before GNOME started

GNOME reported:

- Failed to upload environment to DBus
- Failed to upload environment to systemd
- Falling back to non-systemd startup procedure
- Cannot open display

### Root cause addressed

The GNOME session was started without a usable session D-Bus.

The LightDM Xsession script did not explicitly create a D-Bus session.
The custom GNOME Wayland helper also launched gnome-session directly.

### Implemented fix

The helper now starts GNOME through dbus-run-session:

exec /usr/bin/dbus-run-session -- /usr/bin/gnome-session "$@"

The existing Optimus Manager state validation remains unchanged.
GNOME Wayland requires:

- state.json type = done
- state.json current_mode = hybrid

### Package integration

Source file:

srcpkgs/optimus-manager/files/usr/libexec/optimus-manager/gnome-wayland-session

Package template:

srcpkgs/optimus-manager/template

Changes:

- Added dbus runtime dependency.
- Increased package revision from 19 to 20.
- Built optimus-manager-0_20.
- Audited the package contents and INSTALL/REMOVE scripts.
- Installed optimus-manager-0_20 successfully.

The same GNOME helper is used by the GDM Wayland session entry.
Therefore, the D-Bus startup correction is shared by both integrations.

## 4. Verified LightDM sessions

### XFCE on X11

Test results:

- XDG_CURRENT_DESKTOP=XFCE
- XDG_SESSION_TYPE=x11
- D-Bus session bus available
- loginctl Service=lightdm
- loginctl Type=x11
- loginctl Class=user
- loginctl State=active
- Optimus Manager mode=hybrid

Result: PASS

### GNOME on Wayland

Test results:

- XDG_CURRENT_DESKTOP=GNOME
- XDG_SESSION_TYPE=wayland
- WAYLAND_DISPLAY=wayland-0
- D-Bus session bus available
- busctl --user status successful
- loginctl Service=lightdm
- loginctl Type=wayland
- loginctl Class=user
- loginctl State=active
- Optimus Manager mode=hybrid

Result: PASS

Both sessions were tested after installing optimus-manager-0_20.

## 5. Known issue: GNOME screen locking with LightDM

### Observed behavior

On the tested GNOME Wayland session managed by LightDM,
pressing Super+L produces no visible response.

### Confirmed findings

- GNOME Shell and Wayland operate normally.
- The D-Bus session bus is available.
- elogind reports the GNOME session as active.
- The Super+L shortcut does not activate the lock screen.

### Possible explanation

GNOME screen locking and unlock authentication have integration
with GDM authentication mechanisms.

LightDM uses a different display manager and greeter implementation.
This may explain the observed limitation, but the exact cause has
not been independently verified on this system.

### Current decision

- Keep LightDM as the display manager.
- Keep XFCE on X11 and GNOME on Wayland.
- Accept the currently observed Super+L limitation.
- Do not treat this as a failure of the D-Bus startup fix.

Other lock requests and automatic idle locking have not been
independently tested.

Further reading:

- https://discussion.fedoraproject.org/t/lightdm-not-starting-at-boot/67491
- https://bbs.archlinux.org/viewtopic.php?id=311465

## 6. GDM integration status

At the time of this documentation:

- GDM version 48.0_4 is still installed.
- GDM PostSession/Default contains the Optimus Manager wrapper.
- Original backup is preserved at:

  /var/lib/optimus-manager/gdm/Default.original

- Backup verification succeeded during the optimus-manager-0_20 audit.
- GDM integration has not been retested after the latest LightDM work.

GDM removal is deferred until its package removal and cleanup behavior
have been reviewed.

## 7. Current project status

| Component | Status |
|---|---|
| LightDM | Active |
| XFCE on X11 | Tested successfully |
| GNOME on Wayland | Tested successfully |
| D-Bus session for GNOME | Fixed |
| elogind session registration | Tested successfully |
| Optimus Manager 0_20 | Installed |
| Hybrid GPU mode | Tested |
| GNOME Super+L lock screen | Known limitation |
| GDM removal | Pending |

## 8. Important implementation files

Package source:

srcpkgs/optimus-manager/template

srcpkgs/optimus-manager/files/usr/libexec/optimus-manager/

LightDM session configuration:

srcpkgs/optimus-manager/files/etc/optimus-manager/login_managers/lightdm/

GDM session integration:

srcpkgs/optimus-manager/files/usr/share/optimus-manager/gdm/

The LightDM configuration and both session helpers should be preserved
as the known-good implementation.

## 9. Repository boundaries

This documentation belongs to:

~/Projects/optimus-manager-void

This repository is the primary source of truth for Void Linux
XBPS packaging and downstream integration.

The source-level fork is maintained separately:

~/Projects/optimus-manager

The official Void Linux package build repository is:

~/Projects/void-packages

Package template in this repository:

srcpkgs/optimus-manager/template

Packaged session helpers:

srcpkgs/optimus-manager/files/usr/libexec/optimus-manager/

The installed and tested package revision is optimus-manager-0_20.

Changes to the package source must be developed here first.
The package directory is then synchronized to void-packages
for XBPS build and testing.
