#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/monorepo
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir"
cd "$dir"
git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"
# let clones ask for only some of the objects (GitHub allows this already)
git config uploadpack.allowFilter true

day=1
commit() {
    local date
    date=$(printf '2026-08-%02dT10:00:00+00:00' "$day")
    GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" git commit -q -m "$1"
    day=$((day + 1))
}

mkdir -p apps/web apps/admin packages/ui docs
printf '# Monorepo\n\nThe web app, the admin app, a shared UI package and the docs.\n' > README.md
printf 'console.log("web");\n' > apps/web/main.js
printf 'console.log("admin");\n' > apps/admin/main.js
printf '.button {\n    padding: 0.5rem 1rem;\n}\n' > packages/ui/buttons.css
printf '# Docs\n' > docs/index.md
git add .
commit "Set up the monorepo"

for n in 1 2 3 4 5; do
    printf 'console.log("web change %s");\n' "$n" >> apps/web/main.js
    git add apps/web/main.js
    commit "Change the web app ($n)"
    printf 'console.log("admin change %s");\n' "$n" >> apps/admin/main.js
    git add apps/admin/main.js
    commit "Change the admin app ($n)"
done

echo "Built $dir"
