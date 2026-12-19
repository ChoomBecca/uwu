#!/usr/bin/env bash
export LC_ALL=C
interval="${1:-1}"

hwmon_by_name() {
    local d
    for d in /sys/class/hwmon/hwmon*; do
        [[ "$(cat "$d/name" 2>/dev/null)" == "$1" ]] && { echo "$d"; return; }
    done
}
cpu_hw=$(hwmon_by_name k10temp)
[[ -z $cpu_hw ]] && cpu_hw=$(hwmon_by_name coretemp)
[[ -z $cpu_hw ]] && cpu_hw=$(hwmon_by_name zenpower)
gpu_hw=$(hwmon_by_name amdgpu)

gpu_busy=""
for f in /sys/class/drm/card*/device/gpu_busy_percent; do
    [[ -r $f ]] && { gpu_busy=$f; break; }
done
has_nvidia=0
command -v nvidia-smi >/dev/null 2>&1 && has_nvidia=1

bat=""
for b in /sys/class/power_supply/BAT*; do
    [[ -d $b ]] && { bat=$b; break; }
done

rd() { local _rv=0; [[ -r $1 ]] && read -r _rv <"$1"; printf -v "$2" "%s" "${_rv:-0}"; }
num() { local n; for n; do [[ ${!n} =~ ^-?[0-9]+$ ]] || printf -v "$n" null; done; }
exec {sleep_fd}<> <(:)
nap() { read -r -t "$1" -u "$sleep_fd" _ || true; }

declare -a pt pi
cpu_out=""
read_cpu() {
    local i=0 out=() name u n s id io irq sirq st rest t idl dt di
    while read -r name u n s id io irq sirq st rest; do
        [[ $name == cpu* ]] || break
        t=$((u + n + s + id + io + irq + sirq + st))
        idl=$((id + io))
        dt=$((t - ${pt[i]:-0}))
        di=$((idl - ${pi[i]:-0}))
        pt[i]=$t
        pi[i]=$idl
        if ((dt > 0)); then out+=($((1000 * (dt - di) / dt))); else out+=(0); fi
        ((i == 0)) && cpu_dt=$dt
        ((i++))
    done </proc/stat
    ncores=$((i > 1 ? i - 1 : 1))
    local IFS=,
    cpu_out="${out[*]}"
}

