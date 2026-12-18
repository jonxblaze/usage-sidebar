# Changelog

All notable changes to **Usage Sidebar** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

---

## [1.2.17] - 2026-12-17

### Fixed
- **Hover popovers**: track pointer hover with an AppKit `NSTrackingArea` (`.activeAlways`) in `PanelHover.swift` instead of SwiftUI's `.onHover`, which stopped firing on the non-activating panel while another app was active.

---

## [1.2.16] - 2026-12-10

### Fixed
- Grok Build usage shows again when Grok is signed in through Cursor. The sidebar falls back to `grok usage --json`.
- Antigravity usage shows again with newer Antigravity builds. The sidebar falls back to `agy usage --json`.


---

## [1.2.15] - 2026-12-10

### Added
- **Codex**: shows the ChatGPT sign-in's reported session and weekly quota windows, including reset times. Existing provider lists gain Codex once when there is room.

---

## [1.2.14] - 2026-11-09

### Fixed
- **Usage sheet**: opens while another app is active. The old SwiftUI popover was often dropped, and the badge stayed marked open until the pointer left and came back.
- **Usage sheet height**: follows the rows. A long provider scrolls. The sheet stops at the visible screen minus 64 points instead of clipping.

### Changed
- **Dock**: light falls from the top, the same way the app icon is lit. Ring tracks stay visible at low usage. The percent under a ring is full white. The pin and gear sit apart from the gauges.

---

## [1.2.13] - 2026-11-09

### Changed
- Make the usage sheet reliable and record the design system.


---

## [1.2.12] - 2026-11-01

### Changed
- **Grok ring**: the inner ring and caption now show Grok Build usage. The outer ring stays on weekly credits.

---

## [1.2.11] - 2026-11-01

### Added
- **Weekly ring**: each badge with a weekly limit now has an outer ring for weekly usage, on the same green-to-red scale as the popover bars. The inner ring is session usage. Copilot, custom providers and Grok on a monthly period have no outer ring.

### Changed
- **Antigravity ring**: the inner ring and caption now follow the plan's session limit, and weekly moves to the outer ring. One exhausted model still cannot drive either ring.
- **Grok ring**: weekly credits move to the outer ring. Grok has no session limit, so the inner ring is empty and the caption still shows the weekly value.

---

## [1.2.10] - 2026-10-31

- New app icon: a usage ring on an obsidian tile, using the same green-to-red scale as the popover bars.

---

## [1.2.9] - 2026-10-31

### Changed
- Version bump


---

## [1.2.8] - 2026-10-31

### Changed
- **Auto-detected providers**: built-ins now stay hidden until a saved sign-in is found, and appear by themselves within about a minute of signing in. An expired sign-in keeps its badge and hint. Manage Providers marks hidden ones "Not signed in", and removed providers stay removed.
- **Sidebar edge**: the right border is gone, so the sidebar and its collapsed tab appear to come out of the side of the screen. Both now share one shape and one fill color. The pin and settings buttons are stacked, so they no longer crowd the edge.

---

## [1.2.7] - 2026-10-31

### Fixed
- **Claude ring after a reset**: usage of 2% or less no longer shows as 100%. The app treated those low values as fractions, so 2% became 200%. Anthropic always reports 0 to 100.

---

## [1.2.6] - 2026-10-31

### Changed
- **Popover usage bars**: each bar now shows the full scale, blending from green through yellow and orange to red. The used part is bright and the rest is dimmed, so red is only reached at 100%.

---

## [1.2.5] - 2026-10-31

### Fixed
- **Copilot on free plans**: the ring no longer shows 100%. Free accounts have no Premium allowance, and GitHub reports that as 0% remaining. The Premium row is now hidden when the allowance is 0, the ring follows Chat or Completions, whichever is higher, and the popover says "Free plan". Paid plans still follow Premium.

---

## [1.2.4] - 2026-10-31

### Fixed
- **Antigravity ring**: now follows the plan's weekly limit. It was showing the highest bucket, so one exhausted model (Gemini 4 Argon) drove the ring to 100% while weekly use was 25%. The model's limit stays in the popover, now labeled with its name.

