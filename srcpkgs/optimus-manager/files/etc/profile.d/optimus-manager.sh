#!/bin/sh

# NVIDIA PRIME offload should be applied per application,
# not globally to every process in a Wayland session.
#
# GNOME uses switcheroo-control for discrete GPU application launches.
# KWIN_DRM_DEVICES is specific to KDE Plasma / KWin.

case "${XDG_CURRENT_DESKTOP:-}" in
    *KDE*)
        if [ "${XDG_SESSION_TYPE:-}" = "wayland" ] &&
           [ -d "/sys/module/nvidia" ]; then

            kwinDrmDevices() {
                om_nv_devices=
                om_other_devices=

                for om_card in /dev/dri/card*; do
                    [ -e "$om_card" ] || continue

                    om_driver=$(readlink "/sys/class/drm/${om_card##*/}/device/driver" 2>/dev/null)

                    case "$om_driver" in
                        */nvidia)
                            if [ -n "$om_nv_devices" ]; then
                                om_nv_devices="${om_nv_devices}:$om_card"
                            else
                                om_nv_devices=$om_card
                            fi
                            ;;
                        *)
                            if [ -n "$om_other_devices" ]; then
                                om_other_devices="${om_other_devices}:$om_card"
                            else
                                om_other_devices=$om_card
                            fi
                            ;;
                    esac
                done

                if [ -n "$om_nv_devices" ] && [ -n "$om_other_devices" ]; then
                    printf '%s:%s' "$om_nv_devices" "$om_other_devices"
                else
                    printf '%s%s' "$om_nv_devices" "$om_other_devices"
                fi

                unset om_card om_driver om_nv_devices om_other_devices
            }

            export KWIN_DRM_DEVICES="$(kwinDrmDevices)"
            unset -f kwinDrmDevices
        fi
        ;;
esac
