# Project status

## Publication candidate — 2026-11-30

The publication candidate preserves upstream `1b5ca2c`, including merged PRs [#81](https://github.com/YaroslavPetrashko/tolchu/pull/81), [#82](https://github.com/YaroslavPetrashko/tolchu/pull/82), [#83](https://github.com/YaroslavPetrashko/tolchu/pull/83) and [#84](https://github.com/YaroslavPetrashko/tolchu/pull/84). The websocket dependency security update is proposed separately in upstream [#85](https://github.com/YaroslavPetrashko/tolchu/pull/85). All local app/UI source is published in the following draft stack on the contributor fork, where dependent base branches can be pushed:

| Review order | Scope | Focused local validation |
|---|---|---|
| [1](https://github.com/Bt-Shz/tolchu/pull/1) | Bounded settlement and scheduled sweep | 44 RSpec examples passed |
| [2](https://github.com/Bt-Shz/tolchu/pull/2) | Wallet snapshots and draft recovery | 22 RSpec examples; 43 Cucumber scenarios passed |
| [3](https://github.com/Bt-Shz/tolchu/pull/3) | Clip validation/identity and feed continuation | 151 RSpec examples; 22 Cucumber scenarios passed |
| [4](https://github.com/Bt-Shz/tolchu/pull/4) | Bounded histories and creator earnings | 37 RSpec examples; 11 Cucumber scenarios passed |
| [5](https://github.com/Bt-Shz/tolchu/pull/5) | Live invalidations and mutation safeguards | 58 RSpec examples; 6 live Cucumber scenarios passed |
| [6](https://github.com/Bt-Shz/tolchu/pull/6) | Responsive navigation, player, directional pads and graphite/aqua theme | Final palette: 31 Chromium scenarios passed |

Each PR targets its prerequisite branch and records its own checks and limits. The final documentation PR follows the UI branch. No PRs were merged or deployed during publication.

The full UI integration run before the final palette-only refresh had 481 RSpec examples with one stale registration expectation failing, and 167 Cucumber scenarios with nine navigation-helper failures (158 passed). The registration assertion expects the intentionally hidden zero-net label; browser helpers access collapsed navigation or ambiguously match links. Their cleanup was deferred. Final-palette navigation/player/directional-pad checks passed all 31 scenarios. Screenshots were inspected at phone, tablet, desktop, short-window and 899/900px breakpoint sizes. RuboCop passed 151 files; merged line coverage was 99.41% with the 90% gate passing. These measurements do not make the full test suite green.

Early stack CI inherits the old Studio halfway-hint failure, which is restored by PR3. PR3 and PR4 hosted checks passed at publication. PR5 adds the existing countdown test-isolation hook so public invalidations do not contaminate retry-count scenarios. Read current hosted results on each PR; local checks and historical counts do not establish deployment success.

Deployment parity, current repository settings and production operational checks remain unverified. Follow the [release checklist](RELEASE_CHECKLIST.md) for the final reviewed commit.

## Historical local verification — 2026-11-29

The upstream-sync tree based on `4f735e3` (PR80) was reported to pass local `bin/ci`: 475 RSpec examples, 129 Cucumber scenarios / 1,167 steps, 99.88% measured Ruby line coverage and 95.61% branch coverage, plus RuboCop and security audits. Desktop/phone screenshots were reviewed at that time. These results have not been rerun for the current candidate.

An earlier consolidation tree was reported to pass 471 RSpec examples and 119 Cucumber scenarios / 1,096 steps with 99.41% Ruby line coverage and passing lint/security checks. Browser verification required the Chrome 158 storage-reset compatibility fix and a waiting wallet assertion during Turbo cached-page replacement. These are historical local results, not hosted CI or deployment evidence.

## Historical audit — 2026-11-28

Audit updated 2026-11-28. Tolchu remains a play-money prototype built with Rails, PostgreSQL and Hotwire. This document supersedes the earlier implementation-plan audit where their findings differ.

### Source, validation and deployment at the historical audit

- Upstream `main` was `5f2ff0e`; PRs #74–79 were merged. Later upstream changes are recorded above.
- The [hosted CI run inspected then](https://github.com/YaroslavPetrashko/tolchu/actions/runs/45537155235) failed one of 350 RSpec examples because Studio omitted its halfway-freeze hint. This is not a statement about the latest hosted run.
- The deployment record inspected then was November 3, commit `34be1d7`. It did not establish deployed-code parity or exclude a later manual Heroku release.
- GitHub access was read-only and Heroku authentication reported an expired token during that audit. Recheck access for each intended operation; these historical observations do not describe current permissions.

## Candidate issue reconciliation

The table describes implementation scope, not freshly verified GitHub issue state. Feature source is published in the linked draft stack; upstream merge, complete release validation and operational verification remain separate work.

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

## Remaining product decisions

- [#12](https://github.com/YaroslavPetrashko/tolchu/issues/12)/[#29](https://github.com/YaroslavPetrashko/tolchu/issues/29): uploads and private preview/reveal media need a storage/processing/access design. Client-side freeze does not prevent downloading the original clip.
- [#22](https://github.com/YaroslavPetrashko/tolchu/issues/22)/[#54](https://github.com/YaroslavPetrashko/tolchu/issues/54)/[#57](https://github.com/YaroslavPetrashko/tolchu/issues/57)/[#62](https://github.com/YaroslavPetrashko/tolchu/issues/62): email delivery, verification/recovery and session/account lifecycle need a shared policy and provider setup. DNS screening does not establish inbox ownership.
- [#45–49](https://github.com/YaroslavPetrashko/tolchu/issues?q=is%3Aissue+is%3Aopen+AI): recover the missing `docs/ai-generated-bets.md` requirements before generation or experimentation. No AI integration, pilot data or experiment analysis was implemented.
- [#63](https://github.com/YaroslavPetrashko/tolchu/issues/63): decide the creator-insider/cancellation trust policy. Restricting media cannot remove the creator's knowledge of the answer.

Keep PostgreSQL and the existing service/Hotwire boundaries for the current release. Select additional backlog features explicitly after the reviewed candidate is validated and deployed.
