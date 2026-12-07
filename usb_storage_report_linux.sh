#!/bin/bash
# Extract Timestamp, Vendor, Product, and Serial Number strictly for USB Mass Storage devices

sudo journalctl -k -o short-iso | awk '
# Capture USB port descriptors as devices enumerate
/usb [0-9]+-[0-9.]+: Product:/ {
    match($0, /usb [0-9]+-[0-9.]+/)
    port = substr($0, RSTART, RLENGTH)
    sub(/.*Product: /, "", $0)
    prod[port] = $0
}
/usb [0-9]+-[0-9.]+: Manufacturer:/ {
    match($0, /usb [0-9]+-[0-9.]+/)
    port = substr($0, RSTART, RLENGTH)
    sub(/.*Manufacturer: /, "", $0)
    vend[port] = $0
}
/usb [0-9]+-[0-9.]+: SerialNumber:/ {
    match($0, /usb [0-9]+-[0-9.]+/)
    port = substr($0, RSTART, RLENGTH)
    sub(/.*SerialNumber: /, "", $0)
    ser[port] = $0
}

# Trigger output ONLY when the usb-storage or uas driver claims that port
/usb-storage [0-9]+-[0-9.]+:|uas [0-9]+-[0-9.]+:/ {
    ts = $1
    match($0, /[0-9]+-[0-9.]+/)
    port = "usb " substr($0, RSTART, RLENGTH)
    
    # Avoid duplicate rows for multi-LUN card readers on the same connection
    key = ts "_" port
    if (!(key in seen)) {
        seen[key] = 1
        printf "%-26s | %-18s | %-24s | %s\n", \
            ts, \
            (vend[port] ? vend[port] : "N/A"), \
            (prod[port] ? prod[port] : "N/A"), \
            (ser[port]  ? ser[port]  : "N/A")
    }
}' | awk 'BEGIN {
    printf "%-26s | %-18s | %-24s | %s\n", "TIMESTAMP", "VENDOR", "PRODUCT", "SERIAL NUMBER"
    print "-------------------------------------------------------------------------------------------"
} {print}'