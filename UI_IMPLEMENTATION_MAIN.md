# Tolchu UI implementation plan

Status: implemented in the publication candidate, including the latest graphite-and-ice-aqua palette. Floating desktop navigation, an expandable mobile navigation handle, and an adjacent prediction panel on roomy desktop layouts. Existing Watch / Wallet / Studio destinations retained; a separate predictions page remains future product work. Current validation and known failures are recorded in the project status below.

Visual direction: graphite surfaces with ice-aqua accents, soft-white text, green wins and pink-red losses. No top bar or enclosing sidebar frame. Use floating groups, a desktop Tolchu wordmark with an aqua timer-ring “o,” account/balance near the bottom of desktop navigation, and a rounded mobile menu revealed by its aqua handle. One faint vertical line separates the desktop sidebar from the feed; its contents share a grid and horizontal insets. Faint internal lines separate prediction directions.

Player refinement: play/pause feedback fades after 1.2 seconds following a playback-state change, including when paused. Pointer hover and movement have no effect. Replay stays visible; keyboard focus retains its outline and accessible action label. Remove the freeze-point explanation overlay; retain freeze enforcement.

Desktop panel spacing: inset the question downward and prediction controls upward by a modest 12–28px, proportional to window height, while leaving video placement unchanged.

Directional pad refinement: retain the flickable stake circle and original outcome directions. Remove enclosing panels and outcome tiles, use a translucent circle and aqua aiming glow with other outcomes dimmed. The circle and timer ring follow a drag up to 28px and return on release/cancellation; closed states retain a muted center circle. Mark winning outcomes with an aqua check. Keep existing stake, keyboard, edit, retry, and settlement behavior.

Outcome grouping: use faint internal divider lines for two, three, or four directions, interrupted around the center circle. No outer frame, rounded tile outlines, or filled outcome cards. Keep aqua aiming feedback on the label.

Implemented: shared navigation shell and SVG helper, responsive feed composition, integrated playback/replay, independent sound, and removal of superseded dock behavior. Current and historical validation are separated in [project status](docs/PROJECT_STATUS.md); known registration/navigation test failures remain. No deployment success is claimed.

## Goals and scope

- Keep the video central. Reduce competing controls, opaque surfaces, redundant labels, and visual clutter.
- Design distinct mobile and desktop compositions. Responsive work must change layout and interaction placement, not just scale dimensions.
- Improve navigation, player icons, playback controls, and consistency across existing pages.
- Preserve the parts of the current responsive design that work. No wholesale visual rewrite or framework migration.
- Keep betting, wallet, settlement, permissions, and reveal rules unchanged unless separately requested.

## Confirmed direction

### Mobile

- Improve the bottom navigation/tab area with a coherent set of attractive icons.
- Pair navigation icons with short labels; make the current destination obvious. Avoid relying on unfamiliar icons alone.
- Keep navigation easy to discover and reach with a thumb. Respect bottom safe areas and give controls generous tap targets.
- Keep the clip as the main surface. Separate global navigation, prediction controls, and playback controls visually and spatially.
- Avoid a large menu covering the video for routine navigation. Reserve sheets for secondary choices and details.

### Desktop

- Give the toolbar a desktop-specific placement and composition instead of repeating the mobile toolbar below the video.
- Use the space beside the clip for navigation, question/context, and supporting information where useful.
- Preserve the useful current direction: central video with information around it rather than all over it.
- Make routine actions discoverable with mouse and keyboard; avoid requiring hover to discover the main navigation.
- Keep the same destinations and terminology as mobile, even when their presentation differs.


### Both layouts

- Make surrounding controls lighter and cleaner, using restrained translucent surfaces where appropriate.
- Use a consistent SVG icon family for navigation and playback: matching stroke weight, proportions, sizing, and active states. Replace emoji/text-glyph player icons.
- Use Instagram-like restraint for player controls: simple play/pause and speaker icons, quiet backgrounds, minimal permanent chrome. No exact reference image has been supplied; this is a general direction.
- Integrate replay into the playback interaction. Remove the separate always-visible reset/replay button.
- Apply shared components and visual rules across Feed, clip detail, Wallet, Studio, creation, authentication, and help pages.
- Clean up superseded markup, styles, and controller behavior as each replacement lands. Avoid stacking new overrides over obsolete implementations.

## Responsive composition

The original header and dock proposals have been superseded by the floating navigation below.

### Mobile

```text
Video, question, minimal playback controls
Prediction controls or prediction result
Citron bottom handle expands to icon-and-label navigation, balance and Account
```

- Question: readable, compact, with subtle contrast protection when it overlays the clip.
- Creator and pool summary: secondary information, placed near the question or in expandable details.
- Keep the prediction area visually distinct from the global tab bar. Their controls must not overlap.
- Keep the lower navigation stable between pages; reserve content space so it never covers forms, results, or errors.

### Desktop

```text
Floating navigation | Video | Question/context above prediction panel
Wordmark above navigation; balance and Account below
```

- Move global navigation into a persistent left rail/sidebar rather than a dock underneath the video.
- Explore placing the prediction panel beside the clip, with the question and creator context in adjacent space. Do not force four columns into narrow desktop windows.
- Use a simpler two-column composition at intermediate widths. Choose layout transitions by available width and height; verify the existing 900px breakpoint rather than assuming it is sufficient.
- Keep playback controls associated with the video. Global navigation and financial summaries belong in the surrounding shell.
- Desktop scrolling moves only the videos and their playback controls. Keep the active question, creator/pool metadata, and prediction panel anchored; fade them between clips. Disable fades for reduced motion. Hide session net when its net result is zero while retaining prediction markers.
- Preserve a useful video size in short windows; allow supporting panels to scroll rather than compressing everything into the viewport.

