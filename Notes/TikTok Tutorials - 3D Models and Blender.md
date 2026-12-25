---
tags: [tiktok, tutorial, 3d-models-and-blender]
date: 2026-12-25
---
# TikTok Tutorials - 3D Models and Blender
<!-- tldr:start -->
- Always model in untextured gray clay first from a 4-view reference sheet (front, side, top, 3/4) and run silhouette critic agents across all angles before touching textures or lighting (`7720002500211920159`, `7714532769426132255`).
- Write an exact model blueprint (dimensions, part counts, colors, materials, moving parts) from hero, exploded, and 360 views before generating geometry (`7709389023105649950`).
- Use a rough sketch + numbered reference images + structured ChatGPT spec + local interactive 3D viewer (including side-by-side reference view and R15 in-hand preview) before importing into Roblox (`7718852817695296799`, `7719735727688322318`).
- Audit existing game assets for bad proportions, muddy textures, or style clashes, regenerate references in ChatGPT, and iterate with a separate critic agent until passing (`7709035596139744543`).
<!-- tldr:end -->

How to plan, build and check 3D models for Roblox with references, Blender and critic agents.

## Review AI-generated 3D models side-by-side against references in a local interactive 3D viewer
- **Source:** @dreamspiredev, 2026-12-16, https://www.tiktok.com/@dreamspiredev/video/7719735727688322318
- **Problem:** Judging 3D model fidelity (such as facial proportions or silhouette) is slow if you import directly into Roblox Studio without inspecting angles against the reference.
- **Steps:**
  1. Give your model (the creator tested Claude Opus 5.5 High and ChatGPT GPT-6.3 Astra High) a reference image plus bulleted geometric constraints (wing blade counts, negative space between horns and wings, dorsal crystals, tail taper).
  2. Ask the AI to open the generated model in an interactive local 3D viewer with orbit/zoom and preset camera buttons (3/4 view, Front, Side, Back, Top, Face).
  3. Ask the AI to place the reference image next to the interactive 3D viewer so you can compare proportions side by side before importing into Roblox.
  4. Note the creator's test observation: Opus 5.5 High closely matched the dragon reference, whereas Astra 6.3 High had a noticeably distorted face.
- **Tools or prompt:** Claude Opus 5.5 High, ChatGPT GPT-6.3 Astra High, local HTML 3D viewer; exact on-screen follow-up prompts: "can you open it here in an interactive 3d viewer?" and "Can you put the reference image next to the interactive 3d viewer so i can compare them side by side?" (parts of the initial dragon spec prompt are [unclear] in video frames).
- **Caution:** Single-model comparison on one dragon asset; results may vary across assets.
## Build detailed 3D Roblox weapons with a sketch, multi-angle references, ChatGPT prompt spec, and local viewer
- **Source:** @dreamspiredev, 2026-12-13, https://www.tiktok.com/@dreamspiredev/video/7718852817695296799
- **Problem:** Vague one-line prompts produce generic, low-detail 3D models that fail to match the intended silhouette, textures, or in-hand scale.
- **Steps:**
  1. Decide what asset to build and draw a very simple base sketch of its shape.
  2. Gather multiple reference images showing specific textures, bevels, in-hand scale, and motion/VFX behavior (storing references in an Obsidian vault helps).
  3. Use ChatGPT (GPT-6.2 Sol Medium shown on screen) to draft a structured prompt defining what each numbered reference image controls, model finish, idle VFX behavior, Blender deliverables (.blend + import-ready mesh/textures), a local 3D viewer with orbit/zoom and avatar in-hand preview, and Roblox Tool Handle/right-hand grip packaging.
  4. Send the prompt and references to Claude, then inspect the finished model and idle effects in the local 3D viewer (including on a default R15 avatar hand) before uploading to Roblox.
- **Tools or prompt:** ChatGPT (GPT-6.2 Sol Medium), Claude, Blender, Obsidian vault, local 3D web viewer; on-screen prompt structure sections: REFERENCE DIRECTION (per-image role), MODEL AND FINISH, ALWAYS-ON [VFX], VIEWER AND ROBLOX HANDOFF (editable .blend, import-ready mesh/textures, local viewer URL, Roblox Tool with aligned Handle and one-handed right-hand grip).
- **Caution:** Prompt shown references Asta's Demon Slayer Sword (Black Clover IP); adapt into original designs to avoid Roblox copyright/DMCA issues.
## Model in gray clay first with a multi-view reference sheet and silhouette critic agents
- **Sources:**
  - @momentumcash, 2026-12-16, https://www.tiktok.com/@momentumcash/video/7720002500211920159
  - @momentumcash, 2026-12-02, https://www.tiktok.com/@momentumcash/video/7714532769426132255
- **Problem:** Jumping straight into textured 3D modeling produces warped silhouettes and broken proportions.
- **Steps:**
  1. Have your agent gather real-world reference photos (or generate a reference image with ChatGPT) and combine them into a single multi-view sheet (front, side, top, and three-quarter views).
  2. Build an untextured gray clay model first to focus strictly on form.
  3. Run critic agents to compare the clay model's silhouette against the reference in every view and correct shape and proportions until they match.
  4. Only after silhouettes match, move on to textures, materials, and lighting.
  5. Have Claude use ChatGPT to generate your target reference image.
  6. Build the clay model first without textures.
  7. Use critic agents to compare silhouettes and fix missing/misaligned geometry before moving to textures, materials, and lighting.
- **Tools or prompt:** (7720002500211920159) Astra 6.3 / Claude agent + ChatGPT (for reference images) + critic agents; (7714532769426132255) Claude agent + ChatGPT + critic agents
- **Caution:** none
## Document an exact 3D model blueprint from hero, exploded, and 360 views before modeling
- **Source:** @momentumcash, 2026-11-18, https://www.tiktok.com/@momentumcash/video/7709389023105649950
- **Problem:** AI agents hallucinate missing components and wrong proportions when modeling directly from raw images without a written spec.
- **Steps:**
  1. Give your Claude agent three reference views: a hero shot, an exploded view, and a 360-degree turnaround.
  2. Before modeling anything, require it to write a structured blueprint documenting exact dimensions, part counts, colors, materials, and moving parts.
  3. Instruct the agent to build the 3D model strictly from that blueprint instead of guessing from the images.
- **Tools or prompt:** Claude agent; spoken prompt: "Build a blueprint before making any 3D models. Give it three reference images: a hero shot, an exploded view, and a 360 turnaround. Document all exact dimensions, part counts, colors, materials, and moving parts. Build the models from that blueprint, not by guessing from the images."
- **Caution:** none
## Audit weak in-game 3D models, regenerate ChatGPT references, and iterate with a separate critic agent
- **Source:** @momentumcash, 2026-11-17, https://www.tiktok.com/@momentumcash/video/7709035596139744543
- **Problem:** Existing games accumulate uneven 3D assets with bad proportions, muddy textures, or clashing styles.
- **Steps:**
  1. Prompt your Claude agent to scan every 3D model in your Roblox game for bad proportions, low-quality textures, or inconsistent art style.
  2. Use ChatGPT to generate cleaner, style-consistent visual references for each flagged model.
  3. Run a separate critic agent comparing each rebuilt model against its reference and keep iterating until the critic passes it.
- **Tools or prompt:** Claude agent + ChatGPT + separate critic agent; spoken prompt: "Find every model in my Roblox game with bad proportions, low quality textures, or inconsistent style. Use ChatGPT to generate better visual references for those models. Then have a separate critic agent compare each model against its reference and keep improving the models until the critic passes it."
- **Caution:** none