---

## [1.2.3] - 2026-10-31

### Added
- **Manage Providers**: a new window, opened from Settings, adds and removes providers. The sidebar now shows a saved list instead of a fixed set. Claude, Grok Build, Antigravity and Copilot are built-ins you can remove and add back.
- **Custom providers**: add any service with an HTTPS JSON usage URL, an API key, and a path to its percent-used field. A Test button shows the real reply. Keys live in the Keychain.

---

## [1.2.2] - 2026-10-31

### Added
- **Hover usage card**: hovering an agent now opens its usage popover, and it closes when the mouse leaves. A click still keeps it open. Replaces the name tooltip, since the popover shows the name.

---

## [1.2.1] - 2026-10-23

### Fixed
- **Claude Code quota**: live OAuth now lives in Keychain (`Claude Code-credentials`). The sidebar was preferring a stale `~/.claude/.credentials.json` (often weeks old), getting HTTP 401, and showing **—**. It now prefers the unexpired Keychain token and skips 401/403 sources instead of giving up on the first one.
- **Missing-auth backoff**: a 401 no longer ramps the poll interval to 5 minutes, so a Grok/Claude token refresh is picked up on the next 60s cycle.
- **Keychain password loop**: the 60s poll was calling `SecItemCopyMatching` on items (`gemini`, `Claude Code-credentials`) whose partition list trusts `/usr/bin/security`, not this app. The "silent" flag was the literal string `"fail"` instead of `kSecUseAuthenticationUISkip`, and that skip flag still does not suppress the login-password sheet. Reads now go through `security find-generic-password -w` (returns in ~20ms, no sheet). If that call blocks, it is killed once and not retried.
- **Grok Build mark**: replaced the simplified Lobe 24×24 ring path with the official filled glyph from `grok.com/images/favicon.svg`.
- **Grok quota**: ring now follows Grok `/usage` (`creditUsagePercent`, unified weekly SuperGrok credits). The Grok Build / Chat / Tasks product split is in the popover — those slices do not sum to, and are not, the `/usage` number.

---

## [1.2.0] - 2026-09-01

### Added
- **Hover Slide-In & Focusout Slide-Out**:
  - Hovering over the collapsed edge tab automatically slides the full quota dock into view with a smooth spring animation.
  - Moving the cursor out of the sidebar area starts a 350ms debounced grace period and automatically stows the dock back into the edge tab.
  - Active popover protection: auto-collapse is suspended while reading detailed breakdowns in a provider popover or adjusting settings.
- **Pin / Always-Open Dock Mode**:
  - Added a dedicated Pin toggle button (`pin` / `pin.fill`) next to the settings gear at the bottom of the sidebar.
  - Added an "Auto-Hide Sidebar" toggle in the Settings popover. When pinned (`autoHide = false`), the dock remains expanded continuously. Setting is persisted in `UserDefaults`.
- **Application Icon & Asset Bundle**:
  - Added official brand application icon featuring vibrant stylized telemetry artwork.
  - Packaged multi-resolution `AppIcon.icns` (16×16 to 1024×1024@2x) and registered `CFBundleIconFile` in `Info.plist`.

### Changed
- **Persistent Non-Interactive Authentication**:
  - Completely eliminated modal macOS Keychain password prompts on app launch and polling loops.
  - Prioritized direct filesystem reads for existing local session/OAuth tokens (`~/.claude/.credentials.json`, `~/.gemini/antigravity-cli/oauth_creds.json`, `~/.config/gh/hosts.yml`, `~/.grok/auth.json`) before querying Keychain.
  - Configured `SecItemCopyMatching` with `LAContext.interactionNotAllowed = true` to guarantee silent, non-intrusive credential resolution.
- **Refined Dock Geometry & Brand Logos**:
  - Cleaned up right-edge dock pill curvature (18pt outer display corner radius, flat 0pt bezel anchor) with no edge artifacts.
  - Re-anchored and centered all 4 vector brand marks within their 38×38pt widget tiles.

