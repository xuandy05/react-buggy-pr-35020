#!/bin/bash
# Script to push the react-buggy-pr-35020 repo to GitHub and create a PR
#
# This creates a repo with the bug from PR #35020 to test Greptile's bug detection

set -e

GITHUB_USER="xuandy05"
REPO_NAME="react-buggy-pr-35020"

echo "=============================================="
echo "Setting up GitHub repo for buggy PR #35020"
echo "=============================================="
echo ""
echo "GitHub User: $GITHUB_USER"
echo "Repo Name: $REPO_NAME"
echo ""

# Step 1: Create GitHub repo
echo "Step 1: Creating GitHub repository..."
if gh repo view "$GITHUB_USER/$REPO_NAME" &>/dev/null; then
    echo "✓ Repo already exists: $GITHUB_USER/$REPO_NAME"
else
    gh repo create "$REPO_NAME" --public --description "Test repo for Greptile bug detection - React PR #35020"
    echo "✓ Repo created"
fi

# Step 2: Add remote and push main
echo ""
echo "Step 2: Pushing main branch..."
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$GITHUB_USER/$REPO_NAME.git"
git checkout main
git push -u origin main

# Step 3: Push buggy branch
echo ""
echo "Step 3: Pushing buggy branch..."
git checkout buggy-branch
git push -u origin buggy-branch

# Step 4: Create PR
echo ""
echo "Step 4: Creating Pull Request..."
PR_URL=$(gh pr create \
    --repo "$GITHUB_USER/$REPO_NAME" \
    --base main \
    --head buggy-branch \
    --title "[compiler] Don't validate when effect cleanup function depends on effect localized setState state derived values" \
    --body "## Test PR for Greptile Bug Detection

This PR replicates the changes from facebook/react#35020 to test if Greptile's GitHub bot can detect a known bug.

### The Known Bug
The function is named \`getFnGlobalDeps\` but it should be \`getFnLocalDeps\` since it's getting local dependencies, not global dependencies.

**Bug location:** \`compiler/packages/babel-plugin-react-compiler/src/Validation/ValidateNoDerivedComputationsInEffects_exp.ts\` line 571

### Original PR
- URL: https://github.com/facebook/react/pull/35020
- Bug was caught by reviewer @mofeiZ
- Comment: \"small nit -- this should be LocalDeps right?\"

### Expected Greptile Detection
Greptile should identify the naming inconsistency with \`getFnGlobalDeps\` vs \`getFnLocalDeps\`.

### Commits
| Commit | SHA | Description |
|--------|-----|-------------|
| Parent (base) | \`f84fda3002cd17bc7d8fe2e42f5b888f111579c8\` | State before PR |
| Buggy | \`a0e4f1b8d35d62e8203e65e088fcff64a8987126\` | Original PR with naming bug |
| Fixed | \`9ea13dd3848c68fa70d135dbfb9d33b718a3c738\` | Final version with fix |
")

echo ""
echo "=============================================="
echo "✓ Setup Complete!"
echo "=============================================="
echo ""
echo "PR URL: $PR_URL"
echo ""
echo "Next steps:"
echo "1. Go to https://github.com/apps/greptile and install on your repo"
echo "2. Wait for Greptile bot to analyze the PR"
echo "3. Compare its findings to the known bug"
echo ""
