#!/bin/sh

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title WeeChat
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 💬
# @raycast.packageName Chat
# @raycast.description Bring WeeChat to the front, or start it

# WeeChat has the irc tab of kitty (see ~/.config/kitty/kitty.conf):
# mosh to the tmux session of WeeChat on garga-freebsd-dev
exec "$HOME/.local/bin/kitty-tab" irc
