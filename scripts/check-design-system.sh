#!/usr/bin/env bash
# Fails if any UI code outside the DesignSystem module styles things itself.
# Every colour, font, spacing value, icon and styled control must come from
# DesignSystem, so the look of the app is defined in exactly one place.
#
# Run it locally with: scripts/check-design-system.sh
set -uo pipefail
cd "$(dirname "$0")/.."

# Code that must only use the design system.
paths=(Modules/Sources/TodayUI Modules/Sources/EngineeringUI Modules/Sources/ServiceUI Modules/Sources/SecurityUI Modules/Sources/DeliveryUI Modules/Sources/FinanceUI Modules/Sources/PeopleUI Modules/Sources/RisksUI Modules/Sources/GoalsUI Modules/Sources/ActionsUI Modules/Sources/NavigationUI App/Sources)

# Pattern | what to use instead
rules=(
  '\.font\(|use .dsTextStyle(_:)'
  '\.fontWeight\(|use .dsTextStyle(_:)'
  '\.foregroundStyle\(|use .dsTextStyle(_:) or a DesignSystem component'
  '\.foregroundColor\(|use .dsTextStyle(_:) or a DesignSystem component'
  '\.tint\(|add a DSColor and a DesignSystem component'
  '\.background\(|add a DSColor and a DesignSystem component'
  '\bColor[.(]|use DSColor'
  '\bImage\(|use a DSIcon in a DesignSystem component'
  'systemName:|use DSIcon'
  'systemImage:|use DSIcon'
  '\.buttonStyle\(|use DSButton'
  '\.controlSize\(|use a DesignSystem component'
  '\.padding\(\s*[0-9]|use DSSpacing'
  '\.padding\(\.[a-zA-Z]+,\s*[0-9]|use DSSpacing'
  'spacing:\s*[0-9]|use DSSpacing'
  '\.frame\(|add a DesignSystem component'
  'ContentUnavailableView|use a DesignSystem component'
)

failed=0
for rule in "${rules[@]}"; do
  pattern="${rule%%|*}"
  fix="${rule#*|}"
  if matches=$(grep -rnE --include='*.swift' "$pattern" "${paths[@]}"); then
    while IFS= read -r match; do
      echo "error: ${match%%:*}:$(echo "$match" | cut -d: -f2): styling outside DesignSystem; $fix"
    done <<< "$matches"
    failed=1
  fi
done

if [ "$failed" -eq 0 ]; then
  echo "Design system check passed."
fi
exit "$failed"
