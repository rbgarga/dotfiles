#!/bin/sh

export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Hide the tmux status line in this session: WeeChat has its own status
# bar and every line counts on the MacBook screen
if tmux has-session -t =weechat 2>/dev/null; then
	exec tmux attach-session -d -t =weechat \; set-option status off
else
	exec tmux new-session -s weechat weechat \; set-option status off
fi
