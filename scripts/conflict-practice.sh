#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/conflict
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir"
cd "$dir"
git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

commit() {
    GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

printf '# About\n\nJane Doe builds small websites.\nShe writes about HTML and CSS.\n' > about.md
printf 'body {\n    color: #222222;\n    background: #ffffff;\n}\n' > theme.css
git add about.md theme.css
commit "2026-03-10T09:00:00+01:00" "Add the about page and the theme"

git switch -q -c rewrite-about
printf '# About\n\nJane Doe builds accessible websites.\nShe writes about HTML and CSS.\n' > about.md
printf 'body {\n    color: #f5f5f5;\n    background: #1e1e1e;\n}\n' > theme.css
git add about.md theme.css
commit "2026-03-10T10:00:00+01:00" "Rewrite the about text and use a dark theme"

git switch -q main
printf '# About\n\nJane Doe builds small, fast websites.\nShe writes about HTML and CSS.\n' > about.md
printf 'body {\n    color: #111111;\n    background: #fafafa;\n}\n' > theme.css
git add about.md theme.css
commit "2026-03-10T11:00:00+01:00" "Say fast in the about text and lighten the theme"

echo "Ready: $dir"
echo "Run: cd $dir && git merge rewrite-about"
