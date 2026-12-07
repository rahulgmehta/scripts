#!/bin/bash
# Query macOS unified logs for USB device connection activity over the last 24 hours
log show --predicate 'eventMessage CONTAINS[c] "USB" AND (eventMessage CONTAINS[c] "device" OR eventMessage CONTAINS[c] "connected")' --last 24h --style compact