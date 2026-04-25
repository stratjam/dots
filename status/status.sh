#!/bin/bash

# put this (but ur values) in ~/status/env.sh
# and make it executable!
#export WIDTH=1440
#export HEIGHT=900
#export NOTEWIDTH=1000
#export NOTEX=16
#export STATWIDTH=376
#export STATX=1048
#export TOPY=36
#export DYNAMICBG=true

source ~/status/env.sh

genbg() {
	# add notes to background
	cat ~/notes.txt | \
		magick ~/status/base.png -background black -font Liberation-Mono-Bold \
		-size ${STATWIDTH}x -fill "#ffd700" -pointsize 16 caption:@- -geometry +${NOTEX}+${TOPY} \
		-composite /tmp/$USER-bg.png
	# server statuses
	STAT=""
	while read -r LINE || [ -n "${LINE}" ]; do
		read -r -a SERV <<<"$LINE"
		TYPE=${SERV[0]}
		NICK=${SERV[1]}
		ADDR=${SERV[2]}
		PORT=${SERV[3]}

		# minecraft status
		if [[ "$TYPE" == "mc" ]]; then
			ADDRSIZE=${#ADDR}
			# custom tcp packet witchcraft
			# ...explained
			# 001122223344...445555667777
			# 00 = size of section of packet equal to address size + 7
			# 11 = ???
			# 22 = game version 0x8606 = big endian 774 = 1.21.11 protocol version number
			# 33 = size of address
			# 44 = address string (variable length)
			# 55 = port number in big endian thats what that bitshift black magic is
			# 66 = next state, 0x01 means status
			# 77 = ???
			# I don't know what everything does I just know that
			# everything is necessary. This is my best guess but if
			# you know better please correct me.
			STAT+="$NICK: "$(printf "$(printf '\\x%x\\x00\\x86\\x06\\x%x%s\\x%x\\x%x\\x01\\x01\\x00' $(($ADDRSIZE + 7)) $ADDRSIZE $ADDR) $(($PORT >> 8)) $(($PORT & 0xff)))" | \
				nc -N -w5 $ADDR $PORT | grep -ao '{.*' | \
				jq -r '.version.name, .players.online, .players.max, .description.text' | \
				sed 's/§.//g' | \
				awk '{ printf $0; cnt+=1; if (cnt == 1) { printf " - " } else if (cnt == 2) { printf " / " } else { printf "\n" } }' | \
				(grep ^ || echo "Unreachable"))$'\n\n'
		# ping status
		elif [[ "$TYPE" == "ping" ]]; then
			TEMP=$(ping -c1 -w5 $ADDR | \
				tail -n +2 | \
				head -n 1)
			if [[ "$TEMP" == $'\n' ]]; then
				STAT+="$NICK: Unreachable"$'\n\n'
			else
				STAT+="$NICK: "$(echo $TEMP | awk '{print $(NF-1) $(NF)}' | tail -c +6)$'\n\n'
			fi
		# http status
		elif [[ "$TYPE" == "http" ]]; then
			STAT+="$NICK: "$(curl -s -o /dev/null -w "%{response_code}" $ADDR)$'\n\n'
		fi
	done <<<$(cat ~/status/servers.txt | grep -v "^#")
	echo "$STAT" | \
		magick /tmp/$USER-bg.png -background black -font Liberation-Mono-Bold \
		-size ${STATWIDTH}x -fill "#ffd700" -pointsize 16 caption:@- -geometry +${STATX}+${TOPY} \
		-composite /tmp/$USER-bg.png
	# refresh
	awww img /tmp/$USER-bg.png -t none
}

# hide cursor
echo -n $'\033[?25l'

cnt=60
while true; do
	# generate main status bar
	OUT=$'\r\033[1;33m'$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | sed s/ume//)" | "$(ip addr | grep '^[0-9]*:' | tail -n 1 | awk '{ print $2 }')" "$(ip addr | grep 'inet ' | tail -n 1 | awk '{ print $2 }')" | "$(free -h | awk 'FNR == 2 { print $3 }')" | "$(($(cat /sys/class/power_supply/BAT0/charge_now) * 100 / $(cat /sys/class/power_supply/BAT0/charge_full)))"% "$(cat /sys/class/power_supply/BAT0/status | head -c 3)" | "$(date +'%Y-%m-%d %T')$'\033[0J'
	echo -n $OUT
	if $DYNAMICBG ; then
		if [ $cnt -eq 60 ]; then
			genbg 2> /dev/null &
			let cnt=0
		fi
		let cnt++
	fi
	sleep 1
done
