#!/bin/bash
# Hyprland Monitor Persistence Script
# Watches for monitor changes and reapplies preferred layout

# Your preferred monitor configuration (captured from current working setup)
EXTERNAL_MONITOR="DP-1"
EXTERNAL_CONFIG="2560x1440@99.95,0x0,1.00"
LAPTOP_MONITOR="eDP-1"
LAPTOP_CONFIG="1920x1080@60.01,2560x224,1.00"

# Log file
LOG_FILE="$HOME/.config/hypr/monitor-persist.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

apply_monitor_config() {
    log "Applying monitor configuration..."

    # Check if external monitor is connected
    if hyprctl monitors | grep -q "$EXTERNAL_MONITOR"; then
        log "External monitor detected, applying dual-monitor setup"
        hyprctl keyword monitor "$EXTERNAL_MONITOR,$EXTERNAL_CONFIG"
        hyprctl keyword monitor "$LAPTOP_MONITOR,$LAPTOP_CONFIG"
    else
        log "External monitor not detected, applying laptop-only setup"
        hyprctl keyword monitor "$LAPTOP_MONITOR,1920x1080@60.01,0x0,1.00"
    fi

    log "Configuration applied successfully"
}

# Initial application on script start
log "=== Monitor Persistence Script Started ==="
apply_monitor_config

# Listen to Hyprland events
HYPRLAND_SOCKET="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

if [[ ! -S "$HYPRLAND_SOCKET" ]]; then
    log "ERROR: Hyprland socket not found at $HYPRLAND_SOCKET"
    exit 1
fi

log "Listening for monitor events on $HYPRLAND_SOCKET"

# Monitor the event socket using bash built-ins
while true; do
    if ! exec 3<> "$HYPRLAND_SOCKET" 2>/dev/null; then
        log "ERROR: Cannot connect to Hyprland socket"
        sleep 5
        continue
    fi

    while IFS= read -r line <&3; do
        event=$(echo "$line" | cut -d'>' -f1)

        case "$event" in
            "monitoradded" | "monitorremoved")
                log "Monitor event detected: $line"
                sleep 0.5  # Small delay to let Hyprland settle
                apply_monitor_config
                ;;
        esac
    done

    exec 3>&-
    sleep 1
done
