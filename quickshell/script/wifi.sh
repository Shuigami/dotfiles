#!/bin/sh

# Function to check if WiFi is disabled (interface DOWN or not present)
is_wifi_off() {
    # Check if interface exists
    if ! ip link show wlo1 >/dev/null 2>&1; then
        return 0  # WiFi off (interface doesn't exist)
    fi
    
    # Check if interface is explicitly DOWN (disabled via rfkill or ip link set down)
    if ip link show wlo1 2>/dev/null | grep -q "state DOWN"; then
        return 0  # WiFi off
    fi
    
    # Check if WiFi is blocked by rfkill
    if command -v rfkill >/dev/null 2>&1; then
        if rfkill list wifi 2>/dev/null | grep -q "Soft blocked: yes\|Hard blocked: yes"; then
            return 0  # WiFi off (blocked)
        fi
    fi
    
    return 1  # WiFi is on
}

# Function to output Wi-Fi icon based on signal strength
symbol() {
    # Check if WiFi is disabled
    if is_wifi_off; then
        echo "wifi-off"
        exit
    fi
    
    # Get the current connection info
    status=$(iw dev wlo1 link 2>/dev/null)
    
    # If WiFi is enabled but not connected
    if [ "$status" = "Not connected." ] || [ -z "$status" ] || echo "$status" | grep -q "Not connected"; then
        echo "wifi-disconnected"  # WiFi enabled but disconnected
        exit
    fi

    # Extract signal strength in dBm (example: "signal: -45 dBm")
    strength=$(echo "$status" | grep 'signal:' | awk '{print $2}')

    # Convert to positive value for easier handling
    abs_strength=$(( -1 * strength ))

    # Choose icon based on signal strength
    if [ "$abs_strength" -lt 50 ]; then
        echo "wifi-excellent"  # Excellent
    elif [ "$abs_strength" -lt 60 ]; then
        echo "wifi-good"  # Good
    elif [ "$abs_strength" -lt 70 ]; then
        echo "wifi-fair"  # Fair
    else
        echo "wifi-weak"  # Weak
    fi
}

# Function to print SSID
name() {
    # Check if WiFi is disabled
    if is_wifi_off; then
        echo "WiFi Off"
        exit
    fi
    
    # Try to get SSID with retries (connection might still be establishing)
    for i in 1 2 3 4 5; do
        ssid=$(iwgetid -r 2>/dev/null)
        if [ -n "$ssid" ]; then
            echo "$ssid"
            exit
        fi
        sleep 0.5
    done
    
    echo "Disconnected"
}

[ "$1" = "icon" ] && symbol && exit
[ "$1" = "name" ] && name && exit
