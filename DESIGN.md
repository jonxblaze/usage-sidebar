---
name: Usage Sidebar
description: A right-edge gauge for live quota. The dock is obsidian; the reading sits on a soft lifted sheet.
colors:
  obsidian: "#0F0F12"
  plate: "#1F1F1F"
  plate-hover: "#2E2E2E"
  ink: "#FFFFFF"
  claude: "#FA6129"
  grok: "#21E08A"
  antigravity: "#D6F01F"
  copilot: "#409EFF"
  gauge-green: "#33F273"
  gauge-yellow: "#FFE626"
  gauge-orange: "#FF941A"
  gauge-red: "#FF4038"
  unlimited: "#4DD173"
  custom-orange: "#FA8C29"
  custom-yellow: "#F2CC33"
  custom-purple: "#A873FA"
  custom-pink: "#F561A8"
typography:
  headline:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "15px"
    fontWeight: 600
  title:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "13px"
    fontWeight: 500
  body:
    fontFamily: "-apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "12px"
    fontWeight: 400
  label:
    fontFamily: "ui-rounded, -apple-system, sans-serif"
    fontSize: "11.5px"
    fontWeight: 700
rounded:
  scoop: "18px"
  tab: "10px"
spacing:
  caption: "3px"
  toolbar: "6px"
  rings: "11px"
  section: "14px"
  inset: "16px"
components:
  badge:
    backgroundColor: "{colors.plate}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    width: "38px"
    height: "38px"
  tool-button:
    backgroundColor: "{colors.plate}"
    textColor: "rgba(255, 255, 255, 0.65)"
    width: "22px"
    height: "22px"
  tool-button-hover:
    backgroundColor: "{colors.plate-hover}"
    textColor: "rgba(255, 255, 255, 0.95)"
    width: "22px"
    height: "22px"
  tool-button-pinned:
    backgroundColor: "{colors.plate-hover}"
    textColor: "{colors.copilot}"
    width: "22px"
    height: "22px"
  dock:
    backgroundColor: "{colors.obsidian}"
    rounded: "{rounded.scoop}"
    padding: "14px 6px 12px 7px"
    width: "52px"
  popover:
    textColor: "{colors.ink}"
    typography: "{typography.headline}"
    padding: "{spacing.inset}"
    width: "290px"
---

# Design System: Usage Sidebar

## Overview

**Creative North Star: "The Edge Gauge"**

Usage Sidebar rests on the right edge of the display the way a meter rests in the bezel of a screen. The dock is a dark, quiet instrument. The reading happens beside it, on a soft sheet of macOS material that lifts off the gauge and lets the desktop show through.

The dock stays dense and narrow. One circle per tool, a number under it, then a small pair of controls. Nothing in that strip competes with the rings. The popover is the ambient half: a little more air, a translucent ground, and the full scale of each limit drawn as one bar that warms from green to red. Warmth belongs to the reading. The dock stays obsidian.

**Key Characteristics:**

- A scoop, open on the right and rounded only on the left
- Session ring in the tool's own color, weekly ring in gauge heat
- A rounded, monospaced readout under every ring
- A flat dock, and one system lift for anything that leaves it
- Settings and provider management stay ordinary macOS controls

## Colors

Obsidian carries the dock. Gauge heat is the only color the product owns, and it is a reading. Provider hues identify a tool. They are not a theme.

### Neutral

- **Obsidian** (`{colors.obsidian}`): the dock and the collapsed tab, at 96% opacity. The README's rounded label for the same sRGB triple (`0.06, 0.06, 0.07`).
- **Gauge Plate** (`{colors.plate}`): the disc inside each ring, and the rest state of the pin and gear. Solid `Color(white: 0.12)`, not white ink at 12%.
- **Plate Hover** (`{colors.plate-hover}`): pin and gear while hovered, and the pin while the dock is held open.
- **Ink** (`{colors.ink}`): marks, titles, and readouts. Hierarchy is opacity, not a second gray.

Ink opacities that recur: the readout is full white, actions `0.85`, secondary copy `0.55` to `0.60`, ring tracks `0.16`, the dock divider `0.12`. The left-edge hairline runs from white `0.22` at the crown to `0.05` at the foot, the same light as the app icon. A wash of white `0.08` falls from the top of the fill and is gone by mid-height. The dimmed remainder of a usage bar is the gauge gradient at `0.40`.

### Gauge

