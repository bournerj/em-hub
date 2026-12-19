#!/bin/zsh
# Mutation testing with Muter (brew install muter-mutation-testing/formulae/muter).
# Muter changes the code a little (flips a comparison, removes a call) and runs the
# tests. A change the tests do not notice is a "survivor": a behaviour nothing checks.
#
#   scripts/mutation-test.sh              all modules (takes ~15 minutes)
#   scripts/mutation-test.sh localstore   one module: localstore, session, today, actions
#
# Each module's config is Modules/muter/<name>.yml; reports are written to build/mutation/.
set -euo pipefail
cd "$(dirname "$0")/../Modules"
mkdir -p ../build/mutation

sources() {
  case $1 in
    localstore) echo "Sources/LocalStore" ;;
    session) echo "Sources/SessionComponent" ;;
    today) echo "Sources/TodayComponent" ;;
    actions) echo "Sources/ActionsComponent" ;;
  esac
}

targets=(${@:-localstore session today actions})
for name in $targets; do
  args=()
  for file in $(find "$(sources $name)" -name "*.swift" | grep -v "Data.swift\|Assembler"); do
    args+=(--files-to-mutate "$file")
  done
  echo "== $name =="
  muter run --configuration "muter/$name.yml" $args --skip-coverage --skip-update-check \
    --format plain --output "../build/mutation/$name.txt"
done
