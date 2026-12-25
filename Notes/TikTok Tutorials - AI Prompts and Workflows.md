---
tags: [tiktok, tutorial, ai-prompts-and-workflows]
date: 2026-12-25
---
# TikTok Tutorials - AI Prompts and Workflows
<!-- tldr:start -->
- Replace one-off master prompts with step-by-step reusable workflows and a weekly `CLAUDE.md` log audit that converts every broken script or fix into a permanent one-line rule (`7721297215469194526`, `7721289875688885534`, `7709655099752156429`).
- Always run prompt optimization -> Research/Builder/Review critic agents -> cross-model Codex review before accepting builds (`7716742203879591199`, `7705673187983428894`).
- Generate and approve 3 concept images via Codex before building in Studio, or slice 30-second gameplay videos into 2 fps frames so Claude can study real menus and effects (`7721439421739830558`, `7721048947346672910`).
- Connect Claude Code + Roblox Studio MCP + Codex Plus + Obsidian Vault + Blender MCP, offloading research, prompt drafting, and Obsidian queries to Codex (and keeping Fable 5.2 for hard reviews) to preserve Claude usage limits (`7715077683373149471`, `7712729456477048095`, `7706280685874515231`).
- Run a skeptical 16-year-old 'AI slop' visual audit and synthesize public dev-forum/interview lessons from the top 20 developers in your genre (`7709030206668934431`, `7711160872239942942`).
<!-- tldr:end -->

How to prompt, organise and review AI agents that build a Roblox game.

## Generate and approve three concept images via Codex before building in Studio
- **Source:** @dreamspiredev, 2026-12-20, https://www.tiktok.com/@dreamspiredev/video/7721439421739830558
- **Problem:** Letting Claude build directly in Roblox Studio causes it to guess the visual direction and waste build iterations.
- **Steps:**
  1. Connect your Claude agent to Codex so it can generate concept images.
  2. Ask Claude not to build yet and instead generate three concept images of what you want.
  3. Pick your favorite concept and fix any visual issues while it is still an image.
  4. Tell Claude to build that exact approved picture in Roblox Studio, then screenshot the build and fix every difference compared to the image.
- **Tools or prompt:** Claude agent connected to Codex; exact on-screen prompt: "Don't build yet. Make 3 pictures of [what I want] and wait for my pick. Then build exactly that picture in Studio and fix every difference."
- **Caution:** none
## Slice 30-second gameplay recordings into frames so Claude can study UI and VFX
- **Source:** @dreamspiredev, 2026-12-19, https://www.tiktok.com/@dreamspiredev/video/7721048947346672910
- **Problem:** Claude cannot watch raw video files directly, causing it to guess how reference games structure menus, animations, and effects.
- **Steps:**
  1. Record 30 seconds of gameplay from a reference Roblox game and drop the video file into your project folder.
  2. Prompt your Claude agent to cut the video into frames at 2 pictures per second.
  3. Have Claude list every menu, animation, and visual effect it observes in the frames.
  4. Instruct Claude to build the target mechanic in the same way using your own original art.
- **Tools or prompt:** Claude agent; exact on-screen prompt: "Cut my gameplay video into 2 pictures a second. List every menu, animation and effect you see. Then build [the part I want] the same way, with my own art."
- **Caution:** Only study structure/mechanics and use original art so you do not infringe another developer's copyrighted assets.
## Connect your Claude agent to Codex for built-in image generation
- **Source:** @dreamspiredev, 2026-12-18, https://www.tiktok.com/@dreamspiredev/video/7720678971838434590
- **Problem:** Claude cannot generate strong reference images natively on its own.
- **Steps:**
  1. Instruct your Claude agent to connect to Codex.
  2. Use the connected Codex image generation capability whenever your Claude workflow needs visual concepts or references.
- **Tools or prompt:** Claude agent + Codex; caption prompt: "claude, connect to codex"
- **Caution:** none
## Set up a four-tool AI stack for solo Roblox game development
- **Sources:**
  - @dreamspiredev, 2026-12-03, https://www.tiktok.com/@dreamspiredev/photo/7715077683373149471
  - @dreamspiredev, 2026-11-27, https://www.tiktok.com/@dreamspiredev/photo/7712729456477048095
