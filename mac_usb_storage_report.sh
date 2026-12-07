#!/bin/bash
# Extract Timestamp, Vendor, Product, and Serial Number for USB Mass Storage devices on macOS

echo "=== 1. Currently Connected USB Storage Descriptors (Exact Vendor & Serial) ==="
python3 -c '
import subprocess, plistlib

raw = subprocess.check_output(["system_profiler", "SPUSBDataType", "-xml"])
data = plistlib.loads(raw)

def scan_usb(items):
    for item in items:
        # Check if device has storage media (volumes or bsd_name)
        if "Media" in item or "volumes" in item or "bsd_name" in item:
            print(f"Vendor: {item.get(\"manufacturer\", \"N/A\")} | "
                  f"Product: {item.get(\"_name\", \"N/A\")} | "
                  f"Serial: {item.get(\"serial_num\", \"N/A\")} | "
                  f"BSD: {item.get(\"bsd_name\", \"N/A\")}")
        if "_items" in item:
            scan_usb(item["_items"])

for bus in data:
    if "_items" in bus:
        scan_usb(bus["_items"])
'

echo ""
echo "=== 2. Historical USB Mass Storage Connection Events (Last 7 Days) ==="
log show --predicate '
  (process == "kernel" AND (eventMessage CONTAINS[c] "IOUSBMassStorage" OR eventMessage CONTAINS[c] "USBMSC")) OR
  (process == "diskarbitrationd" AND eventMessage CONTAINS[c] "USB")
' --last 7d --style compact | awk '
BEGIN {
    printf "%-22s | %-18s | %s\n", "TIMESTAMP", "SUBSYSTEM", "EVENT / DEVICE DETAILS"
    print "-------------------------------------------------------------------------------------------"
}
/IOUSBMassStorage|USBMSC|diskarbitrationd/ {
    ts = $1 " " $2
    subsys = $4
    # Strip timestamp and header columns to isolate the device message
    msg = $0
    sub(/^[^:]+:[0-9]+\.[0-9]+ [A-Za-z]+ [^ ]+ /, "", msg)
    printf "%-22s | %-18s | %s\n", ts, subsys, msg
}'