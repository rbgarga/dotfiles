#!/bin/sh

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Tele
# @raycast.mode silent

# Optional parameters:
# @raycast.icon ✈️
# @raycast.packageName Chat
# @raycast.description Bring tele (Telegram) to the front, or start it

# tele has the telegram tab of kitty (see ~/.config/kitty/kitty.conf);
# the window joins the tele daemon, which holds the account and notifies
exec "$HOME/.local/bin/kitty-tab" telegram
