# Hyprland Monitor Persistence Fix

## Problem Statement

Hyprland window manager loses display configuration during sessions. The external monitor position and laptop screen position reset randomly, even during a single session.

**Symptoms:**
- External monitor appears on wrong side
- Laptop screen position changes unexpectedly
- Happens after monitor sleep/wake cycles
- Occurs during HDMI cable micro-disconnections
- Persists even after relog

## Root Cause

Multiple configuration conflicts in Hyprland:

1. **Hardcoded overrides in hyprland.conf** that override monitors.conf
2. **Wrong monitor port names** (DP-2 vs actual DP-1)
3. **No persistence mechanism** for monitor hotplug events
4. **Config execution order** - later definitions override earlier ones

## Solution Architecture

This solution provides a systemd service that:
- Monitors Hyprland for display change events
- Automatically reapplies your preferred monitor layout
- Runs in the background without user intervention
- Survives monitor disconnects/reconnects

## Installation

### 1. Copy Files to Config Directory

```bash
# Copy the monitoring script
cp monitor-persist.sh ~/.config/hypr/scripts/
chmod +x ~/.config/hypr/scripts/monitor-persist.sh

# Copy the systemd service
cp hyprland-monitor-persist.service ~/.config/systemd/user/
```

### 2. Configure Your Monitor Layout

Edit `~/.config/hypr/scripts/monitor-persist.sh` and update these lines with your preferred configuration:

```bash
# Your preferred monitor configuration
EXTERNAL_MONITOR="DP-1"              # Your external monitor port
EXTERNAL_CONFIG="2560x1440@99.95,0x0,1.00"  # Resolution, position, scale
LAPTOP_MONITOR="eDP-1"               # Your laptop screen port
LAPTOP_CONFIG="1920x1080@60.01,2560x224,1.00"  # Resolution, position, scale
```

**To find your monitor ports and resolutions:**
```bash
hyprctl monitors
```

### 3. Enable and Start the Service

```bash
# Reload systemd
systemctl --user daemon-reload

# Enable service to start on login
systemctl --user enable hyprland-monitor-persist.service

# Start service immediately
systemctl --user start hyprland-monitor-persist.service

# Check status
systemctl --user status hyprland-monitor-persist.service
```

## Current Configuration

**Hardware:**
- External Monitor: Samsung C27JG5x 27" (DP-1)
  - Resolution: 2560x1440 @ 100Hz
  - Position: Left side (0, 0)

- Laptop Screen: Chimei Innolux 13.3" (eDP-1)
  - Resolution: 1920x1080 @ 60Hz
  - Position: Right side (2560, 224)

**Layout:**
```
┌─────────────────────┐  ┌──────────────┐
│                     │  │              │
│   External (DP-1)   │  │ Laptop (eDP) │
│   2560x1440         │  │  1920x1080   │
│                     │  │              │
└─────────────────────┘  └──────────────┘
```

## Files

- `monitor-persist.sh` - Monitoring script that watches for display changes
- `hyprland-monitor-persist.service` - Systemd service definition
- `README.md` - This documentation
- `rollback.sh` - Script to revert changes if needed

## Troubleshooting

### Check Service Status

```bash
systemctl --user status hyprland-monitor-persist.service
```

### View Logs

```bash
# Service logs
journalctl --user -u hyprland-monitor-persist.service -f

# Script logs
tail -f ~/.config/hypr/monitor-persist.log
```

### Common Issues

**Service fails to start:**
- Check that Hyprland is running
- Verify $HYPRLAND_INSTANCE_SIGNATURE environment variable is set
- Check permissions on script: `chmod +x ~/.config/hypr/scripts/monitor-persist.sh`

**Monitors still reset:**
- Verify your monitor port names with `hyprctl monitors`
- Update EXTERNAL_MONITOR and LAPTOP_MONITOR in the script
- Check script logs for errors

**Socket connection errors:**
- Normal on startup, the script will retry
- If persistent, Hyprland event socket may not be available
- Service will still apply configuration on startup

### Manual Configuration

To manually apply monitor configuration:

```bash
hyprctl keyword monitor "DP-1,2560x1440@99.95,0x0,1.00"
hyprctl keyword monitor "eDP-1,1920x1080@60.01,2560x224,1.00"
```

## Rollback Instructions

If you need to disable the service:

```bash
systemctl --user stop hyprland-monitor-persist.service
systemctl --user disable hyprland-monitor-persist.service
```

Or use the rollback script:
```bash
./rollback.sh
```

## Current Status

**Implementation Status:** In Progress

- [x] Created monitoring script
- [x] Created systemd service
- [x] Installed files to config directory
- [ ] Fixed socket connection issue
- [ ] Tested monitor hotplug
- [ ] Verified persistence across reboots

**Known Issues:**
- Socket event monitoring not working (connection error)
- Service currently only applies config on startup
- Need to implement alternative monitoring approach (polling or different socket method)

## Future Improvements

- Add support for 3+ monitor setups
- Auto-detect monitor configuration
- GUI configuration tool
- Per-workspace monitor layouts

## Technical Details

### How It Works

1. **Startup**: Service starts with Hyprland session
2. **Initial Apply**: Immediately applies your preferred monitor layout
3. **Event Monitoring**: Listens to Hyprland's event socket for monitor changes
4. **Auto-Reapply**: When monitors are added/removed, reapplies configuration
5. **Retry Logic**: If socket connection fails, retries every 5 seconds

### Dependencies

- Hyprland window manager
- systemd (for service management)
- bash (for scripting)
- hyprctl (comes with Hyprland)

### Environment Variables Used

- `$HYPRLAND_INSTANCE_SIGNATURE` - Hyprland session identifier
- `$XDG_RUNTIME_DIR` - User runtime directory (/run/user/1000)

## Author & License

Created: 2026-01-06
Author: Prabhanshu (prabhanshu11)
Tool: Claude Code (Sonnet 4.5)

This is free and unencumbered software released into the public domain.
