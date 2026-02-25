#!/bin/bash

WIDTH=1440
HEIGHT=900

magick -size ${WIDTH}x${HEIGHT} xc:black \
	~/clownpiece.png -geometry +1110+390 \
	-composite ~/status/base.png
