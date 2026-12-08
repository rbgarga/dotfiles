#!/bin/sh

action=$1

case "$action" in
	up)
		cmd="vol.volume=+0.1"
		;;
	down)
		cmd="vol.volume=-0.1"
		;;
	[0-9.]*)
		cmd="vol.volume=$action"
		;;
	mute)
		cmd="vol.mute=on"
		;;
	unmute)
		cmd="vol.mute=off"
		;;
	toggle)
		cmd="vol.mute=toggle"
		;;
	*)
		exit 1
esac

mixer $cmd >/dev/null 2>&1

# Refresh the volume module of waybar (custom/vol, signal 8: SIGRTMIN 65 + 8)
pkill -73 -x waybar 2>/dev/null || true
