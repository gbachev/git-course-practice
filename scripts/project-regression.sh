#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/project-regression
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir/src" "$dir/tests"
cd "$dir"
git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"
git config commit.gpgsign false
git config tag.gpgSign false

day=1
commit() {
    local date
    date=$(printf '2026-05-%02dT10:00:00+00:00' "$day")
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
commit "Render the project list from JavaScript"
GIT_COMMITTER_DATE="2026-05-01T12:00:00+00:00" git tag -a v1.0.0 -m "First release"

step README.md "Run the tests with npm test." "Say how to run the tests"
step CONTRIBUTING.md "# Contributing" "Start a contributing guide"
step CONTRIBUTING.md "Open a pull request for every change." "Ask for a pull request per change"
step SECURITY.md "# Security policy" "Add a security policy"
step style.css "body { max-width: 40rem; margin: 0 auto; }" "Add a stylesheet"
step style.css "li { margin-bottom: 0.5rem; }" "Space out the project list"

# The regression: same-year projects now come out in reverse title order.
cat > src/projects.js <<'EOF'
export const projects = [
    { title: 'Weather Widget', year: 2025, tags: ['javascript', 'api'] },
    { title: 'Recipe Cards', year: 2025, tags: ['html', 'css'] },
    { title: 'Habit Tracker', year: 2026, tags: ['javascript', 'storage'] },
];

export function sortProjects(list) {
    return [...list].sort((a, b) => b.year - a.year || b.title.localeCompare(a.title));
}
EOF
git add src/projects.js
commit "Tidy up sortProjects"

step CONTRIBUTING.md "Keep commit messages in plain English." "Describe the commit message style"
step style.css "a { color: #0b5394; }" "Colour the links"
step README.md "The site is live on GitHub Pages." "Link the live site in the README"
step style.css "footer { color: #666; }" "Grey out the footer"
step CONTRIBUTING.md "Run npm test before you push." "Ask contributors to run the tests"
step style.css "h2 { margin-top: 2rem; }" "Add space above section titles"

git log --oneline --decorate
