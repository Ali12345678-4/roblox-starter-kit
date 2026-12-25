---
tags: [tiktok, tutorial, ui]
date: 2026-12-25
---
# TikTok Tutorials - UI
<!-- tldr:start -->
- Add crisp button micro-animations (hover 1.07x, press 0.95x and drop 4 px, 0.1s release pop-back) plus soft clicks and a distinct purchase sound (`7721810224834989342`).
- Audit and redesign buttons, menus, and touch controls specifically for small mobile screens (`7704167003543719199`).
- Decompose a reference UI in Gemini into isolated graphics in one clean folder and prompt Claude in a fresh chat to build new screens using strictly that folder (`7719922280045759775`, `7713612895262674206`).
- Choreograph static shop UIs with idle card motion, open/close springs, flying purchase coins, insufficient-funds shake, and pooled particles using a screenshot + structured ChatGPT prompt (`7718443343792950559`).
- Fix UI mismatches against a reference image using Claude's free Sonnet 5.6 plan, and test before paying for third-party wrappers like Forge GUI (`7722571099447233823`, `7713797843424775455`).
<!-- tldr:end -->

How to design, animate and check Roblox menus, buttons and shops, also on phones.

## Fix Roblox UI against a reference image using Claude's free Sonnet 5.6 plan
- **Source:** @dreamspiredev, 2026-12-23, https://www.tiktok.com/@dreamspiredev/video/7722571099447233823
- **Problem:** Custom Roblox UI misses visual polish or deviates from a target reference design, especially on a zero-dollar budget.
- **Steps:**
  1. Use Claude's free plan (which defaults to Claude Sonnet 5.6 on claude.ai).
  2. Send Claude a screenshot of your current Roblox UI alongside your reference image.
  3. Ask Claude to fix every spot where your UI does not match the reference.
- **Tools or prompt:** Claude Free plan (Claude Sonnet 5.6 on claude.ai)
- **Caution:** Model availability on the free plan depends on Anthropic's current offering.
## Add hover, press, release, and click-sound micro-animations to every UI button
- **Source:** @dreamspiredev, 2026-12-21, https://www.tiktok.com/@dreamspiredev/video/7721810224834989342
- **Problem:** Static Roblox UI buttons feel lifeless and amateur even when the layout itself looks fine.
- **Steps:**
  1. Prompt your Claude agent to animate every UI button across hover, press, and release states.
  2. Scale buttons up to 1.07 on hover, shrink to 0.95 and drop 4 pixels on press, and pop back on release over 0.1 seconds each.
  3. Add a soft click sound to every button and a distinct special sound for buying actions.
- **Tools or prompt:** Claude agent; exact on-screen prompt: "Animate every button: hover grows to 1.07, press shrinks to 0.95 and drops 4 px, release pops back. 0.1 s each. Soft click on every button, a special sound for buying."
- **Caution:** none
## Decompose reference UI graphics in Gemini and restrict Claude to that asset folder
- **Sources:**
  - @dreamspiredev, 2026-12-16, https://www.tiktok.com/@dreamspiredev/video/7719922280045759775
  - @dreamspiredev, 2026-11-29, https://www.tiktok.com/@dreamspiredev/video/7713612895262674206
- **Problem:** Asking AI to design Roblox UI from scratch produces inconsistent styles that do not match top-performing game interfaces.
- **Steps:**
  1. Collect reference UI screenshots with the visual style and colors you want (for example, vibrant studded UI).
  2. Upload the reference screenshot to Gemini and iteratively ask it to strip out the background, items, starbursts, text, and boxes, and export isolated graphics (empty frame, colored boxes, buttons, checkered background, and separate icons).
  3. Save all extracted graphic pieces into a single clean folder.
  4. Start a fresh chat with Claude, send ONLY that asset folder, and instruct it to build your new UI screens (such as Shop, Backpack, or Settings) using only the graphics inside that folder.
  5. Find a vibrant UI reference image whose layout and color palette match the vibe you want.
  6. Upload the image to Gemini and iteratively isolate clean assets: remove the background, items, text, starbursts, and icons; save separate versions with boxes/buttons and without boxes; then ask Gemini for an image containing just the icons/buttons/text.
  7. Screenshot/save every extracted piece into a single dedicated folder (e.g., checkered background, frame with boxes, frame with buttons, icons).
  8. Send only that folder to Claude (Opus 5.5) and tell it to use strictly those graphics when designing new menus (such as Backpack and Settings) so they match your existing Shop and Index style.
- **Tools or prompt:** (7719922280045759775) Gemini + Claude (Opus 5.5); exact on-screen Claude prompt: "Build me a UI in my game session using ONLY what you see in the folder I'm sending you now."; (7713612895262674206) Gemini + Claude (Opus 5.5); exact on-screen Gemini prompts: "can you remove the background, and clear the items and text on this screen?", "remove the starburst stuff too and get rid of the coin, the +, the shopping cart icon, and the green squares", "add back the green boxes", "now remove the green boxes and the red, yellow, brown, and purple boxes", "can you give me an image with just the icons here? the fruits, the coins, the text, etc".
- **Caution:** Copying another game's exact UI (such as Steal an Egg) risks copyright/IP complaints; tweak colors, shapes, and icons so your final UI is original. Extracting assets directly from another game's UI can infringe copyright; recolor/customize or generate original artwork before shipping.
## Animate a static Roblox shop UI using a ChatGPT-written choreography prompt plus screenshot
- **Source:** @dreamspiredev, 2026-12-12, https://www.tiktok.com/@dreamspiredev/video/7718443343792950559
- **Problem:** Basic Roblox shop UIs lack idle motion, open/close choreography, and satisfying purchase feedback.
- **Steps:**
  1. Take a screenshot of your existing static Roblox shop UI to use as a visual anchor.
  2. Use ChatGPT (GPT-6.2 Sol Medium shown on screen) to write a comprehensive UI animation prompt covering four sections: making the store feel alive (header sweep, card gradients, item idle motion, button gloss/hover/squash, card particles), open/close choreography, purchase signature moment (pending press, server-authoritative check, floating price deduction, flying coin stream into the Buy button, green pulse + gold burst on success, shake + "Not enough coins" on insufficient funds), and build/verification (reusable tunable animations, particle pooling, pausing idle effects while closed, and optional sound effects).
  3. Attach the screenshot and paste the prompt into Claude (Opus 5.5 High shown) inside your game workspace so it inspects the existing ScreenGui, balance display, catalog, and purchase flow and tests the animated result in Roblox Studio.
