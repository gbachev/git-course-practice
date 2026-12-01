#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/history
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir"
cd "$dir"
git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

commit_at() {
    GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

john_at() {
    GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q --author="John Doe <john@example.com>" -m "$2"
}

cat > README.md <<'EOF'
# Dates

Small helpers for showing dates on a website.

## Helpers

- formatDate(date): the date as text
- daysBetween(start, end): whole days between two dates
EOF
git add README.md
commit_at "2026-03-02T10:00:00+00:00" "Add the README"

cat > dates.js <<'EOF'
export function formatDate(date) {
  return date.toLocaleDateString('en-GB');
}

export function daysBetween(start, end) {
  const ms = end - start;
  return Math.round(ms / 86400000);
}
EOF
git add dates.js
john_at "2026-03-03T10:00:00+00:00" "Add formatDate and daysBetween"

mkdir src
git mv dates.js src/dates.js
commit_at "2026-03-05T10:00:00+00:00" "Move dates.js into src/"

cat > src/dates.js <<'EOF'
export function formatDate(date) {
  return date.toISOString().slice(0, 10);
}

export function daysBetween(start, end) {
  const ms = end - start;
  return Math.round(ms / 86400000);
}
EOF
git add src/dates.js
john_at "2026-03-09T10:00:00+00:00" "Use ISO dates in formatDate"

git switch -q -c feature/relative-dates
cat >> src/dates.js <<'EOF'

export function timeAgo(date, now = new Date()) {
  const days = daysBetween(date, now);
  if (days === 0) return 'today';
  if (days === 1) return 'yesterday';
  return days + ' days ago';
}
EOF
git add src/dates.js
commit_at "2026-03-10T10:00:00+00:00" "Add timeAgo"

git switch -q main
cat > README.md <<'EOF'
# Dates

Small helpers for showing dates on a website.

## Helpers

- formatDate(date): the date as YYYY-MM-DD
- daysBetween(start, end): whole days between two dates
EOF
git add README.md
john_at "2026-03-11T09:00:00+00:00" "Say which format formatDate returns"

git switch -q feature/relative-dates
printf -- '- timeAgo(date): "today", "yesterday" or "3 days ago"\n' >> README.md
git add README.md
commit_at "2026-03-11T10:00:00+00:00" "List timeAgo in the README"

git switch -q main
GIT_AUTHOR_DATE="2026-03-12T10:00:00+00:00" GIT_COMMITTER_DATE="2026-03-12T10:00:00+00:00" \
    git merge -q --no-edit feature/relative-dates

cat > src/dates.js <<'EOF'
export function formatDate(date) {
    return date.toISOString().slice(0, 10);
}

export function daysBetween(start, end) {
    const ms = end - start;
    return Math.round(ms / 86400000);
}

export function timeAgo(date, now = new Date()) {
    const days = daysBetween(date, now);
    if (days === 0) return 'today';
    if (days === 1) return 'yesterday';
    return days + ' days ago';
}
EOF
git add src/dates.js
commit_at "2026-03-13T10:00:00+00:00" "Reformat src/dates.js with 4-space indent"

cat > src/dates.js <<'EOF'
export function formatDate(date) {
    return date.toISOString().slice(0, 10);
}

export function daysBetween(start, end) {
    const ms = end - start;
    return Math.floor(ms / 86400000);
}

export function timeAgo(date, now = new Date()) {
    const days = daysBetween(date, now);
    if (days === 0) return 'today';
    if (days === 1) return 'yesterday';
    return days + ' days ago';
}
EOF
git add src/dates.js
john_at "2026-03-16T10:00:00+00:00" "Round daysBetween down, not to the nearest day"

git switch -q -c feature/week-numbers
cat >> src/dates.js <<'EOF'

export function weekNumber(date) {
    const start = new Date(date.getFullYear(), 0, 1);
    return Math.ceil((daysBetween(start, date) + 1) / 7);
}
EOF
git add src/dates.js
commit_at "2026-03-17T10:00:00+00:00" "Add weekNumber"

printf -- '- weekNumber(date): the week of the year, from 1\n' >> README.md
git add README.md
commit_at "2026-03-18T10:00:00+00:00" "List weekNumber in the README"

git switch -q main
cat > src/days.js <<'EOF'
export function daysBetween(start, end) {
    const ms = end - start;
    return Math.floor(ms / 86400000);
}
EOF
cat > src/dates.js <<'EOF'
import { daysBetween } from './days.js';

export function formatDate(date) {
    return date.toISOString().slice(0, 10);
}

export function timeAgo(date, now = new Date()) {
    const days = daysBetween(date, now);
    if (days === 0) return 'today';
    if (days === 1) return 'yesterday';
    return days + ' days ago';
}
EOF
git add src/days.js src/dates.js
john_at "2026-03-19T10:00:00+00:00" "Move daysBetween into src/days.js"

git log --oneline --graph --all --decorate