## Visual treatment

- Reuse existing palette variables, typography, and state colors. Define shared spacing, control size, surface, border, and focus treatments using existing tokens where possible.
- Spend visual emphasis on the question, chosen outcome, main action, and result. Keep creator metadata and pool statistics quieter.
- Translucency is for navigation/player chrome where it helps the video remain visible. Forms, important amounts, error messages, and outcome text still need stable contrast.
- Use a restrained tint and optional blur; provide an opaque fallback. Verify bright, dark, and busy video frames.
- Avoid excessive blur, ambient effects, shadows, or simultaneous animations competing with the clip. Respect reduced-motion preferences.
- Every icon action needs an accessible name, visible focus, clear pressed/selected states where relevant, and a usable touch target. Desktop tooltips supplement labels rather than replacing accessible names.

## Playback behavior

- Playing: tap/click the dedicated video interaction surface to pause. Play/pause feedback is brief, including while paused, and independent of pointer hover/movement.
- Paused: the same interaction resumes playback.
- Ended: the same playback affordance becomes replay and starts the clip from the beginning. No separate permanent reset button.
- Frozen before the reveal: show the replay icon without an explanation overlay. Replaying the setup must enforce the freeze again.
- Keep sound as a small independent speaker control with clear muted/unmuted states.
- Keep keyboard equivalents and explicit accessible controls. Clicking question links, sound, navigation, or prediction controls must not also toggle playback.
- Preserve offscreen pausing. Distinguish a deliberate user pause from automatic pausing so observation/scroll events do not unexpectedly resume playback.
- Review playback behavior through live card replacement, settlement/reveal, Turbo restoration, autoplay rejection, loading failures, and orientation changes.

## Shared components and cleanup

- Shared app shell: consistent destinations, balance/account entry points, active states, page gutters, and mobile/desktop navigation variants.
- Shared icon rendering: reusable SVGs; no new icon dependency required by this plan.
- Shared player controls: identical visual language and behavior in the feed and clip detail.
- Shared controls and states: buttons, fields, errors, empty states, status labels, and financial formatting across Wallet and Studio.
- Reuse meaningful ERB partials and Stimulus behavior. Different compositions do not require duplicated betting or playback logic.
- Preserve stable market/wallet/session IDs, Stimulus contracts, Turbo replacement boundaries, draft recovery, retry controls, and wallet revision ordering.
- Remove superseded components only after their callers and both responsive layouts have migrated. Preserve unrelated work already in the checkout.

Relevant implementation areas:

- `app/views/layouts/application.html.erb`, `_account_sheet.html.erb`, `_wallet_balance.html.erb`.
- `app/views/markets/_desktop_chrome.html.erb`, `_market.html.erb`, `_bet_pad.html.erb`, `_bet_form.html.erb`, `_pad_sections.html.erb`, `_session_strip.html.erb`.
- `app/assets/stylesheets/application.css`, `desktop.css`, `navigation.css`, `player.css`, `feed_pagination.css`.
- `app/javascript/controllers/clip_controller.js`, `mobile_menu_controller.js`, `sheet_controller.js`; related live-update/countdown/bet controllers when integration requires it.
- Existing Wallet, Studio, auth, and help views for adoption of shared components.

## Implementation choices and remaining product work

- Desktop: visible left rail; question/context and prediction pad beside the video.
- Mobile: the aqua handle reveals Watch / Wallet / Studio for signed-in viewers, or Watch / How it works / Sign in for guests, with balance and Account in the expanded navigation.
- Playback: one video interaction handles pause/resume and replays ended clips or frozen setups; freeze enforcement remains active. Sound stays independent.
- Icons: shared inline SVG helper with matching strokes. Navigation and player surfaces use restrained translucency with opaque fallbacks.

Possible navigation direction for discussion: Watch / My predictions / Studio, with Wallet behind the balance and a small Account menu. A dedicated predictions page or feed filters would be additional product work, not an implied part of icon replacement.

## Implementation sequence

1. Finalize the open layout decisions with mobile and desktop wireframes.
2. Define shared icon, surface, control, and navigation treatments; review against the video-first brief.
3. Implement the app shell and responsive navigation; migrate existing pages.
4. Update player controls and playback behavior; verify freeze/reveal handling.
5. Refine information placement and prediction-panel presentation across sizes.
6. Remove replaced styles/components and update relevant docs/changelog for shipped behavior.
7. Complete responsive, accessibility, and interaction verification.

## Acceptance and verification

- Mobile and desktop have intentionally different compositions with consistent destinations and behavior.
- Main navigation is visible/discoverable; icon labels and selected states are understandable without instruction.
- Video controls use consistent SVGs; replay is integrated, with no separate persistent reset button.
- Text stays legible over representative video frames. Translucency never obscures important controls or amounts.
- No overlap among navigation, prediction controls, browser safe areas, keyboard, or error/retry messages.
- Check phone, tablet/intermediate width, desktop, short windows, landscape, and both sides of affected breakpoints. Include long questions/outcomes, long usernames, and zoom.
- Check signed-out, signed-in, and creator views; open, editable prediction, closed, settled win/loss, refunded, and cancelled states.
- Check keyboard navigation/focus, touch actions, sound, pause/resume/replay, scrolling, cached navigation, and live updates while interacting.
- Use the normal local app workflow and isolated browser checks; inspect screenshots. Add focused regressions to existing Cucumber/Capybara/Selenium coverage, including desktop coverage, where behavior changes warrant them.
- Before database-backed tests, verify a disposable test connection. Run relevant existing suites; document actual checks and unresolved gaps. Planning alone does not require application tests.
