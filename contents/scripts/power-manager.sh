#!/usr/bin/env bash
set -euo pipefail

CONF_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/battery-pill-lid.conf"
BIN_DIR="$HOME/.local/bin"
HANDLER_SCRIPT="$BIN_DIR/battery-pill-lid-handler.sh"
SERVICE_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
SERVICE_NAME="battery-pill-lid-handler.service"
SERVICE_FILE="$SERVICE_DIR/$SERVICE_NAME"

CUSTOM_AC=0
CUSTOM_BATTERY=0

load_custom_conf() {
    CUSTOM_AC=0
    CUSTOM_BATTERY=0
    if [ -f "$CONF_FILE" ]; then
        # shellcheck disable=SC1090
        . "$CONF_FILE" 2>/dev/null || true
    fi
    CUSTOM_AC="${CUSTOM_AC:-0}"
    CUSTOM_BATTERY="${CUSTOM_BATTERY:-0}"
}

save_custom_conf() {
    mkdir -p "$(dirname "$CONF_FILE")"
    cat > "$CONF_FILE" <<EOF
CUSTOM_AC=$CUSTOM_AC
CUSTOM_BATTERY=$CUSTOM_BATTERY
EOF
}

kread_val() {
    local grp1="$1" grp2="$2" key="$3" def="$4"
    kreadconfig6 --file powerdevilrc --group "$grp1" --group "$grp2" --key "$key" --default "$def" 2>/dev/null || echo "$def"
}

reload_powerdevil() {
    gdbus call --session \
        --dest org.kde.Solid.PowerManagement \
        --object-path /org/kde/Solid/PowerManagement \
        --method org.kde.Solid.PowerManagement.refreshStatus >/dev/null 2>&1 || true
    gdbus call --session \
        --dest org.kde.Solid.PowerManagement \
        --object-path /org/kde/Solid/PowerManagement \
        --method org.kde.Solid.PowerManagement.reparseConfiguration >/dev/null 2>&1 || true
}

install_handler_service() {
    mkdir -p "$BIN_DIR" "$SERVICE_DIR"

    cat > "$HANDLER_SCRIPT" <<'EOF'
#!/usr/bin/env bash
CONF_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/battery-pill-lid.conf"

is_on_battery() {
    local out
    out=$(gdbus call --system --dest org.freedesktop.UPower \
        --object-path /org/freedesktop/UPower \
        --method org.freedesktop.DBus.Properties.Get \
        org.freedesktop.UPower OnBattery 2>/dev/null || true)
    if [[ "$out" == *"true"* ]]; then
        return 0
    elif [[ "$out" == *"false"* ]]; then
        return 1
    fi
    # Fallback to sysfs
    local ac_online
    ac_online=$(cat /sys/class/power_supply/ADP*/online /sys/class/power_supply/AC*/online 2>/dev/null | head -n1 || echo 1)
    [ "$ac_online" = "0" ]
}

should_handle_lid_close() {
    local CUSTOM_AC=0 CUSTOM_BATTERY=0
    [ -f "$CONF_FILE" ] && . "$CONF_FILE" 2>/dev/null || true

    local profile="AC"
    local enabled="$CUSTOM_AC"
    if is_on_battery; then
        profile="Battery"
        enabled="$CUSTOM_BATTERY"
    fi

    [ "$enabled" = "1" ] || return 1

    # Respect user override if they changed System Settings away from Do nothing (0)
    local pd_lid
    pd_lid=$(kreadconfig6 --file powerdevilrc --group "$profile" --group SuspendAndShutdown --key LidAction --default 1 2>/dev/null || echo 1)
    [ "$pd_lid" = "0" ]
}

stdbuf -oL gdbus monitor --system --dest org.freedesktop.UPower --object-path /org/freedesktop/UPower | while IFS= read -r line; do
    if [[ "$line" == *"'LidIsClosed': <true>"* ]]; then
        if should_handle_lid_close; then
            gdbus call --session \
                --dest org.freedesktop.ScreenSaver \
                --object-path /ScreenSaver \
                --method org.freedesktop.ScreenSaver.Lock >/dev/null 2>&1 || true
            sleep 0.5
            kscreen-doctor --dpms off >/dev/null 2>&1 || true
        fi
    elif [[ "$line" == *"'LidIsClosed': <false>"* ]]; then
        kscreen-doctor --dpms on >/dev/null 2>&1 || true
    fi
done
EOF
    chmod +x "$HANDLER_SCRIPT"

    cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=Modern Battery Pill - Lock and turn off screen on laptop lid close
PartOf=graphical-session.target
After=graphical-session.target

[Service]
ExecStart=%h/.local/bin/battery-pill-lid-handler.sh
Restart=on-failure
RestartSec=2

[Install]
WantedBy=plasma-workspace.target
EOF

    systemctl --user daemon-reload >/dev/null 2>&1 || true
    systemctl --user enable --now "$SERVICE_NAME" >/dev/null 2>&1 || true
}

