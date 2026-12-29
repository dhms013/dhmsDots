# shellcheck shell=bash
# test:summary=The graphics settings fit the driver this device uses
# test:covers=hypr/.config/hypr/envs.lua hypr/.config/hypr/hyprland.lua

NVIDIA_VARS=(LIBVA_DRIVER_NAME GBM_BACKEND __GLX_VENDOR_LIBRARY_NAME NVD_BACKEND)

test_nvidia_variables_are_set() {
  local out name
  needs nvidia
  out=$(load_config) || fail "$out"
  for name in "${NVIDIA_VARS[@]}"; do
    assert_contains "$out" "env"$'\t'"$name" "the NVIDIA driver needs these variables"
  done
}

test_nvidia_variables_are_absent() {
  local out name
  needs no-nvidia
  out=$(load_config) || fail "$out"
  assert_contains "$out" "env"$'\t'"XCURSOR_SIZE" "the other variables are still set"
  for name in "${NVIDIA_VARS[@]}"; do
    assert_lacks "$out" "env"$'\t'"$name" "they point at a driver this device does not have"
  done
}

# Ask the real driver, with the variables the config would set.
test_video_decoding_finds_its_driver() {
  local -a vars=()
  local out node want=""
  live
  command -v vainfo >/dev/null || skip "vainfo (package libva-utils) is not installed"
  mapfile -t vars < <(load_config | awk -F'\t' '$1 == "env" && $2 ~ /^(LIBVA_|NVD_)/ { print $2 "=" $3 }')
  has_nvidia && want=nvidia
  # With two graphics cards, take the one the variables are for.
  for node in "$SYS"/class/drm/renderD*; do
    [[ -e $node && $(readlink -f "$node/device/driver") == *"/$want"* ]] && break
  done
  [[ -e /dev/dri/${node##*/} ]] || skip "no graphics device to ask"
  out=$(env -u LIBVA_DRIVER_NAME -u NVD_BACKEND "${vars[@]}" vainfo --display drm --device "/dev/dri/${node##*/}" 2>&1) ||
    fail "vainfo failed with: ${vars[*]:-no extra variables}"$'\n'"$out"
}
