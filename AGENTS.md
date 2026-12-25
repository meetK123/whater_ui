# Git workflow

- Start each new feature, fix, or task on a fresh `feature/<short-description>` branch from up-to-date `main`.
- Stage only changes for that task. Run relevant checks and tests before merging.
- Commit and push the task branch to `origin`, then merge it into `main` with a merge commit and push `main`.
- Verify that the remote main branch contains the task commit. Report any blocked pushes, required reviews, or unresolved conflicts. Never force-push or bypass branch protections.
