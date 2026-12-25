---
tags: [tiktok, tutorial, scripting]
date: 2026-12-25
---
# TikTok Tutorials - Scripting
<!-- tldr:start -->
- Require Claude to map every script, mechanic, and UI element a new feature might interfere with—and build a post-integration test checklist—before writing any code (`7720706641418571038`).
- Build parameterized weapon systems where recoil, camera shake, ADS speed, and sound scale dynamically from each weapon's weight and power (`7709997598370794765`).
<!-- tldr:end -->

How to add features safely and build a weapon feel system in Roblox scripts.

## Require a pre-build impact audit and post-integration test checklist before adding features
- **Source:** @momentumcash, 2026-12-18, https://www.tiktok.com/@momentumcash/video/7720706641418571038
- **Problem:** AI coding agents frequently break existing scripts, mechanics, or UI when adding a new feature without checking dependencies.
- **Steps:**
  1. Before letting Claude build a new feature, require it to map every existing script, mechanic, and UI element the feature could interfere with.
  2. Have Claude generate a verification checklist of everything that must be tested after integration.
  3. Run through the checklist after building to confirm no regressions were introduced.
- **Tools or prompt:** Claude agent; spoken prompt: "Stop adding new features without checking how they affect your current ones. Before building anything, identify every script, mechanic and UI element the new feature could interfere with, and create a checklist of everything that needs to be tested after the integration."
- **Caution:** none
## Build a parameterized weapon feel system scaling recoil, camera shake, ADS speed, and audio by weight and power
- **Source:** @momentumcash, 2026-11-19, https://www.tiktok.com/@momentumcash/video/7709997598370794765
- **Problem:** Weapons across a shooter feel interchangeable when they share identical recoil, camera movement, and timing.
- **Steps:**
  1. Prompt your Claude agent to build a modular weapon feel system driven by each weapon's weight and power stats.
  2. Scale recoil, camera shake, aim speed, and sound effects dynamically from those parameters.
  3. Playtest and fine-tune each individual weapon until every gun feels distinct.
- **Tools or prompt:** Claude agent; spoken prompt: "Make every gun in your Roblox game feel completely different. Build a weapon system that adjusts recoil, camera shake, aim speed, and sound based on each weapon's weight and power. Then playtest and fine-tune every weapon."
- **Caution:** none
