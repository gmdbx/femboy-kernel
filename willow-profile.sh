#!/system/bin/sh
# Apply temporary settings after boot. LineageOS owns governor policy at boot.
set -eu
gpu=/sys/class/kgsl/kgsl-3d0
cpu=/sys/devices/system/cpu/cpufreq

case "${1:-status}" in
  status)
    echo "GPU OC: $(cat "$gpu/gpu_oc"); GPU clock: $(cat "$gpu/gpuclk") Hz"
    for policy in "$cpu"/policy*; do
      echo "${policy##*/}: $(cat "$policy/scaling_governor"), max $(cat "$policy/scaling_max_freq") kHz"
    done
    ;;
  gpu-oc-on|gpu-oc-off)
    value=0
    [ "$1" != gpu-oc-on ] || value=1
    echo "$value" > "$gpu/gpu_oc"
    cat "$gpu/gpu_oc"
    ;;
  battery)
    # Choose only advertised frequencies, below existing limits.
    # The GPU power levels are ordered fastest first and omit the off state here.
    echo 0 > "$gpu/gpu_oc"
    maxlevel=$(cat "$gpu/max_pwrlevel")
    if [ "$maxlevel" -lt 3 ]; then echo 3 > "$gpu/max_pwrlevel"; fi
    for policy in "$cpu"/policy*; do
      maximum=$(cat "$policy/cpuinfo_max_freq")
      current=$(cat "$policy/scaling_max_freq")
      minimum=$(cat "$policy/scaling_min_freq")
      limit=$((maximum * 80 / 100))
      target=0
      for freq in $(cat "$policy/scaling_available_frequencies"); do
        if [ "$freq" -le "$limit" ] && [ "$freq" -le "$current" ] && [ "$freq" -ge "$minimum" ] && [ "$freq" -gt "$target" ]; then
          target=$freq
        fi
      done
      if [ "$target" -gt 0 ]; then echo "$target" > "$policy/scaling_max_freq"; fi
      if grep -qw schedutil "$policy/scaling_available_governors"; then echo schedutil > "$policy/scaling_governor"; fi
    done
    ;;
  *) echo "Usage: sh willow-profile.sh [status|battery|gpu-oc-on|gpu-oc-off]" >&2; exit 2 ;;
esac
