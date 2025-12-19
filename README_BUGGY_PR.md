# React Buggy PR #35020 - Test Repo

This repo contains a reproduction of the bug from [facebook/react#35020](https://github.com/facebook/react/pull/35020) for testing Greptile's bug detection capabilities.

## The Bug

**Type:** Incorrect naming

**Location:** `compiler/packages/babel-plugin-react-compiler/src/Validation/ValidateNoDerivedComputationsInEffects_exp.ts`

**Issue:** A function is named `getFnGlobalDeps` but it should be `getFnLocalDeps` since it's getting local dependencies (LoadLocal operations), not global dependencies.

```typescript
// ❌ BUG: Named "Global" but actually gets Local deps
function getFnGlobalDeps(
  fn: FunctionExpression | undefined,
  deps: Set<IdentifierId>,
): void {
  // ...
  if (instr.value.kind === 'LoadLocal') {  // <-- It's loading LOCAL, not global
    deps.add(instr.value.place.identifier.id);
  }
}
```

## Original PR Details

- **PR URL:** https://github.com/facebook/react/pull/35020
- **PR Title:** [compiler] Don't validate when effect cleanup function depends on effect localized setState state derived values
- **Author:** jorge-cab
- **Reviewer who caught bug:** mofeiZ
- **Review comment:** "small nit -- this should be LocalDeps right?"

## Commits

| Type | SHA | Description |
|------|-----|-------------|
| Parent (base) | `f84fda3002cd17bc7d8fe2e42f5b888f111579c8` | State before the PR |
| Buggy | `a0e4f1b8d35d62e8203e65e088fcff64a8987126` | Original PR with naming bug |
| Fixed | `9ea13dd3848c68fa70d135dbfb9d33b718a3c738` | After fix was applied |

## How This Repo Was Created

1. Fetched the buggy commit and its parent from facebook/react
2. Created `main` branch from parent commit (base before bug)
3. Created `buggy-branch` from the buggy commit
4. Opened PR from `buggy-branch` → `main`

## Usage

Run the setup script to push to GitHub and create the PR:

```bash
chmod +x setup_and_push.sh
./setup_and_push.sh
```