- **Gauge Green** (`{colors.gauge-green}`): 0% on the usage scale.
- **Gauge Yellow** (`{colors.gauge-yellow}`): one third of the way.
- **Gauge Orange** (`{colors.gauge-orange}`): two thirds of the way.
- **Gauge Red** (`{colors.gauge-red}`): 100% only.
- **Unlimited** (`{colors.unlimited}`): the filled bar when a bucket has no cap. It is a flat green, not the gradient.

**The Heat Rule.** Red is 100%. The bar paints the whole scale, bright up to the used amount and dimmed after it, so a low number never looks hot. The weekly ring uses the same stops around the circle. A round line cap is forbidden on that ring, because the red end would show behind 12 o'clock.

### Provider

- **Claude** (`{colors.claude}`): Claude's session ring and the disc behind its popover mark.
- **Grok** (`{colors.grok}`): Grok Build's session ring. Custom providers named green use this same value.
- **Antigravity** (`{colors.antigravity}`): Antigravity's session ring.
- **Copilot** (`{colors.copilot}`): Copilot's session ring, and the pin while the dock is held open. Custom providers named blue use this same value.
- **Custom Orange** (`{colors.custom-orange}`), **Custom Yellow** (`{colors.custom-yellow}`), **Custom Purple** (`{colors.custom-purple}`), **Custom Pink** (`{colors.custom-pink}`): the extra choices in Manage Providers. They are badge identity only.

**The Vendor Ink Rule.** A provider color paints that tool's session ring and the small disc in its popover. It does not paint the dock, the weekly ring, or general chrome. The pinned pin borrows Copilot blue because that is the value in the code. Do not introduce a second blue to "separate" them.

## Typography

**Display Font:** none. The system has no display size.
**Body Font:** SF Pro (the system sans).
**Label/Mono Font:** SF Pro Rounded for the ring readout, with monospaced digits. A 10pt monospaced face appears only on the raw test reply in Manage Providers.

**Character:** Reading text is a quiet system sans. The number under a ring is a gauge numeral: heavier, slightly rounder, and tabular so it doesn't jitter as the percent changes.

### Hierarchy

- **Headline** (semibold, 15pt): popover title and the Settings title.
- **Title** (medium, 13pt): a usage-row name, and section titles in Manage Providers (those are semibold).
- **Body** (regular, 12pt): hints, errors, toggles, and settings rows.
- **Label** (bold, 11.5pt, rounded, monospaced digits): the percent under a ring, full white.
- **Meta** (regular or medium, 11pt): reset times at 55% opacity, "20% Used" at 80%, and the one-line detail under the rows at 60%.

**The Readout Rule.** The number under a ring is 11.5pt, bold, rounded, and monospaced. It is not a caption to restyle into tracked uppercase.

## Layout

The dock is not a page grid. It is a vertical strip, centered on the visible height of the display under the pointer, flush with that display's right edge. Open, it is 52pt wide. Collapsed, it is an 18×58pt tab. Rings stack with 11pt between them and 3pt between a ring and its readout. The gauges and the controls are separate groups, 14pt apart. The pin and gear stack with 6pt between them, under an 8pt gap from a 20×1pt divider. Dock padding is 14pt top, 12pt bottom, 7pt leading, 6pt trailing.

The usage popover is 290pt wide with 16pt padding and 14pt between blocks. Settings is the same padding and rhythm at 220pt wide. Manage Providers is a separate window, 440×620pt, padded 20pt, and it uses the system form layout rather than the dock's rhythm.

There are no breakpoints. The strip does not reflow onto the left, the top, or into a free window. Sizes in the prose are macOS points. The frontmatter writes those same numbers as px so a preview keeps the ratios. They were not converted.

**The Edge Rule.** The right side of the scoop is the edge of the screen. It has no border, no margin, and no second corner.

## Elevation & Depth

The dock's shape paints no shadow: an obsidian fill, a short wash of light from the top, and a 1pt hairline along the left contour. The window that holds it, and every popover, uses the macOS system shadow (`NSPanel.hasShadow`, the system popover on `ultraThinMaterial`). That system shadow is the lift. Anything that leaves the dock repeats it, and only it.

The app icon draws its own shadow (down 12pt, blur 28, black at 35%) on the icon tile. That shadow is not a UI elevation. Do not copy it onto the dock or a popover.

### Shadow Vocabulary

- **System float** (macOS window and popover shadow; the app sets no offset, blur, or color): the panel, the usage popover, and the settings popover.

