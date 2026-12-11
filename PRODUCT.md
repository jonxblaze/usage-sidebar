# Product

<!-- impeccable:product-schema 1 -->

## Platform

macos

## Users

Developers who use more than one of Claude Code, Codex, Grok Build, Google Antigravity, and GitHub Copilot. They are mid-session and need remaining quota in peripheral vision so they can switch tools before a limit hits.

The author uses it too. Other people installing it, and trusting what they see without the author in the room, is part of the product. There is no separate buyer, admin, or team role.

## Product Purpose

Usage Sidebar is an always-on-top macOS accessory that shows live quota and credit usage for the AI coding tools a person is already signed into.

It exists so a multi-tool developer can trust a glance instead of opening each CLI. Success is someone other than the author installing it, seeing only the tools they are signed into, and believing the number because it came from that tool.

## Positioning

It reads credentials those tools already stored on this Mac and queries the same usage endpoints those tools use. Unknown or expired credentials show an em dash. SwiftUI previews are labeled Sample.

A menu-bar app that asked for its own login, estimated usage, or refreshed Claude Code's OAuth token would be a different product. It could not make this claim.

## Operating Context

- macOS 14 or later, Apple Silicon or Intel. The app is an `LSUIElement` accessory: no Dock icon, above other windows, anchored to the right edge of the active display. Display changes re-anchor it.
- While coding, the person hovers a badge for the quota breakdown and reset time, or clicks the badge to keep that popover open. The sidebar collapses to a slim edge tab. Hovering the tab opens it; leaving it stows it. A pin keeps it open.
- Settings cover launch at login, auto-hide, quit, and Manage Providers.
- Each signed-in provider polls on its own, about every 60 seconds. HTTP 429 waits for `Retry-After`. That cadence is current behavior.
- Build and run from source: `bash scripts/build-app.sh`, then `open dist/UsageSidebar.app`. Tests: `bash scripts/test.sh`.

## Capabilities and Constraints

- Built-in providers are Claude Code, Codex, Grok Build, Google Antigravity, and GitHub Copilot. A provider stays hidden until a saved sign-in exists, then appears on its own. An expired sign-in keeps its badge. Removed providers stay removed.
- Custom providers are allowed, up to 10 providers in all. A custom provider is an HTTPS URL that returns usage as JSON, an API key, and the path to a 0–100 percent field. The key is stored in the macOS Keychain and sent as a Bearer token to that URL only. Redirects are not followed.
- Claude Code's OAuth token is read and never refreshed. Refreshing it would rotate Claude Code's active session.
- Credentials and secrets are never printed and never sent to a third party. The app is ad-hoc signed, so another program running as the same user could read keys the sidebar stored. That is the same exposure as the credential files it already reads. Do not describe the protection as stronger than that.
- Unofficial. Not affiliated with Anthropic, OpenAI, xAI, Google, or GitHub. MIT license. Not an App Store app.
- The public source repo is the confirmed distribution. A packaged download, a website, and pricing were not decided. Do not invent them.
- No product-specific accessibility standard was set.
- The implementation is Swift and SwiftUI, compiled with `swiftc`. Minimum system version is macOS 14.

## Brand Commitments

- The name is Usage Sidebar. The bundle id is `com.jonb.UsageSidebar`.
- Public copy is plain and specific. It states a limit instead of softening it. The README's "Unofficial Utility" framing is binding.
- Each built-in badge is identified by that provider's own mark. Those marks belong to their vendors. They identify the tool. They are not a license to extend that vendor's brand.

## Evidence on Hand

- Public source: https://github.com/jonxblaze/usage-sidebar (no GitHub releases as of 2026-11-09).
- `README.md` and `CHANGELOG.md`. Shipped version at init: 1.2.12.
- Screenshots: `docs/screenshots/usage-claude.png`, `usage-grok.png`, `usage-antigravity.png`, `usage-copilot.png`, `usage-codex.png`.
- App icon drawn by `scripts/make-icon.swift`.
- No testimonials, user counts, press, pricing, or vendor endorsement exist. Future work must not fabricate them.

## Product Principles

1. A number is live, or it is an em dash. A preview says Sample. Never invent usage.
2. Use the sign-in the developer already has. Do not add an account, and do not refresh Claude Code's OAuth.
3. Secrets stay on this Mac. A custom key goes only to that provider's URL.
4. Someone who did not write the app must be able to install it and trust the screen. Empty states and settings have to stand alone.
5. Stay an unofficial right-edge accessory. No Dock icon, no vendor affiliation, no App Store.
