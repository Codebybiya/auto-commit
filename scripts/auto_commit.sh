#!/usr/bin/env bash
# Makes a varying number of small commits per day.
#
# Each day gets a target picked from the date:
#   60% of days -> 3 or 4 commits
#   30% of days -> 7 or 8 commits
#   10% of days -> 10 commits
# The workflow calls this every INTERVAL_HOURS. Each call looks at how many
# commits were already made today and how many runs are left, then makes
# 0, 1 or more commits so the day ends on target, spread across the day.
#
# Env:
#   TIMEZONE        tz name that defines "today" (default UTC)
#   INTERVAL_HOURS  hours between scheduled runs (default 2)
#   FORCE           "true" = make at least one commit now
set -euo pipefail

export TZ="${TIMEZONE:-UTC}"
interval="${INTERVAL_HOURS:-2}"
log_file="activity.log"
prefix="activity:"

today=$(date +%F)
hour=$((10#$(date +%H)))

# Today's target, fixed for the whole day (derived from date + repo name).
seed=$(printf '%s' "$today-${GITHUB_REPOSITORY:-local}" | sha256sum | cut -c1-8)
n=$((16#$seed))
roll=$((n % 100))
pick=$(((n / 100) % 2))
if   [ "$roll" -lt 60 ]; then target=$((3 + pick))
elif [ "$roll" -lt 90 ]; then target=$((7 + pick))
else                          target=10
fi

# Commits this tool already made today.
done_today=$(git log -n 300 --grep="^$prefix" --date=format-local:%F --pretty=%ad 2>/dev/null \
  | grep -c "^$today$" || true)

remaining=$((target - done_today))
slots_left=$(((23 - hour) / interval + 1))

count=0
if [ "$remaining" -gt 0 ]; then
  count=$((remaining / slots_left))
  if [ $((RANDOM % slots_left)) -lt $((remaining % slots_left)) ]; then
    count=$((count + 1))
  fi
fi
if [ "${FORCE:-false}" = "true" ] && [ "$count" -lt 1 ]; then
  count=1
fi

echo "date=$today tz=$TZ target=$target done=$done_today runs_left=$slots_left -> committing $count"

for _ in $(seq 1 "$count"); do
  done_today=$((done_today + 1))
  stamp=$(date '+%Y-%m-%d %H:%M:%S %z')
  echo "$stamp  #$done_today" >> "$log_file"
  git add "$log_file"
  git commit -q -m "$prefix $today #$done_today"
done

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "count=$count" >> "$GITHUB_OUTPUT"
fi
