#!/bin/bash
# Search systemd journal for USB connection events across boots
echo "=== Recent USB Connection Logs ==="
sudo journalctl -k | grep -iE "usb [0-9]+-[0-9]+: (new|product|manufacturer|serialnumber|disconnect)" | tail -n 30