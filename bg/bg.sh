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
	# generate main status bar
	echo "$buf" | \
		magick -background black -font Liberation-Mono-Bold \
		-fill "#ffd700" -pointsize 16 label:@- \
		-rotate 270 -extent 1440x900 \
		~/bg/bg.png
	# add notes to background
	cat ~/notes.txt | \
		magick ~/bg/bg.png -background black -font Liberation-Mono-Bold \
		-size 1000x -fill "#ffd700" -pointsize 16 caption:@- -geometry +32+16 \
		-composite ~/bg/bg.png
	# put clownpiece in the corner
	magick ~/bg/bg.png ~/clownpiece.png -geometry +1110+390 -composite ~/bg/bg.png
	# refresh
	swww img ~/bg/bg.png -t none
	sleep 30;
done
