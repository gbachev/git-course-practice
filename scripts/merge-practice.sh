#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/git-practice/merge-practice"
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi
mkdir -p "$dir"
cd "$dir"

git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

n=0
commit() {
    n=$((n + 1))
    export GIT_AUTHOR_DATE="2026-12-01T10:0$n:00+01:00"
    export GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE"
    git commit -q -am "$1"
}

page() {
    printf '# About Jane Doe\n\n%s\n\n## Skills\n\n%s\n\n## Contact\n\nEmail: jane@example.com\n' "$1" "$2" > about.md
}

page "I build small, fast websites." "HTML and CSS"
git add about.md
commit "Add the about page"

git branch skills
git branch tagline

page "I build small, fast websites, with tests." "HTML and CSS"
commit "Mention the tests on the about page"

git switch -q -c links
printf 'GitHub: https://github.com/jane-doe\n' >> about.md
commit "Add a link to my GitHub profile"
printf 'Portfolio: https://jane-doe.github.io/portfolio/\n' >> about.md
commit "Add a link to the portfolio"

git switch -q skills
page "I build small, fast websites." "HTML, CSS and JavaScript"
commit "Add JavaScript to the skills"
page "I build small, fast websites." "HTML, CSS and JavaScript
Git and GitHub"
commit "Add Git to the skills"

git switch -q tagline
page "I build small, accessible websites." "HTML and CSS"
commit "Say the websites are accessible"

git switch -q main
echo "Done. The practice repository is in $dir"
