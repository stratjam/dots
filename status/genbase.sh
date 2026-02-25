#!/bin/bash

source ~/status/env.sh

magick -size ${WIDTH}x${HEIGHT} xc:black \
	~/clownpiece.png -geometry +1110+390 \
	-composite ~/status/base.png
