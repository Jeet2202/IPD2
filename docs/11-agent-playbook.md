# 11. Playbook for AI agents and contributors

Short rules that keep the team's repo healthy. Follow them even if a task
description does not repeat them.

## Git and PRs

1. **Never push to `main`.** Push a feature branch and open a PR; the team
   merges after review. Do not merge your own PR unless the owner explicitly
   asks.
2. Branch from `main` (or from the branch your change depends on). Naming used
   here: `fix/<topic>`, `feat/<topic>`, `ui-<topic>`, `docs/<topic>`.
3. One concern per branch/PR. Commit only the files that belong to it.
   **Do not commit** generated iOS/macOS files (`oops/ios/**`, `oops/macos/**`
   Podfiles, `*.xcconfig`, `project.pbxproj`, `swiftpm/`), `analysis_options.yaml`
   tweaks you did not intend, screenshots (`*.png` at repo root), or `.env`.
4. Commit style: `type(scope): summary` + a body explaining *why* (see
   `git log`). **Do not add "Co-Authored-By: Claude" or "Generated with Claude
   Code" lines** to commits or PR bodies (owner's standing instruction).
5. PR description: what, how it was tested, what is *not* covered. Be honest
   about untested paths.
6. Use `gh` for PRs. If a PR depends on an unmerged branch, set its base to
   that branch and note it.
7. An isolated checkout avoids disturbing a dirty working tree:
   `git worktree add -b <branch> <path> main`, copy the files in, commit there.
   Avoid `git stash` around commands that regenerate files (`flutter analyze`
   rewrites iOS/macOS config and breaks `stash pop`).

## Secrets and privacy

- Never write secrets, passwords, tokens, API keys, database URIs, or real
  people's emails/phones into code, docs, commits, PRs or logs.
  `backend/.env` is local only.
- Don't send project/user details to outside services.
- Test accounts exist in the dev DB; ask the owner for them. They are not
  documented here on purpose.

## Shared database etiquette

The dev DB (`ally` on MongoDB Atlas) is shared and has real-looking accounts.

- Prefer read-only exploration. Create only clearly marked test data
  (`[E2E TEST]`, `@example.com`).
- Ask before deleting or editing existing users/bookings/services, and before
  running anything that messages users (`/notifications/broadcast`, refunds).
- When unit-testing, override `MONGODB_URI` to a dead address
  ([09-testing.md](09-testing.md)).
- Report exactly what test data you left behind.

## Before you call something done

- Backend: run `pytest tests` with the dead-URI override; compare with the
  baseline in [09-testing.md](09-testing.md) (new failures = your change).
- Flutter: `flutter analyze` (no new errors) and `flutter test`. For layout
  changes add a width/large-text widget test and look at it on a 360 dp device
  or emulator; hot reload picks up edits (`kill -USR1`).
- Exercise the real flow when you can (API calls or the emulator) and say which
  parts you did **not** verify.
- Update these docs when behaviour or setup changes.

## Working style that has worked well

- Verify claims in code or logs before stating them (e.g. a "mock email
  provider prints the OTP" assumption was wrong; the real provider fails and
  prints nothing).
- Prefer small, additive backend changes; backend edits made for UI work are
  fine if additive and nothing else breaks.
- When a change touches security (auth, admin, OTP), test the negative cases:
  no token, wrong role, other user's data, reuse, rate limits.
- Fix root causes, not symptoms: e.g. compare ids as strings, don't loosen
  permission checks.
- Be explicit about irreversible actions (merging, deleting, publishing) and
  confirm with the owner first.

## Useful commands

```bash
# backend
cd backend && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
curl localhost:8000/health ; curl -s localhost:8000/openapi.json | jq '.paths|keys|length'

# flutter
cd oops && flutter run -d <id> --dart-define=API_BASE_URL=http://<ip>:8000/api/v1
flutter build apk --debug --dart-define=API_BASE_URL=http://<LAN-IP>:8000/api/v1

# PRs
gh pr list --repo Jeet2202/IPD2 ; gh pr view <n> --json state,mergeable,reviews
```

## Where to look first

| Question | File |
|----------|------|
| Allowed booking status moves | `backend/app/booking/config.py` |
| All enums | `backend/app/utils/enums.py` |
| Settings / env | `backend/app/core/config.py` |
| Who may call an endpoint | `backend/app/auth/dependencies.py`, `app/core/dependencies.py` |
| Notification triggers | `backend/app/notifications/worker_events.py` |
| App API base URL | `oops/lib/config/environment.dart` |
| Demo-data switch | `oops/lib/config/demo_mode.dart` |