- **Problem:** Solo developers need an organized workflow connecting AI coding, Roblox Studio, project memory, and 3D modeling.
- **Steps:**
  1. Choose a capable AI coding setup (the creator uses Opus 5.5 with Claude Code Max, noting the Pro plan ran out of usage too quickly).
  2. Connect your AI to the Roblox Studio MCP so it can write code and upload models directly.
  3. Connect your AI to a free Obsidian Vault to keep notes organized and act as an AI reference brain.
  4. Learn Blender or connect Blender MCP (free) to build most 3D models outside Roblox Studio.
  5. Use Claude Code (Pro or Max) as your primary Roblox development agent.
  6. Link ChatGPT Codex Plus directly with Claude and offload process questions, prompt drafting, some image generation, and Obsidian vault lookups to Codex because it hits usage limits much more slowly.
  7. Use Gemini's free tier for extra image generation when Codex's images are not strong enough.
  8. Connect Blender (free) to both Claude Code and Codex for 3D models and animations.
  9. Connect an Obsidian vault full of screenshots and prompts to both tools as shared project memory.
  10. Use an external audio source (slide text reads "six mint" [unclear exact platform name, possibly Pixabay/Six Mint]) to source sound effects and music.
- **Tools or prompt:** (7715077683373149471) Opus 5.5 with Claude Code Max, Roblox Studio MCP, Obsidian Vault, Blender / Blender MCP; (7712729456477048095) Claude Code Pro/Max, ChatGPT Codex Plus, Gemini (free tier), Blender, Obsidian, "six mint" [unclear audio tool name]
- **Caution:** Using multiple free accounts on Gemini ("free tier on different accounts") may violate platform Terms of Service.
## Build and iteratively patch reusable step-by-step agent workflows instead of one-off master prompts
- **Sources:**
  - @momentumcash, 2026-12-20, https://www.tiktok.com/@momentumcash/video/7721297215469194526
  - @momentumcash, 2026-12-20, https://www.tiktok.com/@momentumcash/video/7721289875688885534
- **Problem:** Relying on single mega-prompts yields inconsistent 3D models, VFX, and scripts that repeat the same mistakes across projects.
- **Steps:**
  1. Tell your Claude agent to research high-quality GitHub repositories and professional techniques for the asset pipeline you need (3D models, VFX, or scripting).
  2. Have it consolidate the strongest methods into a numbered, step-by-step custom workflow (for example: gather reference -> block out shape -> detail -> texture/materials -> test in Roblox Studio).
  3. Test the workflow on one project and one reference image, and give specific feedback every time the output falls short.
  4. Whenever you spot a flaw, patch the workflow document itself (e.g., adding a step to verify weapon grip alignment) so future runs never repeat that error.
  5. Replace one-off master prompts with explicit step-by-step workflows for each asset type (3D models, VFX, scripting).
  6. Every time an agent produces a flaw, update the workflow steps directly (on-screen example: adding step 6 "Check grip lines up with hand") so the mistake is permanently fixed for future runs.
- **Tools or prompt:** (7721297215469194526) Claude agent + GitHub repositories; spoken prompt: "Find high quality GitHub repos and professional techniques related to whatever workflow you're trying to build. Combine the best methods into a custom workflow, then give it one project and one reference to test that workflow and give it good feedback every time the output falls short."; (7721289875688885534) Claude agent (custom step-by-step workflow docs)
- **Caution:** none
## Combine prompt optimization, critic agents, and Codex cross-review in every build cycle
- **Source:** @momentumcash, 2026-12-08, https://www.tiktok.com/@momentumcash/video/7716742203879591199
- **Problem:** Executing raw prompts with a single unreviewed AI agent leads to ambiguous plans, low quality bars, and blind spots.
- **Steps:**
  1. Before building anything, have Claude optimize your prompt into a clear step-by-step plan, ask clarifying questions, and wait for your go-ahead.
  2. Use a critic agent to define quality standards upfront, review the builder's work against that bar, list fixes, and loop until it passes.
  3. Pair Claude with a second AI tool like OpenAI Codex to review Claude's work, give a second opinion on creative decisions, and generate reference images.
