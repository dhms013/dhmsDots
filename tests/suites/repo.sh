# shellcheck shell=bash
# test:summary=Things every change must keep true: commands exist, docs link to real files, metadata is valid
# test:covers=*

# Names that look like one of our commands. Everything else must exist.
# shellcheck disable=SC2016
test_every_called_command_exists() {
  local missing="" file line name
  cd "$REPO" || exit 1
  while IFS=: read -r file line name; do
    [[ -x bin/$name ]] && continue
    grep -qxF -- "$name" tests/lib/not-commands.txt && continue
    missing+="  $name ($file:$line)"$'\n'
  done < <(
    git ls-files --cached --others --exclude-standard bin hypr shell herdr bash packages/scripts packages/migrations |
      grep -vE '\.(md|png|jpg|webp|svg|txt|json|py)$' | while IFS= read -r file; do
      [[ -f $file ]] || continue
      # Comment lines may name anything.
      awk -v file="$file" '!/^[[:space:]]*(#|\/\/|--)/ { print file ":" FNR ":" $0 }' "$file"
    done | perl -ne '
      next unless /^([^:]+):(\d+):(.*)$/;
      my ($f, $l, $t) = ($1, $2, $3);
      print "$f:$l:$1\n" while $t =~ m{(?<![\w./@-])((?:dhms|omarchy|pkg|migrate|restart)-[a-z0-9]+(?:-[a-z0-9]+)*)(?![\w/.=(-])}g;
    '
  )
  [[ -z $missing ]] || fail "Commands that do not exist in bin/. Fix the call, or add the name to"$'\n'"tests/lib/not-commands.txt if it is not a command:"$'\n'"$missing"
}

test_command_metadata() {
  local out
  out=$("$REPO/bin/dhms" commands --check 2>&1) || fail "$out"
}

test_doc_links() {
  local missing="" file link
  cd "$REPO" || exit 1
  while IFS= read -r file; do
    [[ -f $file ]] || continue
    while IFS= read -r link; do
      link=${link%%#*}
      [[ -z $link || $link =~ ^[a-z]+: ]] && continue
      [[ -e $(dirname -- "$file")/$link ]] || missing+="  $file -> $link"$'\n'
    done < <(grep -oP '\]\(\K[^)\s]+' "$file")
  done < <(git ls-files --cached --others --exclude-standard '*.md' | grep -v '/themeLists/')
  [[ -z $missing ]] || fail "Links to files that do not exist:"$'\n'"$missing"
}

test_scripts_are_executable() {
  local bad="" file
  cd "$REPO" || exit 1
  while IFS= read -r file; do
    [[ -f $file && ! -x $file && $(head -c 2 -- "$file") == '#!' ]] && bad+="  $file"$'\n'
  done < <(git ls-files --cached --others --exclude-standard bin)
  [[ -z $bad ]] || fail "Not executable, so \`dhms\` cannot find them:"$'\n'"$bad"
}

test_suites_have_headers() {
  local file key
  for file in "$REPO"/tests/suites/*.sh; do
    for key in summary covers; do
      grep -q "^# test:$key=." "$file" || fail "${file##*/} has no '# test:$key=' line"
    done
  done
}
