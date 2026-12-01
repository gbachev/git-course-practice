#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/add
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir"
cd "$dir"
git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

printf '<h1>Jane Doe</h1>\n<p>Web developer.</p>\n' > index.html
printf 'body {\n    font-family: system-ui, sans-serif;\n    line-height: 1.5;\n}\n\nh1 {\n    font-size: 2rem;\n}\n\np {\n    color: #333;\n}\n' > style.css
git add index.html style.css
GIT_AUTHOR_DATE="2026-02-02T09:00:00+01:00" GIT_COMMITTER_DATE="2026-02-02T09:00:00+01:00" git commit -q -m "Add the page and its styles"

printf 'body {\n    font-family: system-ui, sans-serif;\n    line-height: 1.6;\n}\n\nh1 {\n    font-size: 2.5rem;\n}\n\np {\n    color: #333;\n}\n' > style.css
printf 'weather service key: not-a-real-key\n' > api-key.txt

echo "Ready: $dir"
echo "Run: cd $dir && git status"
