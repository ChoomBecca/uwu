#!/usr/bin/env bash
command -v cava >/dev/null 2>&1 || exit 127

bars="${1:-4}"
fps="${2:-24}"
cfg="${XDG_RUNTIME_DIR:-/tmp}/costasiella-cava.conf"

cat >"$cfg" <<CONF
[general]
bars = $bars
framerate = $fps
autosens = 1

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 100
bar_delimiter = 59
frame_delimiter = 10

[smoothing]
noise_reduction = 77
CONF

exec cava -p "$cfg"
