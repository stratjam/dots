#!/bin/sh

echo "$(amixer get Master | grep dB | awk '{ print $2 " " $4 " " $5 " " $6 }') | $(cat /sys/class/power_supply/BAT0/capacity)% - $(cat /sys/class/power_supply/BAT0/status) | $(date)"
