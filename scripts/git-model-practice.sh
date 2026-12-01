#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/git-model
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir"
cd "$dir"
git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

commit_at() {
    GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

printf '<h1>Jane Doe</h1>\n' > index.html
git add index.html
commit_at "2026-03-02T10:00:00+00:00" "Add the home page"

mkdir css
printf 'body { margin: 0 auto; }\n' > css/style.css
git add css/style.css
commit_at "2026-03-03T10:00:00+00:00" "Add a stylesheet"

printf '<h1>Jane Doe</h1>\n<p>I build small websites.</p>\n' > index.html
git add index.html
commit_at "2026-03-04T10:00:00+00:00" "Add an about line"
git tag v0.1

git switch -q -c contact
printf '<h1>Contact</h1>\n' > contact.html
git add contact.html
commit_at "2026-03-05T10:00:00+00:00" "Add a contact page"

git switch -q main
printf 'body { margin: 0 auto; }\nfooter { color: gray; }\n' > css/style.css
git add css/style.css
commit_at "2026-03-06T10:00:00+00:00" "Style the footer"

GIT_AUTHOR_DATE="2026-03-07T10:00:00+00:00" GIT_COMMITTER_DATE="2026-03-07T10:00:00+00:00" \
    git merge -q --no-ff -m "Merge branch 'contact'" contact

git log --oneline --graph --all
