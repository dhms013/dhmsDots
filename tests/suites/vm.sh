# shellcheck shell=bash
# test:summary=Removing the Windows VM deletes its disk, and nothing when it was not allowed to
# test:covers=bin/dhms-vm

fixture() {
  sandbox
  fake docker docker-compose docker-set
  mkdir -p "$SB_HOME/.windows-vm" "$SB_HOME/Windows" "$SB_HOME/.config/dhms-vm/windows"
  touch "$SB_HOME/.windows-vm/data.img" "$SB_HOME/Windows/mine.txt"
}

test_remove_deletes_the_disk() {
  local out
  fixture
  out=$(run FAKE_CONFIRM=0 dhms-vm remove 2>&1) || fail "$out"
  [[ ! -e $SB_HOME/.windows-vm ]] || fail "the disk is still there"$'\n'"$out"
  [[ -f $SB_HOME/Windows/mine.txt ]] || fail "the shared folder was deleted"
}

test_cancelled_remove_keeps_everything() {
  fixture
  run dhms-vm remove >/dev/null 2>&1
  [[ -f $SB_HOME/.windows-vm/data.img ]] || fail "the disk was deleted"
}

# The container may still be running then, with the disk in use.
test_refused_authorization_keeps_the_disk() {
  fixture
  mkdir -p "$SB_HOME/vm/windows"
  touch "$SB_HOME/vm/windows/docker-compose.yml"
  ! run FAKE_CONFIRM=0 "FAKE_FAIL=^pkexec" DHMS_VM_DIR=/home/tester/vm dhms-vm remove >/dev/null 2>&1 ||
    fail "reported success"
  [[ -f $SB_HOME/.windows-vm/data.img ]] || fail "the disk was deleted"
  [[ -d $SB_HOME/.config/dhms-vm/windows ]] || fail "the login was deleted"
}

test_linked_disk_folder_is_not_followed() {
  fixture
  mv "$SB_HOME/.windows-vm" "$SB_HOME/elsewhere"
  ln -s elsewhere "$SB_HOME/.windows-vm"
  run FAKE_CONFIRM=0 dhms-vm remove >/dev/null 2>&1
  [[ -f $SB_HOME/elsewhere/data.img ]] || fail "deleted files behind a link"
}
