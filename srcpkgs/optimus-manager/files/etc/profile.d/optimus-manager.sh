#!/bin/sh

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

if [ "${XDG_SESSION_TYPE}" = "wayland" ] && [ -d "/sys/module/nvidia" ]; then
    export __NV_PRIME_RENDER_OFFLOAD=1
    export __GLX_VENDOR_LIBRARY_NAME="nvidia"
    export __VK_LAYER_NV_optimus="NVIDIA_only"
    export VK_ICD_FILENAMES="/usr/share/vulkan/icd.d/nvidia_icd.json"
    export KWIN_DRM_DEVICES="$(kwinDrmDevices)"
fi

unset -f kwinDrmDevices
