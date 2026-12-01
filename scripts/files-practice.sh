#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/files
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir"
cd "$dir"
git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

printf '<h1>Jane Doe</h1>\n<p>Web developer.</p>\n<p><a href="about.html">About me</a></p>\n' > index.html
printf '<h1>About</h1>\n<p>I build small, fast websites.</p>\n<p>I am learning Git and GitHub.</p>\n<p>I write about HTML and CSS.</p>\n' > about.html
printf '<h1>Coming soon</h1>\n' > old-page.html
printf 'Ideas for the site:\n- a projects section\n- a contact link\n' > notes.txt
printf 'build started\nbuild finished\n' > debug.log
git add .
GIT_AUTHOR_DATE="2026-02-09T09:00:00+01:00" GIT_COMMITTER_DATE="2026-02-09T09:00:00+01:00" git commit -q -m "Add the first pages, the notes and a build log"

echo "Ready: $dir"
echo "Run: cd $dir && git status"
