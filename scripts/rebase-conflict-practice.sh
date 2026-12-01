#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/git-practice/rebase-conflict"
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi
mkdir -p "$dir"
cd "$dir"

git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

n=0
commit() {
    n=$((n + 1))
    export GIT_AUTHOR_DATE="2026-12-02T10:0$n:00+01:00"
    export GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE"
    git commit -q -am "$1"
}

printf 'a {\n    color: #1d4ed8;\n}\n\nbody {\n    color: #222222;\n    background: #ffffff;\n}\n' > style.css
git add style.css
commit "Add the base styles"

git switch -q -c dark-mode
printf '\n@media (prefers-color-scheme: dark) {\n    body {\n        color: #eeeeee;\n        background: #111111;\n    }\n}\n' >> style.css
commit "Add a dark mode"
printf 'a {\n    color: #3b82f6;\n}\n' > top.css
tail -n +4 style.css >> top.css
mv top.css style.css
commit "Use a softer blue for links"
printf '\n@media (prefers-color-scheme: dark) {\n    a {\n        color: #93c5fd;\n    }\n}\n' >> style.css
commit "Make links lighter in dark mode"

git switch -q main
printf 'a {\n    color: #1e40af;\n}\n' > top.css
tail -n +4 style.css >> top.css
mv top.css style.css
commit "Make links darker for contrast"

git switch -q dark-mode
echo "Done. The practice repository is in $dir"