disable_handler_service() {
    if [ -f "$SERVICE_FILE" ] || systemctl --user is-enabled "$SERVICE_NAME" >/dev/null 2>&1; then
        systemctl --user disable --now "$SERVICE_NAME" >/dev/null 2>&1 || true
    fi
}

reconcile_service() {
    if [ "$CUSTOM_AC" = "1" ] || [ "$CUSTOM_BATTERY" = "1" ]; then
        install_handler_service
    else
        disable_handler_service
    fi
}

cmd_read() {
    load_custom_conf

    local ac_lid ac_btn ac_off_en ac_off_sec
    local bat_lid bat_btn bat_off_en bat_off_sec

    ac_lid=$(kread_val AC SuspendAndShutdown LidAction 1)
    ac_btn=$(kread_val AC SuspendAndShutdown PowerButtonAction 16)
    ac_off_en=$(kread_val AC Display TurnOffDisplayWhenIdle true)
    ac_off_sec=$(kread_val AC Display TurnOffDisplayIdleTimeoutSec 600)

    bat_lid=$(kread_val Battery SuspendAndShutdown LidAction 1)
    bat_btn=$(kread_val Battery SuspendAndShutdown PowerButtonAction 16)
    bat_off_en=$(kread_val Battery Display TurnOffDisplayWhenIdle true)
    bat_off_sec=$(kread_val Battery Display TurnOffDisplayIdleTimeoutSec 300)

    local changed=0
    if [ "$ac_lid" = "0" ] && [ "$CUSTOM_AC" = "1" ]; then
        ac_lid="-1"
    elif [ "$ac_lid" != "0" ] && [ "$CUSTOM_AC" = "1" ]; then
        CUSTOM_AC=0
        changed=1
    fi

    if [ "$bat_lid" = "0" ] && [ "$CUSTOM_BATTERY" = "1" ]; then
        bat_lid="-1"
    elif [ "$bat_lid" != "0" ] && [ "$CUSTOM_BATTERY" = "1" ]; then
        CUSTOM_BATTERY=0
        changed=1
    fi

    if [ "$changed" = "1" ]; then
        save_custom_conf
        reconcile_service
    fi

    local svc_status="inactive"
    if systemctl --user is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
        svc_status="active"
    fi

    printf "%s|%s|%s|%s|%s|%s|%s|%s|%s\n" \
        "$ac_lid" "$ac_btn" "$ac_off_en" "$ac_off_sec" \
        "$bat_lid" "$bat_btn" "$bat_off_en" "$bat_off_sec" \
        "$svc_status"
}

cmd_set() {
    local profile="${1:-}"
    local key="${2:-}"
    local val="${3:-}"

    if [ "$profile" != "AC" ] && [ "$profile" != "Battery" ]; then
        echo "Invalid profile: $profile" >&2
        exit 1
    fi

    load_custom_conf

    case "$key" in
        lid)
            if [ "$val" = "-1" ]; then
                kwriteconfig6 --file powerdevilrc --group "$profile" --group SuspendAndShutdown --key LidAction 0 2>/dev/null || true
                if [ "$profile" = "AC" ]; then CUSTOM_AC=1; else CUSTOM_BATTERY=1; fi
            else
                kwriteconfig6 --file powerdevilrc --group "$profile" --group SuspendAndShutdown --key LidAction "$val" 2>/dev/null || true
                if [ "$profile" = "AC" ]; then CUSTOM_AC=0; else CUSTOM_BATTERY=0; fi
            fi
            save_custom_conf
            reconcile_service
            reload_powerdevil
            ;;
        powerbtn)
            kwriteconfig6 --file powerdevilrc --group "$profile" --group SuspendAndShutdown --key PowerButtonAction "$val" 2>/dev/null || true
            reload_powerdevil
            ;;
        screenoff)
            if [ "$val" = "0" ] || [ "$val" -le 0 ] 2>/dev/null; then
                kwriteconfig6 --file powerdevilrc --group "$profile" --group Display --key TurnOffDisplayWhenIdle --type bool false 2>/dev/null || true
            else
                kwriteconfig6 --file powerdevilrc --group "$profile" --group Display --key TurnOffDisplayWhenIdle --type bool true 2>/dev/null || true
                kwriteconfig6 --file powerdevilrc --group "$profile" --group Display --key TurnOffDisplayIdleTimeoutSec "$val" 2>/dev/null || true
            fi
            reload_powerdevil
            ;;
        *)
            echo "Invalid key: $key" >&2
            exit 1
            ;;
    esac

    cmd_read
}

cmd_cleanup() {
    disable_handler_service
    rm -f "$SERVICE_FILE" "$HANDLER_SCRIPT" "$CONF_FILE"
    systemctl --user daemon-reload >/dev/null 2>&1 || true
}

case "${1:-read}" in
    read)
        cmd_read
        ;;
    set)
        shift
        cmd_set "$@"
        ;;
    cleanup)
        cmd_cleanup
        ;;
    *)
        echo "Usage: $0 {read|set <AC|Battery> <lid|powerbtn|screenoff> <val>|cleanup}" >&2
        exit 1
        ;;
esac
