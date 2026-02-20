#!/bin/bash

WIDTH=1440
HEIGHT=900
NOTEWIDTH=1000
NOTEX=32
STATWIDTH=376
STATX=1048

while true; do
	# generate main status bar
	echo "$(ip addr | grep '^[0-9]*:' | tail -n 1 | awk '{ print $2 }') $(ip addr | grep 'inet ' | tail -n 1 | awk '{ print $2 }') | $(free -h | awk 'FNR == 2 { print $3 }') | $(($(cat /sys/class/power_supply/BAT0/charge_now) * 100 / $(cat /sys/class/power_supply/BAT0/charge_full)))% $(cat /sys/class/power_supply/BAT0/status) | $(date +'%Y-%m-%d %H:%M')" | \
		magick -background black -font Liberation-Mono-Bold \
		-fill "#ffd700" -pointsize 16 label:@- \
		-rotate 270 -extent ${WIDTH}x${HEIGHT} \
		/tmp/$USER-bg.png
	# add notes to background
	cat ~/notes.txt | \
		magick /tmp/$USER-bg.png -background black -font Liberation-Mono-Bold \
		-size ${NOTEWIDTH}x -fill "#ffd700" -pointsize 16 caption:@- -geometry +${NOTEX}+16 \
		-composite /tmp/$USER-bg.png
	# minecraft server statuses
	STAT=""
	while read -r LINE || [ -n "${LINE}" ]; do
		read -r -a SERV <<<"$LINE"
		ADDR=${SERV[0]}
		ADDRSIZE=${#ADDR}
		PORT=${SERV[1]}

		STAT+=$(printf "$(printf '\\x%x\\x00\\x86\\x06\\x%x%s\\x%x\\x%x\\x01\\x01\\x00' $(($ADDRSIZE + 7)) $ADDRSIZE $ADDR) $(($PORT >> 8)) $(($PORT & 0xff)))" | \
			nc -N -w5 $ADDR $PORT | grep -ao '{.*' | \
			jq -r '.version.name, .players.online, .players.max, .description.text' | \
			sed 's/§.//g' | \
			awk '{ printf $0; cnt+=1; if (cnt == 1) { printf " - " } else if (cnt == 2) { printf " / " } else { printf "\n" } }' | \
			(grep ^ || echo "$ADDR Unreachable"))$'\n\n'
	done < ~/bg/servers.txt
	echo "$STAT" | \
		magick /tmp/$USER-bg.png -background black -font Liberation-Mono-Bold \
		-size ${STATWIDTH}x -fill "#ffd700" -pointsize 16 caption:@- -geometry +${STATX}+16 \
		-composite /tmp/$USER-bg.png
	# put clownpiece in the corner
	magick /tmp/$USER-bg.png ~/clownpiece.png -geometry +1110+390 -composite /tmp/$USER-bg.png
	# refresh
	swww img /tmp/$USER-bg.png -t none
	sleep 30;
done
