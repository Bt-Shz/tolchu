# Project status

## Upstream sync — 2026-11-29

Local `main` now matches upstream `4f735e3` (PR80), with the consolidated follow-up work preserved as uncommitted changes. Desktop chrome, session hover cards and phone fallback are integrated with feed pagination and live updates. Duplicate browser step definitions introduced by the overlap were removed; wallet browser helpers now wait for cached rendering and menu animation completion.

Full `bin/ci` passes against the dedicated `tolchu_sync_test` database: 475 RSpec examples, 129 Cucumber scenarios / 1,167 steps, 99.88% measured Ruby line coverage and 95.61% branch coverage, plus RuboCop and all security audits. Desktop/phone screenshots were visually reviewed. Local development feed and `/up` return HTTP 200 at `http://localhost:3000`. Verification log: `.local/upstream-sync/ci-final.log`.

No commits, pushes or deployments were made. The GitHub fork has not been updated. A pre-sync recovery snapshot remains in the Git stash named `pre-upstream-sync local consolidation`; the earlier external consolidation-backup directory no longer exists. The sections below are historical records.

## Local consolidation — 2026-11-29

`/home/shz/1study/tolchuFork` is the working checkout for all future changes and fork PRs. The local follow-up code and tests previously in `/home/shz/1study/tolchu` have been integrated here, including the halfway-freeze help text from `tolchu-ci-repair`. Existing fork work and planning notes are preserved. No commits, pushes or deployments were made during consolidation. The audit below records historical GitHub/access state, not a fresh check of those services.

Recovery archive: `/home/shz/1study/tolchu-consolidation-backup/before-consolidation.tar.gz`. It contains the original checkouts, including local runtime files; keep it private and out of Git. It is a recovery snapshot, not another checkout to synchronize.

Both extra folders have been removed. All original regular files in those folders were verified byte-for-byte against the archive first. Consolidation verification: 471 RSpec examples and 119 Cucumber scenarios / 1,096 steps pass using the dedicated `tolchu_consolidation_test` database; merged Ruby line coverage is 99.41%. RuboCop, Brakeman, bundler-audit and importmap audit pass. Browser verification required the Chrome 158 storage-reset compatibility fix and a waiting wallet assertion during Turbo cached-page replacement. Logs are next to the archive. These are local results, not hosted CI or deployment evidence.

## Historical audit — 2026-11-28

Audit updated 2026-11-28. Tolchu remains a play-money prototype built with Rails, PostgreSQL and Hotwire. This document supersedes the earlier implementation-plan audit where their findings differ.

## Source, validation and deployment

