#!/bin/sh

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Neomutt
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 📬
# @raycast.packageName Mail
# @raycast.description Bring neomutt to the front, or start it

# neomutt has the mail tab of kitty (see ~/.config/kitty/kitty.conf)
exec "$HOME/.local/bin/kitty-tab" mail
