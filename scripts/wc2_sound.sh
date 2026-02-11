#!/bin/bash
SOUNDS=(~/sounds/wc2/*.wav)
RANDOM_SOUND=${SOUNDS[$RANDOM % ${#SOUNDS[@]}]}
afplay "$RANDOM_SOUND" &
