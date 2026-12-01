#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/submodules
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir"

commit_at() {
    GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

# ui-kit: a small shared stylesheet library with two releases
git init -q -b main "$dir/ui-kit"
cd "$dir/ui-kit"
git config user.name "Jane Doe"
git config user.email "jane@example.com"

cat > buttons.css <<'EOF'
.button {
    padding: 0.5rem 1rem;
    border-radius: 0.25rem;
}
EOF
git add buttons.css
commit_at "2026-07-01T10:00:00+00:00" "Add button styles"
git tag v1.0.0

cat > links.css <<'EOF'
a {
    color: teal;
}
EOF
git add links.css
commit_at "2026-07-08T10:00:00+00:00" "Add link styles"
git tag v1.1.0

# site: the project that uses ui-kit
git init -q -b main "$dir/site"
cd "$dir/site"
git config user.name "Jane Doe"
git config user.email "jane@example.com"

cat > README.md <<'EOF'
# Site

A small website that uses the ui-kit styles.
EOF
git add README.md
commit_at "2026-07-02T10:00:00+00:00" "Add the README"

echo "Built $dir/ui-kit and $dir/site"