---

## [1.1.0] - 2026-08-31

### Added
- **Official Brand Vector Logos**:
  - Anthropic Claude official 12-arm sunburst / asterisk logo (`ClaudeOfficialMark`).
  - xAI Grok / Grok Build official dynamic sliced ring logo with flared blade wing (`GrokOfficialMark`).
  - GitHub Copilot official GitHub Primer Octicons astronaut robot head with visor & eye cutouts (`CopilotOfficialMark`).
  - Google Antigravity multi-faceted crystal snowflake starburst mark (`AntigravityCrystalMark`).
- **Pure Swift SVG Path Engine**:
  - Zero-dependency vector parser and rendering engine (`SVGPathEngine`, `SVGPathShape`) supporting full SVG path commands (`M`, `L`, `H`, `V`, `C`, `S`, `Q`, `A`, `Z`) with aspect-ratio-preserving bounds scaling.
- **Organic Right-Edge Scoop Geometry**:
  - Custom `EdgeScoopShape` featuring continuous concave Bézier fillets tangent to the screen edge.
  - Collapsed tab scoop `CollapsedScoopShape` with smooth spring-animated expand/collapse transitions.
- **Collapsible Sidebar State**:
  - Collapse handle and compact tab to tuck the sidebar against the edge of the display with one click.
- **Dedicated Settings Popover**:
  - Bottom gear icon button opening a sleek settings popover with "Start at Login" toggle and "Quit Usage Sidebar" action.
- **Secure Local TLS & Robust Subprocess I/O**:
  - Added `LocalTrustDelegate` scoped strictly to `127.0.0.1` / `localhost` for secure communication with local IDE language servers.
  - Asynchronous background stream reading in `ProcessRun.capture` using `DispatchGroup` to prevent pipe deadlocks when scanning large process tables.

### Changed
- **Vertical Badge Widget Design**:
  - Redesigned from horizontal rows to compact vertical columns: 38×38pt circular badge with vibrant ring progress track on top, and centered monospaced percentage typography directly below.
- **Obsidian Dark Color Palette**:
  - Background updated to deep obsidian dark (`#0D0D0D`) with subtle white border highlights (`Color.white.opacity(0.08)`).
  - High-vibrancy brand accent colors for Claude (`#FA5A2A`), Grok Build (`#10B981`), Antigravity (`#D5F01F`), and GitHub Copilot (`#3B82F6`).
- **Window Positioning & Multi-Screen Support**:
  - Window positioning automatically recalculates on screen layout changes (`didChangeScreenParametersNotification` and `didChangeScreenNotification`).

### Fixed
- Fixed Antigravity quota retrieval failing when querying local language server instances over HTTPS.
- Fixed potential stdout buffer freeze when parsing system credentials via subprocess CLI commands.

---

## [1.0.0] - 2026-08-31

### Added
- Initial release of **Usage Sidebar** for macOS (14.0+).
- Unobtrusive floating `LSUIElement` utility pinned to the right edge of the screen.
- Real-time quota tracking for 4 AI developer tools:
  - **Anthropic Claude Code**: 5-hour session and weekly all-models utilization via OAuth API.
  - **xAI Grok Build**: Weekly credit usage and current billing period tracking via CLI proxy API.
  - **Google Antigravity**: Scarcest model quota and weekly quota tracking via Google Cloud APIs and local language server fallback.
  - **GitHub Copilot**: Premium interactions, chat quotas, and quota reset date tracking via internal Copilot APIs.
- Automatic credential discovery from macOS Keychain (`Claude Code-credentials`, `gh:github.com`, `gemini/antigravity`) and local file stores (`~/.claude/.credentials.json`, `~/.grok/auth.json`, `~/.config/gh/hosts.yml`).
- Independent ~60s polling loops with HTTP 429 exponential backoff per provider.
- Flyout popovers with reset timestamps, progress bars, and quota breakdowns.
- Native login item registration via `SMAppService.mainApp`.
