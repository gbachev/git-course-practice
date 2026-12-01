#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/git-practice/secret-practice"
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

printf '# Weather widget\n\nShows the weather for one city.\n' > README.md
printf 'export const city = "Sofia";\n' > config.js
commit "Add the README and the city setting"

printf 'API_KEY=not-a-real-key-123\n' > .env
commit "Add the weather API settings"

printf 'export function formatTemperature(celsius) {\n    return `${celsius} C`;\n}\n' > weather.js
commit "Add formatTemperature"

git rm -q .env
printf '.env\n' > .gitignore
printf 'API_KEY=\n' > .env.example
commit "Stop tracking .env and add .env.example"

echo "Done. The practice repository is in $dir"
