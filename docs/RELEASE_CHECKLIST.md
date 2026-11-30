# Release checklist

Use this for the next reviewed candidate. Local passing tests, GitHub checks and the deployed Heroku release are separate evidence.

## Access and candidate

- Confirm authenticated Heroku access and the actual app identifier and public URL with its owner. The historical audit reported an expired token; recheck rather than infer current access or the app from an old deployment record.
- Confirm repository permissions for the intended actions. An owner must inspect current branch protection/rulesets, required checks, one approving review, auto-deploy and review-app settings. Historical access and settings observations do not establish current configuration.
- Preserve unrelated local work. The dirty fork cannot fast-forward over overlapping changes without first preserving/reconciling them. Do not reset, clean or overwrite it as a release shortcut.
- Publication of the local app, UI and documentation changes is authorized. Preserve upstream `1b5ca2c` and merged PRs #81–84 while preparing focused follow-up PRs; track the separate security update in PR #85. Capture the final candidate commit and diff; keep local environment files, databases and test artifacts out of the PRs. Publication authorization does not establish deployment authorization.

## Verification and review

- Use a disposable PostgreSQL test database, separate from development and production. Install the locked gems and a compatible Chrome/Chromium driver as described in the [README](../README.md#testing).
- Run the full local CI workflow and both suites sequentially so merged coverage comes from the candidate being reviewed. Include browser scenarios and real PostgreSQL concurrency/rollback tests. Record commands, results and candidate SHA; do not reuse the old preview's counts or coverage report.
- Require passing hosted checks for the actual PR head and one teammate's approval under [CONTRIBUTING.md](../CONTRIBUTING.md). Record fresh check URLs; historical local or hosted runs do not validate the current candidate.
- Review wallet ordering, invalid-input recovery, flick/keyboard betting, feed continuation, public-update isolation, earnings totals, settlement batching and nested rollback behavior. Confirm no sealed result or another user's controls/balance is shared.

## Deploy and operational checks

- Before an authorized merge, confirm whether it triggers deployment. Contributor guidance says main deploys; owner settings must establish the actual behavior.
- Deploy the reviewed commit through the project's chosen Heroku flow. Inspect release success and migration logs; `Procfile` runs `bin/rails db:migrate` in the release phase. Confirm deployed SHA equals the tested candidate SHA.
- Inspect the existing scheduler before adding jobs or services. Verify `bin/rails markets:lock_expired` runs on the agreed cadence, makes progress without visitors, and has visible logs/alerts. The task now drains batches of 100 and exits unsuccessfully after reporting failed market IDs while retaining healthy settlements.
- Verify public Cable delivery using the production PostgreSQL adapter, including two signed-in viewers, a guest, reconnect and missed-update recovery. Only public invalidations belong on the shared stream; personal state comes from each viewer's own request.
- Prepare fresh demo-owned markets through Studio. Rerunning seeds skips existing demo creators; never use a shared-data `db:reset` to refresh a presentation. Check clip availability and a betting window that covers the rehearsal.

## Public smoke test

Use a clean browser session at the actual public URL, on phone and desktop:

1. Sign in; load a playable clip and verify its freeze point and server-based countdown.
2. Place and edit bets using flick/keyboard controls, and verify balance, pool and ledger changes.
3. Reject a stale-page bet at the hard server lock; verify invalid inputs and rate-limit errors remain understandable.
4. Observe sealed settlement and the viewer's winnings/refund without leaving the feed. Verify another viewer and a guest receive only their own/public state.
5. Exercise cancellation/refund and a legacy manual result; verify no duplicate payout on refresh or a repeated scheduled run.
6. Load more clips; navigate Wallet/Studio history; check lifetime earnings and statistics remain correct.
7. Check `/up`, browser console/network errors, reconnect behavior and expired-cursor recovery. `/up` alone is not a functional release test.

Record release identifier, deployed SHA, CI URL, migration/scheduler evidence, rehearsal date and known limitations. Reconcile GitHub issues against [PROJECT_STATUS.md](PROJECT_STATUS.md) only after the reviewed behavior is verified; partial issues such as CSP/accessibility remain open.
