#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/git-practice/reflog-practice"
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi
mkdir -p "$dir"
cd "$dir"

git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

n=0
commit() {
    n=$((n + 1))
    export GIT_AUTHOR_DATE="2026-12-03T10:0$n:00+01:00"
    export GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE"
    git add -A
    git commit -q -m "$1"
}

printf '# Reflog practice\n' > README.md
commit "Add a README"
printf 'Weather Widget\n' > projects.txt
commit "List the first project"
printf 'Recipe Cards\n' >> projects.txt
commit "Add Recipe Cards to the projects"
printf 'Habit Tracker\n' >> projects.txt
commit "Add Habit Tracker to the projects"

git switch -q -c feature/gallery
printf 'weather.png\n' > gallery.txt
commit "Start the gallery"
printf 'recipes.png\n' >> gallery.txt
commit "Add a screenshot of Recipe Cards"

git switch -q main
printf 'Jane Doe, jane@example.com\n' > contact.txt
commit "Add the contact details"

echo "Done. The practice repository is in $dir"