- Upstream `main`: `5f2ff0e`. PRs [#74–79](https://github.com/YaroslavPetrashko/tolchu/pulls?q=is%3Apr+is%3Amerged) are merged; follow-up work needs new PRs, not updates to merged PR75/77.
- Current changes are local working-tree changes in `/home/shz/1study/tolchu`. The pre-existing untracked `IMPLEMENTATION_PLAN.md` and dirty fork checkout were preserved.
- GitHub currently has 48 open issues and no open PRs. Issue state does not reliably describe delivered behavior; reconcile acceptance criteria before closing anything.
- The latest [hosted CI run](https://github.com/YaroslavPetrashko/tolchu/actions/runs/45537155235) failed one of 350 RSpec examples because Studio omitted its halfway-freeze hint. The hint is restored locally. Local tests do not change that hosted result; validate the eventual published head.
- The latest GitHub deployment record is November 3, commit `34be1d7`. That record does not exclude a later manual Heroku release. Deployed-code parity remains unverified.
- GitHub access is `READ`; Heroku authentication reported an expired OAuth token. No issue changes, repository administration, publication or deployment was performed. Use the [release checklist](RELEASE_CHECKLIST.md) after restoring the necessary access.

## Issue reconciliation

| Issue | Current disposition |
|---|---|
| [#61](https://github.com/YaroslavPetrashko/tolchu/issues/61), device-clock countdown | Delivered upstream by PR77: server time, monotonic elapsed time, refresh recovery. Reconcile tests and close the stale issue. |
| [#33](https://github.com/YaroslavPetrashko/tolchu/issues/33), increase a stake | Existing `ChangeBet` already supports increases, decreases and outcome changes before lock. Its refund-and-replace ledger semantics differ from the issue's proposed delta-only service; reconcile acceptance rather than add a duplicate service. |
| [#13](https://github.com/YaroslavPetrashko/tolchu/issues/13), sealed settlement | Core behavior delivered upstream; local work bounds page-load settlement to 10, scopes single-card requests, and drains scheduled work in batches of 100 with observable failures. Verify the actual scheduler separately under #26; the issue's alternate schema is obsolete. |
| [#14](https://github.com/YaroslavPetrashko/tolchu/issues/14), creator earnings | Local implementation: lifetime and per-market creator rewards from the creator's ledger, excluding betting payouts/refunds/starting credits. |
| [#10](https://github.com/YaroslavPetrashko/tolchu/issues/10), [#11](https://github.com/YaroslavPetrashko/tolchu/issues/11), live pools/results | Local implementation: committed public invalidations over Cable; each viewer fetches their own card and wallet. Public events exclude private predictions, balances and sealed answers. Verify reconnection and production PostgreSQL delivery before closure. |
| [#31](https://github.com/YaroslavPetrashko/tolchu/issues/31), feed continuation | Local implementation: accessible Load more, signed cursors, SQL deduplication and 12-card pages. Recent results remain capped at 12. Lifecycle changes can move cards while browsing; reload for a fresh ordering. |
| [#55](https://github.com/YaroslavPetrashko/tolchu/issues/55), bet-change rate limit | Local implementation: shared per-user POST/PATCH bucket, with feedback on the affected card. |
| [#58](https://github.com/YaroslavPetrashko/tolchu/issues/58), CSP and clip URLs | URL portion implemented locally: parsed HTTPS or single-slash root-relative paths; malformed authorities, credentials, backslashes and HTTP rejected. CSP remains unimplemented; do not close the whole issue. |
| [#60](https://github.com/YaroslavPetrashko/tolchu/issues/60), tap-to-bet | Optional tap mode removed at user request; flick and existing keyboard controls retained. |
| [#28](https://github.com/YaroslavPetrashko/tolchu/issues/28), accessibility audit | Existing keyboard controls retained; a full manual accessibility/screen-reader audit remains outstanding. |
| [#26](https://github.com/YaroslavPetrashko/tolchu/issues/26), [#27](https://github.com/YaroslavPetrashko/tolchu/issues/27), scheduling/error tracking | Task batching and failure exit status are local fixes. Heroku schedule, job logs and any external error-tracking provider require owner verification; no Sentry integration was added. |
| [#4](https://github.com/YaroslavPetrashko/tolchu/issues/4), [#5](https://github.com/YaroslavPetrashko/tolchu/issues/5), [#6](https://github.com/YaroslavPetrashko/tolchu/issues/6), delivery controls | Review apps, protection/rulesets and CI-gated deployment need owner inspection. Existing contributor guidance is not evidence that those settings are enforced. |

Additional local fixes preserve invalid stake drafts, reject stale wallet responses, propagate fresh budgets through feed continuation, avoid duplicate clip cards, cache the payout denominator, and protect failed betting operations inside an outer transaction. Wallet and Studio histories now load bounded pages while lifetime totals remain aggregate queries.

The old SessionStrip outcome N+1 finding was disproved: the current partial does not read `bet.outcome`. No extra preload was added.

## Remaining product decisions

- [#12](https://github.com/YaroslavPetrashko/tolchu/issues/12)/[#29](https://github.com/YaroslavPetrashko/tolchu/issues/29): uploads and private preview/reveal media need a storage/processing/access design. Client-side freeze does not prevent downloading the original clip.
- [#22](https://github.com/YaroslavPetrashko/tolchu/issues/22)/[#54](https://github.com/YaroslavPetrashko/tolchu/issues/54)/[#57](https://github.com/YaroslavPetrashko/tolchu/issues/57)/[#62](https://github.com/YaroslavPetrashko/tolchu/issues/62): email delivery, verification/recovery and session/account lifecycle need a shared policy and provider setup. DNS screening does not establish inbox ownership.
- [#45–49](https://github.com/YaroslavPetrashko/tolchu/issues?q=is%3Aissue+is%3Aopen+AI): recover the missing `docs/ai-generated-bets.md` requirements before generation or experimentation. No AI integration, pilot data or experiment analysis was implemented.
- [#63](https://github.com/YaroslavPetrashko/tolchu/issues/63): decide the creator-insider/cancellation trust policy. Restricting media cannot remove the creator's knowledge of the answer.

Keep PostgreSQL and the existing service/Hotwire boundaries for the current release. Select additional backlog features explicitly after the reviewed candidate is validated and deployed.