pagekb=$(($(getconf PAGESIZE 2>/dev/null || echo 4096) / 1024))
self=$$
declare -A pticks
proc_acc=0
procs="[]"
read_procs() {
    local - d pid line rest comm t r c dt score k i n=0 percore name arg
    local -a dirs=(/proc/[0-9]*) f ts=() tp=() tc=() tr=() tn=()
    set -f
    local -A now=()
    percore=$((proc_acc / ncores))
    proc_acc=0
    for d in "${dirs[@]}"; do
        pid=${d#/proc/}
        ((pid == self)) && continue
        { read -r line <"$d/stat"; } 2>/dev/null || continue
        rest=${line##*) }
        f=($rest)
        r=$((f[21] * pagekb))
        ((r > 0)) || continue
        t=$((f[11] + f[12]))
        now[$pid]=$t
        dt=$((t - ${pticks[$pid]:-$t}))
        c=0
        ((dt > 0 && percore > 0)) && c=$((dt * 1000 / percore))
        score=$((c * 100000000 + r))
        ((n == 5 && score <= ts[4])) && continue
        comm=${line#*(}
        comm=${comm%)*}
        for ((i = (n < 5 ? n : 4); i > 0 && score > ts[i - 1]; i--)); do
            ts[i]=${ts[i - 1]} tp[i]=${tp[i - 1]} tc[i]=${tc[i - 1]} tr[i]=${tr[i - 1]} tn[i]=${tn[i - 1]}
        done
        ts[i]=$score tp[i]=$pid tc[i]=$c tr[i]=$r tn[i]=$comm
        ((n < 5)) && ((n++))
    done
    pticks=()
    for k in "${!now[@]}"; do pticks[$k]=${now[$k]}; done
    local out=()
    for ((i = 0; i < n; i++)); do
        name=${tn[i]}
        if ((${#name} >= 15)); then
            arg=""
            { IFS= read -r -d '' arg <"/proc/${tp[i]}/cmdline"; } 2>/dev/null
            arg=${arg%% -*}
            arg=${arg##*/}
            [[ -n $arg ]] && name=$arg
        fi
        name=${name//[[:cntrl:]]/}
        name=${name//\\/\\\\}
        name=${name//\"/\\\"}
        out+=("{\"name\":\"$name\",\"cpu\":${tc[i]},\"rss\":${tr[i]}}")
    done
    local IFS=,
    procs="[${out[*]}]"
}

prx=0 ptx=0
read_net() {
    local ifc r t _ n=0
    rx=0 tx=0
    while IFS=$': \t' read -r ifc r _ _ _ _ _ _ _ t _; do
        ((n++ < 2)) && continue
        [[ $ifc == lo ]] && continue
        rx=$((rx + r)) tx=$((tx + t))
    done </proc/net/dev
}

read_mem() {
    local k v _
    mt=0 ma=0 swt=0 swf=0
    while read -r k v _; do
        case $k in
            MemTotal:) mt=$v ;;  MemAvailable:) ma=$v ;;
            SwapTotal:) swt=$v ;; SwapFree:) swf=$v ;;
        esac
    done </proc/meminfo
}

disks="[]"
read_disks() {
    disks=$(df -B1 --output=source,target,used,size \
        -x tmpfs -x devtmpfs -x efivarfs -x overlay -x squashfs -x fuse.portal 2>/dev/null |
        awk 'NR > 1 && $2 !~ "^/(run|snap|var/lib/docker|boot|efi)" && !seen[$1]++ {
            printf "%s{\"mount\":\"%s\",\"used\":%s,\"size\":%s}", (n++ ? "," : ""), $2, $3, $4 }' | sed 's/^/[/; s/$/]/')
    [[ -z $disks ]] && disks="[]"
}

nv_load=null nv_temp=null
if [[ -z $gpu_busy ]] && ((has_nvidia)); then
    coproc NV { exec nvidia-smi --query-gpu=utilization.gpu,temperature.gpu \
        --format=csv,noheader,nounits -lms $((interval * 1000)) 2>/dev/null; }
    trap 'kill "$NV_PID" 2>/dev/null' EXIT
    trap 'exit 0' TERM INT HUP
fi
read_nv() {
    local l t
    while [[ -n ${NV[0]:-} ]] && read -r -t 0 -u "${NV[0]}" 2>/dev/null; do
        IFS=', ' read -r -t 1 -u "${NV[0]}" l t || break
        nv_load=$l nv_temp=$t
    done
}

read_cpu
read_net
prx=$rx ptx=$tx
read_procs
tick=0

while true; do
    nap "$interval"
    read_cpu
    proc_acc=$((proc_acc + cpu_dt))
    read_net
    drx=$(((rx - prx) / interval)) dtx=$(((tx - ptx) / interval))
    ((drx < 0)) && drx=0
    ((dtx < 0)) && dtx=0
    prx=$rx ptx=$tx

    read_mem

    ctemp=null
    [[ -n $cpu_hw ]] && { rd "$cpu_hw/temp1_input" t; ctemp=$((t / 1000)); }

    gload=null gtemp=null
    if [[ -n $gpu_busy ]]; then
        rd "$gpu_busy" gload
        [[ -n $gpu_hw ]] && { rd "$gpu_hw/temp1_input" t; gtemp=$((t / 1000)); }
    elif ((has_nvidia)); then
        read_nv
        gload=$nv_load gtemp=$nv_temp
    fi
    num gload gtemp ctemp

    batj=null
    if [[ -n $bat ]]; then
        rd "$bat/capacity" cap
        rd "$bat/status" status
        [[ $status == 0 ]] && status=Unknown
        if [[ -r $bat/energy_now ]]; then
            rd "$bat/energy_now" now; rd "$bat/energy_full" full; rd "$bat/energy_full_design" design
            rd "$bat/power_now" power
        else
            rd "$bat/voltage_now" v
            rd "$bat/charge_now" now;  now=$((now * v / 1000000))
            rd "$bat/charge_full" full; full=$((full * v / 1000000))
            rd "$bat/charge_full_design" design; design=$((design * v / 1000000))
            rd "$bat/current_now" power; power=$((power * v / 1000000))
        fi
        power=${power#-}
        mins=null
        if ((power > 0)); then
            [[ $status == Discharging ]] && mins=$((now * 60 / power))
            [[ $status == Charging ]] && mins=$(((full - now) * 60 / power))
        fi
        health=null
        ((design > 0)) && health=$((full * 100 / design))
        rd "$bat/cycle_count" cycles
        num cycles cap
        status=${status//\"/}
        batj="{\"cap\":$cap,\"status\":\"$status\",\"mins\":$mins,\"watts\":$((power / 100000)),\"health\":$health,\"cycles\":$cycles}"
    fi

    ((tick % 2 == 1)) && read_procs
    ((tick++ % 10 == 0)) && read_disks

    printf '{"cpu":[%s],"ctemp":%s,"gload":%s,"gtemp":%s,' "$cpu_out" "$ctemp" "$gload" "$gtemp"
    printf '"mem":{"total":%s,"avail":%s,"swapTotal":%s,"swapFree":%s},' "$mt" "$ma" "$swt" "$swf"
    printf '"net":{"rx":%s,"tx":%s},"bat":%s,"disks":%s,"procs":%s}\n' "$drx" "$dtx" "$batj" "$disks" "$procs"
done
