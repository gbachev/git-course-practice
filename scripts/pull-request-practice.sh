#!/usr/bin/env bash
set -euo pipefail

dir=~/git-practice/pull-request
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi

mkdir -p "$dir"
cd "$dir"

commit() {
    GIT_AUTHOR_DATE="$1" GIT_COMMITTER_DATE="$1" git commit -q -m "$2"
}

# origin.git plays the part of GitHub
git init -q --bare -b main origin.git

# Jane's clone: the site, then a branch with a contact section
git clone -q origin.git jane 2> /dev/null
cd jane
git config user.name "Jane Doe"
git config user.email "jane@example.com"

cat > index.html <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>Jane Doe - Web Developer</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <h1>Jane Doe</h1>
    <p>Web developer. I build small, fast websites.</p>
</body>
</html>
EOF
git add index.html
commit "2026-04-06T09:00:00+02:00" "Add the home page"

printf 'body {\n    max-width: 40rem;\n    margin: 0 auto;\n}\n' > style.css
git add style.css
commit "2026-04-06T09:30:00+02:00" "Add the stylesheet"
git push -q -u origin main

git switch -q -c add-contact-section
cat > index.html <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>Jane Doe - Web Developer</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <h1>Jane Doe</h1>
    <p>Web developer. I build small, fast websites.</p>
    <section id="contact">
        <h2>Contact</h2>
        <p><a href="mailto:jnae@example.com">Email me</a></p>
    </section>
</body>
</html>
EOF
git add index.html
commit "2026-04-07T10:00:00+02:00" "Add a contact section"

printf 'body {\n    max-width: 40rem;\n    margin: 0 auto;\n}\n\n#contact a {\n    font-weight: bold;\n}\n' > style.css
git add style.css
commit "2026-04-07T10:20:00+02:00" "Make the contact link bold"
git push -q -u origin add-contact-section

# GitHub keeps every pull request under refs/pull/<number>/head; here we create pull request #1 by hand
git --git-dir=../origin.git update-ref refs/pull/1/head add-contact-section

# John's clone: he changes main while the pull request waits for review
cd ..
git clone -q origin.git john
cd john
git config user.name "John Doe"
git config user.email "john@example.com"
cat > index.html <<'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>Jane Doe - Portfolio</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <h1>Jane Doe</h1>
    <p>Web developer. I build small, fast websites.</p>
</body>
</html>
EOF
git add index.html
commit "2026-04-08T11:00:00+02:00" "Rename the page title"
git push -q origin main

echo "Ready: $dir"
echo "Jane's clone (on add-contact-section): $dir/jane"
echo "John's clone (on main): $dir/john"
