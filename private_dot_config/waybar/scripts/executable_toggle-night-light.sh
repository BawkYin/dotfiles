#!/usr/bin/bash
if pgrep -x wlsunset > /dev/null; then
    pkill wlsunset
    notify-send "护眼模式" "已关闭" -t 1000
else
    wlsunset -l 30.27 -L 120.15 -t 4500 -T 5000 &
    notify-send "护眼模式" "已开启 4500K~5000K" -t 1000
fi
