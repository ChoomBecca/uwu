#!/bin/sh
export MALLOC_CONF="${MALLOC_CONF:-narenas:2,background_thread:true,dirty_decay_ms:1000,muzzy_decay_ms:0}"
export MALLOC_ARENA_MAX=2
exec qs -c costasiella "$@"
