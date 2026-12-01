#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/bisect
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir/src" "$dir/tests"
cd "$dir"
git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

day=1
commit() {
    local date
    date=$(printf '2026-04-%02dT10:00:00+00:00' "$day")
    GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" git commit -q -m "$1"
    day=$((day + 1))
}

# step FILE LINE MESSAGE: add LINE to the end of FILE and commit it
step() {
    printf '%s\n' "$2" >> "$1"
    git add "$1"
    commit "$3"
}

cat > package.json <<'EOF'
{
    "name": "portfolio",
    "private": true,
    "type": "module",
    "scripts": {
        "test": "node --test"
    }
}
EOF

cat > src/projects.js <<'EOF'
export const projects = [
    { title: 'Weather Widget', year: 2025, tags: ['javascript', 'api'] },
    { title: 'Recipe Cards', year: 2025, tags: ['html', 'css'] },
    { title: 'Habit Tracker', year: 2026, tags: ['javascript', 'storage'] },
];

export function sortProjects(list) {
    return [...list].sort((a, b) => b.year - a.year || a.title.localeCompare(b.title));
}
EOF

cat > tests/projects.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { sortProjects } from '../src/projects.js';

test('sortProjects puts the newest project first', () => {
    const list = [
        { title: 'Old', year: 2024, tags: [] },
        { title: 'New', year: 2026, tags: [] },
    ];
    assert.deepEqual(sortProjects(list).map((p) => p.title), ['New', 'Old']);
});

test('sortProjects orders projects of the same year by title', () => {
    const list = [
        { title: 'Weather Widget', year: 2025, tags: [] },
        { title: 'Recipe Cards', year: 2025, tags: [] },
    ];
    assert.deepEqual(sortProjects(list).map((p) => p.title), ['Recipe Cards', 'Weather Widget']);
});

test('sortProjects does not change the original list', () => {
    const list = [
        { title: 'B', year: 2024, tags: [] },
        { title: 'A', year: 2026, tags: [] },
    ];
    sortProjects(list);
    assert.equal(list[0].title, 'B');
});
EOF

printf '# Portfolio\n' > README.md
git add .
commit "Add sortProjects and its tests"

step README.md "" "Add a blank line to the README"
step README.md "My personal site and the projects I built." "Describe the site in the README"
step style.css "body { max-width: 40rem; margin: 0 auto; }" "Add a stylesheet"
step style.css "h1 { font-size: 2rem; }" "Set the heading size"
step README.md "Run the tests with npm test." "Say how to run the tests"
step style.css "a { color: #0b5394; }" "Colour the links"
step style.css "ul { padding-left: 1.25rem; }" "Indent the project list"
step README.md "Projects are sorted newest first." "Explain the project order"
step style.css "li { margin-bottom: 0.5rem; }" "Space out the list items"
step style.css "footer { color: #666; }" "Grey out the footer"

# The commit that breaks sortProjects: it sorts the original list in place.
cat > src/projects.js <<'EOF'
export const projects = [
    { title: 'Weather Widget', year: 2025, tags: ['javascript', 'api'] },
    { title: 'Recipe Cards', year: 2025, tags: ['html', 'css'] },
    { title: 'Habit Tracker', year: 2026, tags: ['javascript', 'storage'] },
];

export function sortProjects(list) {
    return list.sort((a, b) => b.year - a.year || a.title.localeCompare(b.title));
}
EOF
git add src/projects.js
commit "Simplify sortProjects"

step style.css "header { margin-bottom: 2rem; }" "Add space under the header"
step README.md "The site has no build step." "Mention that there is no build step"
step style.css "code { font-size: 0.9em; }" "Shrink inline code"
step style.css "img { max-width: 100%; }" "Keep images inside the page"
step README.md "Licence: all rights reserved." "Add a licence line"
step style.css "h2 { margin-top: 2rem; }" "Add space above section titles"
step style.css "p { margin: 0 0 1rem; }" "Even out paragraph spacing"
step README.md "Contact: jane@example.com" "Add a contact line to the README"
step style.css "section { margin-bottom: 3rem; }" "Add space between sections"

git log --oneline
