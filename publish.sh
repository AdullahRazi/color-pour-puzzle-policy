#!/usr/bin/env bash
# Publish privacy policy to GitHub Pages.
# Run once:  bash publish.sh
# Requires:  gh auth login  (one-time browser sign-in)
set -euo pipefail

REPO_NAME="color-pour-puzzle-policy"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if ! command -v gh >/dev/null 2>&1; then
  echo "Installing GitHub CLI..."
  brew install gh
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Sign in to GitHub (browser will open)..."
  gh auth login --web --git-protocol https
fi

USERNAME="$(gh api user --jq .login)"
echo "Logged in as: $USERNAME"

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  git init -b main
  git add index.html README.md
  git commit -m "Add Color Pour Puzzle privacy policy"
fi

if gh repo view "$USERNAME/$REPO_NAME" >/dev/null 2>&1; then
  echo "Repo exists — pushing update..."
  git remote remove origin 2>/dev/null || true
  git remote add origin "https://github.com/$USERNAME/$REPO_NAME.git"
  git push -u origin main
else
  echo "Creating public repo and pushing..."
  gh repo create "$REPO_NAME" --public --source=. --remote=origin --push \
    --description "Privacy policy for Color Pour Puzzle (Android)"
fi

echo "Enabling GitHub Pages..."
gh api "repos/$USERNAME/$REPO_NAME/pages" \
  -X POST \
  -f "build_type=legacy" \
  -f "source[branch]=main" \
  -f "source[path]=/" 2>/dev/null \
  || gh api "repos/$USERNAME/$REPO_NAME/pages" \
       -X PUT \
       -f "build_type=legacy" \
       -f "source[branch]=main" \
       -f "source[path]=/"

PAGES_URL="https://$USERNAME.github.io/$REPO_NAME/"
echo ""
echo "✅ Done!"
echo "Privacy policy URL (may take 1–2 min to go live):"
echo "  $PAGES_URL"
echo ""
echo "Paste this URL into Google Play Console → Store listing → Privacy policy"
