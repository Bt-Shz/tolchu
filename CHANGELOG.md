# Changelog

## Unreleased

- Preview a graphite-and-ice-aqua theme with cool dark surfaces, aqua brand accents, soft-white text and green/red results across the app, browser chrome, favicon and standalone error pages.
- Keep mobile navigation open when Escape dismisses Account, restoring focus to Account before a second Escape closes navigation.
- Upgrade websocket-driver and its required extensions dependency to address GHSA-pf93-24xc-xgxc.
- Separate the desktop sidebar with one faint vertical line; align its wordmark, navigation and account groups in a shared grid, with scrolling available in short windows.
- Make +/− change the displayed stake immediately on new and edited predictions, while retaining the selected direction for holding the circle.
- Replace outlined prediction tiles with faint internal divider lines that leave a clear gap around the draggable circle.
- Use shared charcoal-and-mint color tokens for pending timers, winning results, session indicators, particles and player controls, with coral for losses and errors; match the favicon and standalone error pages to the theme.
- Hide the session total whenever its net result is zero, including sessions with only pending or refunded predictions, while retaining their bet markers.
- Keep the stake unchanged when a directional circle drag returns to the center instead of treating its release as a tap.
- Use the mint accent for pending session markers and their popup status labels.
- Restore the center circle on closed prediction pads and let the live stake circle and timer ring follow a directional drag.
- Restore a mint mobile menu handle that expands into navigation near the bottom edge, with smooth spring motion and staggered icons; scrolling or tapping outside returns to the handle, with reduced-motion support and the desktop rail preserved.
- Expand native desktop feed scrolling to the surrounding margins, question and prediction panels, preserving wheel and trackpad gestures without forwarding scroll events.
- Bring desktop question and prediction panels slightly inward from the video's top and bottom edges.
- Make play/pause feedback transient in both states and independent of pointer hover or movement.
- Match desktop balance and Account controls to the sidebar navigation's icon sizing, alignment, typography and hover surfaces.
- Remove the freeze-point text overlay while retaining accessible replay controls and reveal enforcement.
- Remove the top bar and sidebar borders in favor of floating navigation and account controls; restore the Tolchu timer-ring wordmark in mint green.
- Keep desktop questions and prediction controls anchored with fades between scrolling videos, and hide empty-session net results.
- Share SVG player controls, integrate replay, and arrange desktop predictions beside the video.
- Match the existing desktop wordmark's timer ring to the mint brand accent, preserving its artwork and lettering.
- Add a subtle desktop ambient backdrop from the visible clip, with low-resolution frame sampling, restrained color and reduced-motion support.
- Apply an Instagram-inspired cool charcoal theme with mint action accents across the feed, betting controls, account pages and browser chrome, independent of system appearance.
- Clear browser-test storage using the test server origin for compatibility with Chrome 158.
- Prevent creators from resolving a sealed market with a different answer, and explain automatic settlement in Studio.
- Keep prediction stakes within available credits, reuse the original stake when editing, and recover from invalid input or lost connections without reloading the feed.
- Align countdowns with server time, retry failed card refreshes, and update wallet balances in place when predictions settle.
- Reject duplicate clip URLs across creators, including simultaneous publishing requests, while preserving existing markets and bets.

- Restore the Studio explanation that a zero freeze point stops a clip halfway through.
- Keep menu and Wallet page balances and stake limits on a coherent wallet revision, ignoring delayed replies and reconciling cached pages.
- Preserve invalid stake drafts through depleted balances, refills and controller reconnects without silently changing the intended bet.
- Show each exact clip URL once and add bounded feed continuation with recoverable signed links and fresh wallet budgets.
- Bound page-triggered sealed settlement and limit individual clip refreshes and Studio requests to their relevant markets.
- Process scheduled settlement in batches, continue healthy markets after failures, and exit unsuccessfully with failed market IDs.
- Avoid repeated wager scans when calculating winning payouts while preserving integer settlement amounts.
- Roll back failed bet placement and changes independently when called inside another transaction.
- Share the prediction rate limit across placements and changes, with visible per-card error feedback.
- Return HTML prediction feedback to the relevant clip, including clips reached through continuation or deduplication.
- Show the final prediction result when settlement or cancellation races with a successful bet response.
- Require supported HTTPS or root-relative clip URLs when publishing and reject malformed browser authorities.
- Show ledger-backed lifetime and per-market creator earnings in Studio.
- Page wallet and Studio histories while keeping lifetime totals and creator isolation intact.
- Refresh open viewers after committed public pool and lifecycle changes without broadcasting personal picks, wallet data or sealed answers.
- Correct setup, test and release guidance, including non-destructive migrations, browser prerequisites and request-triggered settlement timing.
