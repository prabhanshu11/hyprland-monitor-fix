#!/bin/bash
# Rollback script for Hyprland monitor configuration changes
# This will restore the configuration to the state before the fix attempt

set -e

echo "=== Hyprland Monitor Configuration Rollback ==="
echo ""
echo "This will restore your Hyprland configuration to the backup from:"
echo "  ~/.config/hypr/hyprland.conf.bak.1767426571"
echo ""
read -p "Do you want to proceed? (y/N): " -n 1 -r
echo

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Rollback cancelled."
    exit 1
fi

BACKUP_FILE="$HOME/.config/hypr/hyprland.conf.bak.1767426571"
CONFIG_FILE="$HOME/.config/hypr/hyprland.conf"
MONITORS_FILE="$HOME/.config/hypr/monitors.conf"

# Check if backup exists
if [[ ! -f "$BACKUP_FILE" ]]; then
    echo "Error: Backup file not found: $BACKUP_FILE"
    exit 1
fi

# Create a backup of current state before rollback
TIMESTAMP=$(date +%s)
cp "$CONFIG_FILE" "$CONFIG_FILE.pre-rollback.$TIMESTAMP"
echo "Created backup of current config: $CONFIG_FILE.pre-rollback.$TIMESTAMP"

# Restore from backup
cp "$BACKUP_FILE" "$CONFIG_FILE"
echo "Restored hyprland.conf from backup"

# Restore monitors.conf (manual restoration needed)
echo ""
echo "WARNING: monitors.conf was also modified."
echo "Original monitors.conf had:"
echo "  monitor=DP-2, 2560x1440@100, 0x0, 1"
echo "  monitor=eDP-1, 1920x1080, 2560x0, 1"
echo ""
echo "Would you like to restore monitors.conf to use DP-2? (y/N): "
read -p "" -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    # Create backup of current monitors.conf
    cp "$MONITORS_FILE" "$MONITORS_FILE.pre-rollback.$TIMESTAMP"

    # This is a simplified restoration - adjust as needed
    cat > "$MONITORS_FILE" <<'EOF'
# See https://wiki.hyprland.org/Configuring/Monitors/
# List current monitors and resolutions possible: hyprctl monitors
# Format: monitor = [port], resolution, position, scale

# Optimized for retina-class 2x displays, like 13" 2.8K, 27" 5K, 32" 6K.
env = GDK_SCALE,2
# monitor=,preferred,auto,auto
monitor=DP-2, 2560x1440@100, 0x0, 1
monitor=eDP-1, 1920x1080, 2560x0, 1

# Good compromise for 27" or 32" 4K monitors (but fractional!)
# env = GDK_SCALE,1.75
# monitor=,preferred,auto,1.6

# Straight 1x setup for low-resolution displays like 1080p or 1440p
# env = GDK_SCALE,1
# monitor=,preferred,auto,1

# Example for Framework 13 w/ 6K XDR Apple display
# monitor = DP-5, 6016x3384@60, auto, 2
# monitor = eDP-1, 2880x1920@120, auto, 2
EOF

    echo "Restored monitors.conf"
fi

# Reload Hyprland
echo ""
echo "Reloading Hyprland configuration..."
hyprctl reload

echo ""
echo "=== Rollback Complete ==="
echo "If you still have issues, you may need to:"
echo "  1. Log out and log back in"
echo "  2. Restart Hyprland: 'hyprctl dispatch exit'"
echo "  3. Check monitor ports with: 'hyprctl monitors'"