**The One Lift Rule.** One shadow, the system's. Do not add a softer second shadow, and do not invent a ramp.

## Shapes

The dock is a scoop. Left corners are 18pt when open and 10pt when collapsed. The right side runs off the screen and is not closed. The hairline follows that same path, so it never draws a right edge.

Rings, the plate inside them, the pin, the gear, and the popover's header disc are circles. The 38pt badge contains a plate inset 5.5pt. The session stroke is 2.8pt with a round cap. The weekly stroke is 2.2pt with a butt cap. Tool buttons are 22pt circles with a 0.75pt stroke.

Usage bars and the collapse handle are capsules. Bars are 6pt tall. The handle is 18×3.5pt. Popovers use the system corner. The app does not set one.

**The Scoop Rule.** Round the left. Leave the right open.
**The Circle Rule.** A provider is a circle. A limit is a capsule. Don't swap them.

## Components

### Provider badge

A 38pt circle. Inner plate, session ring in the provider color, optional weekly ring in gauge heat, white vendor mark at 15 or 16pt. Custom providers show a 14pt bold rounded initial instead of a mark. The readout sits 3pt below. Hover scales the whole cell to 1.06 on a spring (response 0.25, damping 0.72). A 150ms delay keeps a passing pointer from flashing the popover. Click pins that popover.

### Usage bar

A 6pt capsule. Finite usage shows the gauge gradient across the full width at 40% opacity, with the used portion bright on top. Unlimited is a flat Unlimited fill. Missing data is an idle track at ink `0.10` and the glyph —. On open, the bright portion draws from the leading edge to the true percent in 0.35s ease-in-out, the same ease as the ring. The dim scale, the label, and the percent stay still. Reduce Motion shows the final fill immediately. A later reading eases to the new percent and does not replay from empty. The sheet itself stays the system popover.

### Edge dock

The open scoop. Rings, then a break, then a 20×1pt divider at ink `0.12`, the pin and gear, and a 16×3pt collapse handle at ink `0.34`. Empty and still searching shows nothing in the ring stack. Empty after search shows "None found" in 11pt medium at ink `0.60`, in a 38pt-wide line.

### Collapsed tab

The same fill and hairline as the dock, at a 10pt left radius, 18×58pt. A bold 9.5pt chevron sits slightly left of center and shifts another 1.5pt left on hover. Hover also opens the dock when auto-hide is on.

### Tool button

Pin and gear, 22pt circles, plain buttons. Rest is Gauge Plate, a 0.75pt stroke at ink `0.16`, and a 10pt symbol at ink `0.72`. Hover and the open gear lighten the plate and raise the ink to `0.95`. The pin, while the dock is held open, uses Copilot blue for the symbol and a blue stroke at 60% opacity. Gear stroke stays white.

### Usage popover

290pt wide and as tall as its rows, up to the visible screen minus 64pt, then the rows scroll. 16pt inset, dark `ultraThinMaterial`. Header is a 26pt disc at the provider color and 25% opacity, a 14pt white mark, and the 15pt semibold title. Rows follow. The popover arrow points at the badge, on the leading edge.

### Settings and Manage Providers

Native on purpose. Settings is a 220pt material popover: a title, system switches, plain text buttons, and dividers at ink `0.12`. Manage Providers is a dark system window with rounded-border fields, system buttons, and 18pt color dots for the custom palette. The selected dot has a 2pt white ring. Don't restyle these into dock rings.

## Do's and Don'ts

### Do:

- **Do** keep the dock on Obsidian at 96% opacity, open on the right, with the hairline only on the left contour.
- **Do** paint the session ring in that provider's color and the weekly ring in gauge heat.
- **Do** leave the readout at 11.5pt bold rounded monospaced digits.
- **Do** lift popovers with the macOS system shadow, on dark thin material.
- **Do** leave Settings and Manage Providers on system switches, fields, and buttons.
- **Do** show — on an idle track when the percent is unknown.

### Don't:

- **Don't** close the right edge of the scoop, or give the dock a right border.
- **Don't** paint the dock, the weekly ring, or general chrome in a provider color.
- **Don't** let red appear before 100%, or put a round cap on the weekly ring.
- **Don't** add a custom shadow, a second shadow, or the app-icon shadow to UI.
- **Don't** replace a vendor mark with a generic icon, or restyle the readout as a label.
- **Don't** invent a responsive layout. The strip has two widths: 52pt and 18pt.