- **Tools or prompt:** Claude agent + Critic agent + OpenAI Codex; exact on-screen prompts: #1 "Before you build anything, optimize this prompt. Rewrite it into a clear, step-by-step plan, ask me about anything unclear, then wait for my go." #2 "Use a critic agent. Have it set a quality bar first, review the builder's work against it, list what needs fixing, and keep going until it passes."
- **Caution:** none
## Synthesize public advice from the top 20 developers in your Roblox genre into an action checklist
- **Source:** @momentumcash, 2026-11-23, https://www.tiktok.com/@momentumcash/video/7711160872239942942
- **Problem:** Guessing what makes a genre succeed wastes dev cycles on mistakes top Roblox studios already solved.
- **Steps:**
  1. Prompt your Claude agent to identify the developers behind the 20 biggest Roblox games in your genre.
  2. Have it research their interviews, developer forum posts, and public statements for repeatable lessons on retention, design, and growth.
  3. Convert the findings into a concrete checklist tailored to your own game.
- **Tools or prompt:** Claude agent; spoken prompt: "Research the developers behind the 20 biggest Roblox games in your genre. Study their interviews, developer forums, and public posts to find the best advice they've shared about making successful games. Then turn everything into a checklist that you can actually apply to your own Roblox game."
- **Caution:** none
## Run a weekly log audit that turns agent mistakes into one-line rules in CLAUDE.md
- **Source:** @momentumcash, 2026-11-18, https://www.tiktok.com/@momentumcash/video/7709655099752156429
- **Problem:** AI agents repeat the same scripting and Roblox Studio mistakes across sessions when lessons are not persisted.
- **Steps:**
  1. Schedule a weekly review telling your Claude agent to inspect the logs of every run it performed on your Roblox project that week.
  2. Have it list every broken script, wasted run, or user correction.
  3. Distill each failure into a concise one-line rule (on-screen examples: edit the right named script, add server checks on every RemoteEvent, test first in play mode) and save it into `CLAUDE.md` so every future run starts smarter.
- **Tools or prompt:** Claude agent + `CLAUDE.md` memory file; spoken prompt: "Read the logs of every run you did on my Roblox game this week. Find every time you broke a script or I had to correct you and turn each one into a one-line rule in CLAUDE.md so every run starts smarter."
- **Caution:** none
## Instruct Claude to apply second-order thinking, inversion, and first principles to design decisions
- **Source:** @momentumcash, 2026-11-17, https://www.tiktok.com/@momentumcash/video/7709264556719115551
- **Problem:** Agents accept surface-level game design ideas without examining downstream player exploits or root causes.
- **Steps:**
  1. Prompt your Claude agent to study mental models including second-order thinking, inversion, and first-principles thinking.
  2. Instruct it to automatically apply the most relevant mental models whenever evaluating game ideas, making architecture decisions, or solving gameplay problems.
- **Tools or prompt:** Claude agent; spoken prompt: "Study popular mental models like second order thinking, inversion and first principle thinking. Automatically apply the most relevant models when making decisions, solving problems, or evaluating ideas."
- **Caution:** none
## Run a skeptical 16-year-old player audit to hunt down and fix visual 'AI slop' giveaways
- **Source:** @momentumcash, 2026-11-17, https://www.tiktok.com/@momentumcash/video/7709030206668934431
- **Problem:** Players quickly dismiss games that show obvious AI tells like generic UI, mismatched art styles, or out-of-place 3D models.
- **Steps:**
  1. Prompt your Claude agent to role-play a skeptical 16-year-old Roblox player who assumes every game is AI-generated.
  2. Have it list every visual detail giving away AI involvement—generic UIs, inconsistent art styles, and mismatched 3D models.
  3. Fix the biggest giveaways until the game has a cohesive visual identity and intentional polish.