- **Tools or prompt:** ChatGPT (GPT-6.2 Sol Medium) + Claude (Opus 5.5 High) + Roblox Studio; on-screen prompt excerpt: "Turn my existing Roblox Store into a high-energy animated shop. Build and test it in Roblox Studio. Use my screenshot as the visual anchor... MAKE THE WHOLE STORE FEEL ALIVE... CHOREOGRAPH THE OPEN AND CLOSE... MAKE BUYING THE BIGGEST MOMENT... BUILD AND VERIFY: Use reusable, tunable Roblox UI animations. Pool the decorative particles, pause idle effects while the shop [is closed]..." Follow-up: "Can you add sound effects to the shop prompt too? I want the pop-up, button clicks, and coins flying out of the balance to sound as satisfying as they look."
- **Caution:** none
## Skip paid Forge GUI subscriptions and build Roblox UIs directly with Claude
- **Source:** @dreamspiredev, 2026-11-30, https://www.tiktok.com/@dreamspiredev/video/7713797843424775455
- **Problem:** Developers risk wasting money on third-party AI GUI subscription tools that burn credits without producing usable Roblox UI.
- **Steps:**
  1. Evaluate whether a paid GUI wrapper like Forge GUI ($20–$22/month Creator Plan) outperforms your existing Claude + Obsidian reference setup before paying.
  2. The creator reported exhausting nearly an entire month's Forge GUI Creator Plan credits in one sitting with unusable results, then canceled and got significantly better Shop/Starter Pack/Daily Reward UIs using Claude directly.
- **Tools or prompt:** Forge GUI (avoid per creator's test) vs. Claude + Obsidian vault
- **Caution:** Single creator's subjective review of Forge GUI; tool quality and pricing can change over time.
## Replace flat 2D screens with interactive 3D menus that respond to the game environment
- **Source:** @momentumcash, 2026-11-05, https://www.tiktok.com/@momentumcash/video/7704817908362284318
- **Problem:** Traditional flat Roblox ScreenGui menus feel generic and pull players out of world immersion.
- **Steps:**
  1. Prompt your Claude agent to rethink key game interfaces using interactive 3D menus instead of traditional flat 2D panels.
  2. Have the 3D UI respond dynamically to the player's environment (inspired by the Roblox game Pizza Hour shown in the clip).
- **Tools or prompt:** Claude agent; spoken prompt: "Rethink my game's UI using 3D interactions instead of a traditional flat menu."
- **Caution:** Verify 3D UI readability and tap usability on small mobile screens.
## Study Roblox UI pack references from BuiltByBit and prompt Claude Code to rebuild matching Studio screens
- **Source:** @momentumcash, 2026-11-04, https://www.tiktok.com/@momentumcash/video/7704457143210102046
- **Problem:** Solo developers struggle to conceptualize cohesive layouts for Shop, Daily Rewards, Upgrades, and Index screens.
- **Steps:**
  1. Browse `builtbybit.com` -> Roblox -> Graphics & UI to inspect commercial Roblox UI packs (such as Shop, Daily Rewards, Index, and Upgrades previews).
  2. Capture reference screenshots of layout structures and drag them into Claude Code.
  3. Prompt Claude Code to design and build your game's Shop, Daily Rewards, and Index UI in Roblox Studio matching that layout quality.
- **Tools or prompt:** BuiltByBit (`builtbybit.com`) + Claude Code + Roblox Studio; exact on-screen prompt: "make my Roblox game's shop, daily rewards and index UI look like these, then put them in my game in Studio"
- **Caution:** Video explicitly pitches "stealing paid UIs for free" without buying them. Replicating paid artists' copyrighted UI packs directly can violate copyright/DMCA and Roblox Terms of Use—either purchase a proper license or use previews strictly as loose structural inspiration with original artwork and layout changes.
## Audit and redesign buttons, menus, and controls specifically for small mobile screens
- **Source:** @momentumcash, 2026-11-04, https://www.tiktok.com/@momentumcash/video/7704167003543719199
- **Problem:** Desktop-designed Roblox UIs suffer from tiny hitboxes, cramped menus, and awkward controls on phones.
- **Steps:**
  1. Prompt your Claude agent to run a mobile-first UI audit of your Roblox game.
  2. Redesign any buttons, menus, and touch controls that are hard to tap, read, or understand on a small phone screen.
- **Tools or prompt:** Claude agent; exact on-screen prompt: "Tell your Claude agent to audit your Roblox game's interface for mobile players and redesign buttons, menus, and controls that are too difficult to use or to understand on a small screen."
- **Caution:** none
