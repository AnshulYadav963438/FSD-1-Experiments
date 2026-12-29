#!/usr/bin/env bash
set -e
REPO="https://github.com/AnshulYadav963438/FSD-1-Experiments.git"
SRC="$(cd "$(dirname "$0")" && pwd)/files"
WORK="$(dirname "$SRC")/repo"

git config --global user.name >/dev/null || { echo 'Pehle chalayein: git config --global user.name "Aapka Naam"'; exit 1; }
git config --global user.email >/dev/null || { echo 'Pehle chalayein: git config --global user.email "github-wala@email.com"'; exit 1; }
[ -e "$WORK" ] && { echo "'repo' folder pehle se hai, use hata kar dobara chalayein"; exit 1; }

git clone "$REPO" "$WORK"
cd "$WORK"
git rev-parse --verify HEAD >/dev/null 2>&1 || git symbolic-ref HEAD refs/heads/main

save() { git add -f -- "$1"; git diff --cached --quiet || git commit -q -m "$2"; }

# baaki files: ek file, ek commit
cd "$SRC"
find . -type f ! -path ./README.md | sed 's|^\./||' | LC_ALL=C sort > ../list.txt
cd "$WORK"
while IFS= read -r f; do
  mkdir -p "$(dirname "$f")"
  cp "$SRC/$f" "$f"
  save "$f" "Add $f"
done < "$SRC/../list.txt"

# main README chaar hisson mein
total=$(wc -l < "$SRC/README.md")
for i in 1 2 3; do
  head -n $(( total * i / 4 )) "$SRC/README.md" > README.md
  save README.md "Update README (part $i)"
done
cp "$SRC/README.md" README.md
save README.md "Complete README"

echo "Total commits: $(git rev-list --count HEAD)"
git push -u origin HEAD
