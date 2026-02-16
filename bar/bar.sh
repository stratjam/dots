#!/bin/bash

while true; do
	buf=$(ip addr | grep '^[0-9]*:' | tail -n 1 | awk '{ print $2 }')
	buf+=' '
	buf+=$(ip addr | grep 'inet ' | tail -n 1 | awk '{ print $2 }')
	buf+=' | '
	buf+=$(free -h | awk 'FNR == 2 { print $3 }')
	buf+=' | '
	buf+=$(($(cat /sys/class/power_supply/BAT0/charge_now) * 100 / $(cat /sys/class/power_supply/BAT0/charge_full)));
	buf+='% '
	buf+=$(cat /sys/class/power_supply/BAT0/status)
	buf+=' | '
	buf+=$(date +'%Y-%m-%d %H:%M')
	echo "$buf" | \
		magick -background black -font Liberation-Mono-Bold \
		-fill "#ffd700" -pointsize 16 label:@- \
		-rotate 270 -extent 1440x900 \
		~/bar/bar.png
	cat ~/notes.txt | \
		magick ~/bar/bar.png -background black -font Liberation-Mono-Bold \
		-size 1408x -fill "#ffd700" -pointsize 16 caption:@- -geometry +32+0 \
		-composite ~/bar/bar.png
	swww img ~/bar/bar.png -t none
	sleep 30;
done
