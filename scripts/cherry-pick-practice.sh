#!/usr/bin/env bash
set -euo pipefail

dir="$HOME/git-practice/cherry-pick"
if [ -e "$dir" ]; then echo "$dir already exists. Delete it first: rm -rf $dir"; exit 1; fi
mkdir -p "$dir/src"
cd "$dir"

git init -q -b main
git config user.name "Jane Doe"
git config user.email "jane@example.com"

n=0
commit() {
    n=$((n + 1))
    export GIT_AUTHOR_DATE="2026-12-03T10:$((10 + n)):00+01:00"
    export GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE"
    git add .
    git commit -q -m "$1"
}

printf "export function formatPrice(cents) {\n    return '\$' + cents / 100;\n}\n" > src/price.js
commit "Add formatPrice"
printf "export const cart = [];\n" > src/cart.js
commit "Add the cart"

git branch release/1.0
git branch feature/search
git switch -q feature/search
printf "export const searchPlaceholder = 'Search the shop';\n" > src/search-page.js
commit "Add the search page"
git switch -q main

printf "export const cart = [];\nexport const discount = 0;\n" > src/cart.js
commit "Add a discount to the cart"
printf "export function formatPrice(cents) {\n    return '\$' + (cents / 100).toFixed(2);\n}\n" > src/price.js
commit "Show prices with two decimals"
printf "export const wishlist = [];\n" > src/wishlist.js
commit "Add the wishlist"
printf "export function search(items, text) {\n    return items.filter((item) => item.includes(text));\n}\n" > src/search.js
commit "Add a search function"
printf "export function search(items, text) {\n    const query = text.toLowerCase();\n    return items.filter((item) => item.toLowerCase().includes(query));\n}\n" > src/search.js
commit "Make search ignore case"

echo "Done. The practice repository is in $dir"
