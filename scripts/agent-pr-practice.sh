#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/agent-pr
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir/src" "$dir/tests"
cd "$dir"
git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

commit() {
    GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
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
git add .
commit "2026-05-04T09:00:00+00:00" "Add projects data, sortProjects and its tests"

# The branch below plays the part of a pull request opened by a coding agent
# for the issue "Count the projects that have a tag".
git switch -q -c agent/count-by-tag
git config user.name "Coding Agent"
git config user.email "agent@example.com"

cat > src/projects.js <<'EOF'
export const projects = [
    { title: 'Weather Widget', year: 2025, tags: ['javascript', 'api'] },
    { title: 'Recipe Cards', year: 2025, tags: ['html', 'css'] },
    { title: 'Habit Tracker', year: 2026, tags: ['javascript', 'storage'] },
];

export function sortProjects(list) {
    return [...list].sort((a, b) => b.year - a.year || a.title.localeCompare(b.title));
}

export function countByTag(list, tag) {
    return list.filter((project) => project.tags.includes(tag)).length;
}
EOF
git add src/projects.js
commit "2026-05-05T10:00:00+00:00" "Add countByTag"

cat > src/projects.js <<'EOF'
export const projects = [
    { title: 'Weather Widget', year: 2025, tags: ['javascript', 'api'] },
    { title: 'Recipe Cards', year: 2025, tags: ['html', 'css'] },
    { title: 'Habit Tracker', year: 2026, tags: ['javascript', 'storage'] },
];

export function sortProjects(list) {
    return [...list].sort((a, b) => b.year - a.year);
}

export function countByTag(list, tag) {
    return list.filter((project) => project.tags.includes(tag)).length;
}
EOF
cat > tests/projects.test.js <<'EOF'
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { sortProjects, countByTag } from '../src/projects.js';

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
    assert.deepEqual(sortProjects(list).map((p) => p.title), ['Weather Widget', 'Recipe Cards']);
});

test('sortProjects does not change the original list', () => {
    const list = [
        { title: 'B', year: 2024, tags: [] },
        { title: 'A', year: 2026, tags: [] },
    ];
    sortProjects(list);
    assert.equal(list[0].title, 'B');
});

test('countByTag counts the projects that have the tag', () => {
    const list = [
        { title: 'A', year: 2025, tags: ['javascript'] },
        { title: 'B', year: 2025, tags: ['css'] },
    ];
    assert.equal(countByTag(list, 'javascript'), 1);
});
EOF
git add src/projects.js tests/projects.test.js
commit "2026-05-05T10:20:00+00:00" "Simplify sortProjects and add tests for countByTag"

cat > package.json <<'EOF'
{
    "name": "portfolio",
    "private": true,
    "type": "module",
    "scripts": {
        "test": "node --test"
    },
    "devDependencies": {
        "lodash": "^4.17.21"
    }
}
EOF
git add package.json
commit "2026-05-05T10:30:00+00:00" "Add lodash for future helpers"

git config user.name "Jane Doe"
git config user.email "jane@example.com"
git switch -q main

echo "Ready: $dir"
echo "The agent's branch: agent/count-by-tag"
