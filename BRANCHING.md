# Branching and releases

## The branches

| Branch | What it is |
|---|---|
| `main` | What is released. Every release on it has a version tag. |
| `dev` | Where finished work is collected before the next release. |
| `feat/…`, `fix/…`, `chore/…` | One branch per task: a new feature, a bug fix, or other work (tooling, docs, dependencies). |
| `hotfix/…` | An urgent fix for something already released. |

Name task branches after the ClickUp task, for example `feat/p1-a03-login` or `fix/p2-b04-zone-error`.

## Everyday work

1. Start from the latest `dev`:
   ```sh
   git switch dev && git pull
   git switch -c feat/p1-a03-login
   ```
2. Commit and push your branch, then open a pull request **into `dev`**.
3. CI runs on the pull request. It must pass before merging.
4. Merge with **Squash and merge**, so each task becomes one commit on `dev`.
5. Every merge into `dev` builds new images, tagged with the short commit hash, and pushes them to ghcr.io.

## Making a release

1. Open a pull request **from `dev` into `main`** (the release pull request).
2. CI runs again. Merge with **Create a merge commit** (not squash), so `main` keeps the history.
3. Tag the merge commit on `main` with the new version and push the tag:
   ```sh
   git switch main && git pull
   git tag v0.2.0
   git push origin v0.2.0
   ```
4. The release workflow then:
   - checks the tag is `vMAJOR.MINOR.PATCH` and is on `main`
   - builds the images, tags them with the version and pushes them to ghcr.io
   - creates a GitHub release with notes listing the merged pull requests
   - waits for someone to approve the production deploy

### Which number to raise

- **MAJOR** (`v1.0.0` → `v2.0.0`): a change that breaks something others rely on, such as the `/internal` API.
- **MINOR** (`v1.2.0` → `v1.3.0`): new features that don't break anything.
- **PATCH** (`v1.2.3` → `v1.2.4`): bug fixes only.

## Hotfixes

For an urgent fix to a release, when `dev` has unreleased work you don't want to ship yet:

1. Start from `main`:
   ```sh
   git switch main && git pull
   git switch -c hotfix/wallet-rounding
   ```
2. Open a pull request **into `main`**, let CI pass, and merge it.
3. Tag a new PATCH version on `main` (for example `v1.2.4`) and push the tag.
4. Bring the fix back into `dev`: open a pull request from `main` into `dev` and merge it, so the fix isn't lost in the next release.

```
feat/… fix/… chore/… ──squash──▶ dev ──release PR (merge commit)──▶ main ──tag vX.Y.Z──▶ release
                                  ▲                                   │
                                  └────────── back-merge ◀── hotfix/… ┘
```
