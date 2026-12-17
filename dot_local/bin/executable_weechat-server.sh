#!/bin/sh

export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Session options for WeeChat:
# - status off: WeeChat has its own status bar and every line counts on
#   the MacBook screen
# - mouse off: WeeChat does not use the mouse, and with tmux catching
#   clicks Terminal.app cannot open URLs (Cmd+double-click) or select text
if tmux has-session -t =weechat 2>/dev/null; then
	exec tmux attach-session -d -t =weechat \; \
	    set-option status off \; set-option mouse off
else
	exec tmux new-session -s weechat weechat \; \
	    set-option status off \; set-option mouse off
fi
