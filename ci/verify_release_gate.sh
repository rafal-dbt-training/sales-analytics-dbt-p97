#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <dbt_project_object> <target>" >&2
  exit 2
fi

object="$1"
target="$2"

case "$target" in
  ci|prod) ;;
  *)
    echo "Unsupported target: $target" >&2
    exit 2
    ;;
esac

GATE_TESTS=(assert_sales_valid_order_ids assert_sales_totals assert_sales_region_kpis assert_sales_published_mart assert_monthly_kpis)

# Automatic checks below. Only edit GATE_TESTS above.
# A monthly model and its assertion must ship together. Check the actual
# stage independently of the learner's selection, before calling Snowflake.
root="$(cd "$(dirname "$0")/.." && pwd)"
model="$root/models/marts/mart_monthly_revenue_by_region.sql"
assertion="$root/tests/assert_monthly_kpis.sql"
required=(assert_sales_valid_order_ids assert_sales_totals assert_sales_region_kpis assert_sales_published_mart)
if [[ -f "$model" || -f "$assertion" || "${GITHUB_HEAD_REF:-}" == feature/monthly-regional-revenue ]]; then
  if [[ ! -s "$model" || ! -s "$assertion" ]]; then
    echo "M9 requires the monthly model and tests/assert_monthly_kpis.sql." >&2
    exit 1
  fi
  required+=(assert_monthly_kpis)
fi
if [[ "${GATE_TESTS[*]}" != "${required[*]}" ]]; then
  echo "Check GATE_TESTS. Expected in this order: ${required[*]}" >&2
  exit 1
fi

listed="$(snow dbt execute -x "$object" list \
  --resource-type test --select "${GATE_TESTS[@]}" \
  --target "$target" --output name)"
printf '%s\n' "$listed"
for test_name in "${required[@]}"; do
  if ! grep -Fxq "$test_name" <<<"${listed//$'\r'/}"; then
    echo "Missing or disabled release test: $test_name" >&2
    exit 1
  fi
done

# Keep the original CLI status and log, even on failure.
rc=0
result="$(snow dbt execute -x "$object" test \
  --select "${GATE_TESTS[@]}" --target "$target" --warn-error 2>&1)" || rc=$?
printf '%s\n' "$result"
if (( rc != 0 )); then exit "$rc"; fi

# Require each distinct named PASS and one clean dbt 1.12.3 Done line.
# Unrecognised or partial output requires inspection before release.
awk -v names="${required[*]}" '
BEGIN {
  n=split(names, list, " ")
  for (i=1; i<=n; i++) needed[list[i]]=1
}
{
  gsub(/\033\[[0-9;]*m/, "")
  gsub(/\r/, "")
  for (j=1; j<=NF; j++) {
    if ($j=="of" && j>1 && $(j-1) ~ /^[0-9]+$/ && $(j+2)=="PASS") {
      name=$(j+3)
      if ($(j+1)!=n || !(name in needed) || ++passed[name]!=1) bad=1
    }
    if ($j=="Done.") {
      summaries++
      for (k=j+1; k<=NF; k++) {
        if ($k ~ /^[A-Z_-]+=[0-9]+$/) {
          split($k, pair, "=")
          if (pair[1] in count) bad=1
          count[pair[1]]=pair[2]
        }
      }
    }
  }
}
END {
  for (name in needed) if (passed[name]!=1) {
    print "Expected one PASS for " name > "/dev/stderr"
    bad=1
  }
  if (summaries!=1 || count["PASS"]!=n || count["TOTAL"]!=n ||
      count["WARN"]!="0" || count["ERROR"]!="0" || count["SKIP"]!="0") bad=1
  for (key in count) if (key!="PASS" && key!="TOTAL" && count[key]!="0") bad=1
  if (bad) {
    print "Gate not confirmed. Inspect named PASS results and the Done summary." > "/dev/stderr"
    exit 1
  }
  print "Release gate verified: " n "/" n " named PASS"
}' <<<"$result"