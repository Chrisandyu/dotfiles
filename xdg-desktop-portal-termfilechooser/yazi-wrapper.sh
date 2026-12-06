#!/bin/sh
# file picker for Firefox and other apps: yazi in the same floating kitty window as SUPER+E
TERMCMD="kitty --class yazi-float -o confirm_os_window_close=0" exec /usr/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh "$@"
