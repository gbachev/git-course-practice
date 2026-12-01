#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/git-practice/revert-practice"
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
    git add -A
    git commit -q -m "$1"
}

printf '# Revert practice\n\nA stylesheet with a history to undo.\n' > README.md
printf 'body {\n    font-family: system-ui, sans-serif;\n    line-height: 1.5;\n}\n' > style.css
commit "Add the base styles"

printf '\na {\n    color: #0b5fff;\n}\n' >> style.css
commit "Add the link colour"

printf 'body {\n    font-family: Georgia, serif;\n    line-height: 1.5;\n}\n\na {\n    color: #0b5fff;\n}\n' > style.css
commit "Switch the body font to a serif"

printf '\nfooter {\n    margin-top: 2rem;\n}\n' >> style.css
commit "Add the footer styles"

git switch -q -c feature/dark-mode
printf 'body {\n    background: #111;\n    color: #eee;\n}\n' > dark.css
commit "Add the dark colour scheme"
{ printf '@import "dark.css";\n\n'; cat style.css; } > style.tmp
mv style.tmp style.css
commit "Load the dark colour scheme"

git switch -q main
printf '\n@media print {\n    footer {\n        display: none;\n    }\n}\n' >> style.css
commit "Hide the footer when printing"

n=$((n + 1))
export GIT_AUTHOR_DATE="2026-12-02T10:0$n:00+01:00"
export GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE"
git merge -q --no-ff -m "Merge branch 'feature/dark-mode'" feature/dark-mode > /dev/null

echo "Done. The practice repository is in $dir"