- **Tools or prompt:** Claude agent; spoken prompt: "Simulate a 16 year old playing my Roblox game who assumes every game is made by AI and have them point out every visual detail that gives away AI involvement, from generic UIs to inconsistent art styles and 3D models that don't fit the game's aesthetic. Then fix the biggest giveaways until the game feels intentionally designed with its own identity, polished details, and consistent quality."
- **Caution:** none
## Feed scraped analytics reports into NotebookLM to listen to a 20-minute audio briefing
- **Source:** @momentumcash, 2026-11-11, https://www.tiktok.com/@momentumcash/video/7707039136946933023
- **Problem:** Long text analytics reports are tedious to read and easy to skip.
- **Steps:**
  1. Have your Claude agent gather and analyze performance data (the creator scraped his TikTok video metrics to identify winning patterns).
  2. Feed the compiled analysis into Google NotebookLM to generate a two-host audio podcast summarizing the insights so you can listen instead of reading dense text blocks.
- **Tools or prompt:** Claude agent + Google NotebookLM
- **Caution:** Respect platform terms of service when scraping external account data.
## Research hit genre games (e.g., Valorant/CS), build with MCP tools, and run iterative real-player playtests
- **Source:** @momentumcash, 2026-11-10, https://www.tiktok.com/@momentumcash/video/7706652586702589214
- **Problem:** Building genre games without analyzing core fun factors and running player-perspective playtests produces awkward mechanics.
- **Steps:**
  1. Prompt your Claude agent (on-screen shows Fable 5.2) to research top games in your target genre (such as Valorant and Counter-Strike) to dissect what makes them fun.
  2. Use that research to plan and build your Roblox game (the video suggests connecting Claude to ForgeGUI MCP for visuals and audio).
  3. Have the agent playtest like a real player to catch anything confusing, broken, or unfun, iterating until gameplay feels right.
- **Tools or prompt:** Claude agent (Fable 5.2) + ForgeGUI MCP
- **Caution:** Unproven claim that ForgeGUI takes quality "to another level" (possibly promotional); note conflicting creator feedback from @dreamspiredev (7713797843424775455) who reported poor value from Forge GUI's paid Creator Plan.
## Use Opus 5.5 for routine builds and reserve expensive Fable 5.2 for hard problems and final reviews
- **Source:** @momentumcash, 2026-11-09, https://www.tiktok.com/@momentumcash/video/7706280685874515231
- **Problem:** Running top-tier frontier models (like Fable 5.2) on every routine edit rapidly drains paid Claude usage quotas.
- **Steps:**
  1. Keep Claude Opus 5.5 as your default model for day-to-day Roblox coding and asset tasks.
  2. Switch to Fable 5.2 selectively only when you need maximum reasoning intelligence on hard problems or when doing a final review of your work.
- **Tools or prompt:** Claude Opus 5.5 (default) + Claude Fable 5.2 (escalation/review)
- **Caution:** Model pricing, names, and quota burn rates depend on current Anthropic plans.
## Coordinate Research, Builder, and Review subagents with a persistent mistake-and-fix log
- **Source:** @momentumcash, 2026-11-08, https://www.tiktok.com/@momentumcash/video/7705673187983428894
- **Problem:** A single AI agent executing unchecked work introduces avoidable bugs and forgets past lessons.
- **Steps:**
  1. Prompt your Claude agent to spin up three specialized agents: #1 Research Agent, #2 Builder Agent, and #3 Review Agent.
  2. Have the three agents collaborate to catch each other's mistakes and refine outputs before presenting results to you.
  3. Maintain a running log recording every mistake made, how it was fixed, and what was learned so future builds avoid repeating past errors.
- **Tools or prompt:** Claude multi-agent workflow (Research Agent, Builder Agent, Review Agent + running mistake log); spoken prompt: "Create three specialized agents: one researches, one builds, and one reviews the work. Have those agents work together, catch each other's mistakes, and improve the results before showing me anything. Keep a running file of every mistake made, how it was fixed, and what was learned."
- **Caution:** none
