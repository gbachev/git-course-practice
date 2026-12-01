#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/git-practice/force-push"
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi
mkdir -p "$dir"
cd "$dir"

# github.git stands in for the repository on GitHub; jane and john are two clones of it.
git init -q --bare -b main github.git

n=0
commit() {
    n=$((n + 1))
    export GIT_AUTHOR_DATE="2026-12-01T10:0$n:00+01:00"
    export GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE"
    git commit -q -am "$1"
}

page() {
    {
        printf '<!DOCTYPE html>\n<html lang="en">\n<head>\n'
        printf '    <meta charset="utf-8">\n    <title>Jane Doe</title>\n</head>\n<body>\n'
        printf '    <h1>Jane Doe</h1>\n    <p>Web developer.</p>\n'
        printf '%b' "$1"
        printf '</body>\n</html>\n'
    } > index.html
}

# Jane starts the project and pushes main.
git init -q -b main jane
cd jane
git config user.name "Jane Doe"
git config user.email "jane@example.com"
git remote add origin ../github.git
page ""
git add index.html
commit "Add the home page"
git push -q -u origin main

# Jane builds a footer on a branch and pushes it.
git switch -q -c feature/footer
page '    <footer>\n        <p>Jane Doe</p>\n    </footer>\n'
commit "Add a footer"
page '    <footer>\n        <p>Jane Doe, 2026</p>\n    </footer>\n'
commit "Add the year to the footer"
git push -q -u origin feature/footer
cd ..

# John clones, adds a README to main and pushes it.
git clone -q github.git john
cd john
git remote set-url origin ../github.git
git config user.name "John Doe"
git config user.email "john@example.com"
printf '# Jane Doe\n\nThe personal site of Jane Doe.\n' > README.md
git add README.md
commit "Add a README"
git push -q origin main

# John adds a commit to Jane's footer branch, but does not push it yet.
git switch -q feature/footer
page '    <footer>\n        <p>Jane Doe, 2026</p>\n        <p><a href="https://github.com/jane-doe">GitHub</a></p>\n    </footer>\n'
commit "Link the footer to GitHub"
cd ..

# Jane fetches and rebases her branch onto the new main.
cd jane
git fetch -q
n=$((n + 1))
export GIT_COMMITTER_DATE="2026-12-01T10:0$n:00+01:00"
git rebase -q origin/main
cd ..

echo "Ready: $dir"
echo "Run: cd $dir/jane && git status"
