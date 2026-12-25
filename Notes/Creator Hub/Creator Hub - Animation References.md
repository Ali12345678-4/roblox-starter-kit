---
tags: [area/animation, millionaires-club, needs-safety-check]
date: 2026-12-24
---
# Creator Hub - Animation References

<!-- tldr:start -->
- 201 clips from 51 posts, grouped by subject: 1:1 remakes, combat, walks and runs, weapons, cutscenes, creatures. Most use blocky R6 characters.
- R6 rule set for Claude: use a reference of the exact move, never pose from memory, turn the whole torso, speed up into the hit, then hold 4 to 6 frames.
- R6 has no elbows or knees. Fake a bend by sliding the limb out of its socket (arms 1 stud at most, legs 1.5, head 0.15), then rotate it.
- Loops must match in pose and in speed at the seam. Planted feet stay planted.
- To copy a video: match the camera first, then the poses, then lay the result over the original.
- Look with `get_asset_frames`: `sheet` for the whole move, `burst` for the hit. Study only, no licence is stated.
<!-- tldr:end -->

Clips of R6 combat, walks, runs, weapons and cutscenes, with rules for posing and timing. Each line is one post with its two clearest references. `(+3)` means three more: search the post's title. `get_summary` on an ID gives its Discord link.

## R6 animation rules that posters use
From post 1584730826367574076. They are community advice, not tested here.
- **Before posing:** find a reference of the exact move. Measure its wind-up, hit frame, hold, torso twist and reach.
- **Posing:** treat arms as forearms and legs as shins. Keep limbs out of the torso and legs uncrossed. A straight punch needs 30 to 110 degrees of torso turn and a lunge.
- **Timing:** guard, wind-up, release, contact, hold, follow-through, recovery. Speed up into the hit, then hold 4 to 6 frames. Do not leave everything on linear easing.
- **Travel:** do not key `HumanoidRootPart`.
- **Stiff result:** detach limbs on purpose and avoid rigid poses (post 1582825763630096546).
- **Tracking:** study the reference frame by frame and draw lines along the joints (post 1580425647598346350). Skeleton tracing fails on blocky R6 footage (post 1583904610345553950).

## Remakes next to their original
- opus 5.6 is overly broken (+4): `roblox-20261224-opus-5-6-is-overly-broken-skyline-swing-7175f9`, `roblox-20261224-opus-5-6-is-overly-broken-side-by-side-e241e5`
- 1:1 animation recreation skill (+6): `roblox-20261224-1-1-animation-recreation-skill-punch-sid-d42f86`, `roblox-20261224-1-1-animation-recreation-skill-footwork-3ff5c9`
- 1:1 Anime Animations (Skill Soon): `roblox-20261224-1-1-anime-animations-skill-soon-powerup-70940b`, `roblox-20261224-1-1-anime-animations-skill-soon-side-by-8db3a5`
- My VFX Animations (+6): `roblox-20261224-my-vfx-animations-side-by-side-bd06cb`, `roblox-20261224-my-vfx-animations-damnation-side-by-side-b1a0d4`
- 1:1 copy from youtube clip to your roblox stud (+2): `roblox-20261224-1-1-copy-from-youtube-clip-to-your-roblo-9040ea`, `roblox-20261224-1-1-copy-from-youtube-clip-to-your-roblo-7ea6f9`
- skill im working on (for models vfxs animation: `roblox-20261224-skill-im-working-on-for-models-vfxs-anim-28d139`
- Scene Copy System: `roblox-20261224-scene-copy-system-beach-fight-side-by-si-7a1a02`
- Simple Non-Roblox to Roblox conversion (+1): `roblox-20261224-simple-non-roblox-to-roblox-conversion-r-c5ec75`, `roblox-20261224-simple-non-roblox-to-roblox-conversion-t-6c477e`
- Custom Plugin+ skill (+3): `roblox-20261224-custom-plugin-skill-v5f-comparison-74f96a`, `roblox-20261224-custom-plugin-skill-sol-polish3-277912`
- trying to make a 11 replica anim skill (+2): `roblox-20261224-trying-to-make-a-1-1-replica-anim-skill-9e4c4f`, `roblox-20261224-trying-to-make-a-1-1-replica-anim-skill-bc5333`
- Trying to make a 1:1 animation skill (+9): `roblox-20261224-trying-to-make-a-1-1-animation-skill-bac-c198e5`, `roblox-20261224-trying-to-make-a-1-1-animation-skill-r6-d840e2`

## Combat, punches and combos
- Animation Skill Showcase (+9): `roblox-20261224-animation-skill-showcase-ripcord-v6-soun-555dd8`, `roblox-20261224-animation-skill-showcase-block-v2-vfx-sf-0f5584`
- decent combo (+1): `roblox-20261224-decent-combo-spear-ani-54ad7a`, `roblox-20261224-decent-combo-axe-r6-with-vfx-de3dea`
- ur not good bcs u remade a animation (+4): `roblox-20261224-ur-not-good-bcs-u-remade-a-animation-fis-986ec3`, `roblox-20261224-ur-not-good-bcs-u-remade-a-animation-fis-c97022`
- 1:1 replica skill (+4): `roblox-20261224-1-1-replica-skill-suit-fight-first-15-se-7579dc`, `roblox-20261224-1-1-replica-skill-capoeira-new-string-cad96f`
- what do we think: `roblox-20261224-what-do-we-think-bamboo-pole-fight-64b0ac`, `roblox-20261224-what-do-we-think-fight-showcase-v2-phone-19732c`
- Training my GPT Astra 6.3 Model for Animation (+3): `roblox-20261224-training-my-gpt-astra-6-3-model-for-anim-cd7798`, `roblox-20261224-training-my-gpt-astra-6-3-model-for-anim-9e1dac`
- Working on an R6 Animation Skill: `roblox-20261224-working-on-an-r6-animation-skill-earthsh-100f9c`
- wip hammer m1s.: `roblox-20261224-wip-hammer-m1s-ginkgo-m1-play-c12394`
- My Games Animations (+3): `roblox-20261224-my-games-animations-thieves-of-sea-1e8255`, `roblox-20261224-my-games-animations-dash-soul-berserkrus-59edab`

## Walks, runs and movement
- Finally (+6): `roblox-20261224-finally-comparison-v4-dcf6c2`, `roblox-20261224-finally-r6-pixel-walk-f9f727`
- Opus 5.6 - Creating None Slop Animations (+2): `roblox-20261224-opus-5-6-creating-none-slop-animations-s-288e93`, `roblox-20261224-opus-5-6-creating-none-slop-animations-s-133291`
- Working on a 1:1 Replication skill (+2): `roblox-20261224-working-on-a-1-1-replication-skill-r6-wa-5f7b1f`, `roblox-20261224-working-on-a-1-1-replication-skill-r6-wa-938406`
- Need help and feedback (+2): `roblox-20261224-need-help-and-feedback-grabacion-de-pant-9316e4`, `roblox-20261224-need-help-and-feedback-2026-12-09-run-fi-21c8ff`
- Movement Animation: `roblox-20261224-movement-animation-roblox-studio-2026-10-a9bafa`
- Need some feedback on my parkour movement.: `roblox-20261224-need-some-feedback-on-my-parkour-movemen-2355fb`, `roblox-20261224-need-some-feedback-on-my-parkour-movemen-9bbc7a`
- anims for a game im making + movement system (+2): `roblox-20261224-anims-for-a-game-im-making-movement-syst-fd89c5`, `roblox-20261224-anims-for-a-game-im-making-movement-syst-8a0578`

## Weapons in first person
- Holster - Free Weapon Skill: `roblox-20261224-holster-free-weapon-skill-x-holster-41ddc1`
- Working on a Animation Skill: `roblox-20261224-working-on-a-animation-skill-holster-3122e5`, `roblox-20261224-working-on-a-animation-skill-2026-12-22-9fd986`

## Cutscenes and films
- IN THIS WORLD ROBLOX ANIMATION: `roblox-20261224-in-this-world-roblox-animation-in-this-w-b52b1b`, `roblox-20261224-in-this-world-roblox-animation-in-this-w-11ca09`
- MIRACULOUS LADYBUG GAME (+2): `roblox-20261224-miraculous-ladybug-game-thv1bqwfigbwn69u-57c61b`, `roblox-20261224-miraculous-ladybug-game-ladybug-transfor-675ec3`
- DEADFALL - SHORT FILM(ANIMATION SKILL SOON): `roblox-20261224-deadfall-short-film-animation-skill-soon-73c44f`
- Astra 6.3, first cutscene and imo i hate it: `roblox-20261224-astra-6-3-first-cutscene-and-imo-i-hate-83e966`, `roblox-20261224-astra-6-3-first-cutscene-and-imo-i-hate-273535`
- horror anim: `roblox-20261224-horror-anim-joint-v3-pov-b2f0ed`, `roblox-20261224-horror-anim-project-name-85-7c0d37`
- Opus 5.6 is godlike (+1): `roblox-20261224-opus-5-6-is-godlike-tophat-combo-vs-refe-0fd2ce`, `roblox-20261224-opus-5-6-is-godlike-the-last-snowfall-re-98b8f3`
- Making animations opus 5.6 (+3): `roblox-20261224-making-animations-opus-5-6-sunset-60fps-4d7fbc`, `roblox-20261224-making-animations-opus-5-6-v2-f4350d`
- OPUS 5.6 ONE SHOT PROMPT: `roblox-20261224-opus-5-6-one-shot-prompt-zone-clash-v3-v-d63d3c`

## Creatures and props
- making a animation tool for u guys (+4): `roblox-20261224-making-a-animation-tool-for-u-guys-frog3-4514e6`, `roblox-20261224-making-a-animation-tool-for-u-guys-frog1-080c09`

## Other animation showcases
- opus 5.6 animation: `roblox-20261224-opus-5-6-animation-ihqhpxl4ox1l2efucphen-86ec4b`
- Working on a super complex animator tool (+2): `roblox-20261224-working-on-a-super-complex-animator-tool-e44434`, `roblox-20261224-working-on-a-super-complex-animator-tool-6e6df4`
- Animation Comparison: `roblox-20261224-animation-comparison-2026-12-22-04-21-46-cc0f7e`, `roblox-20261224-animation-comparison-2026-12-22-04-18-20-1293aa`
- DR STRANGE SKILLS: `roblox-20261224-dr-strange-skills-2026-12-19-19-02-19-5a4539`, `roblox-20261224-dr-strange-skills-2026-12-19-19-01-46-b05bee`
- what we thinking about this (+2): `roblox-20261224-what-we-thinking-about-this-duel-special-89465f`, `roblox-20261224-what-we-thinking-about-this-utoc6agrohia-6769a2`
- unfinished anims (+3): `roblox-20261224-unfinished-anims-roblox-2026-11-18t14-15-fe650b`, `roblox-20261224-unfinished-anims-roblox-2026-11-26t20-37-1663a9`
- decent?: `roblox-20261224-decent-sportlab-powers-8dde03`
- Animation Test (+8): `roblox-20261224-animation-test-2026-12-19-01-13-27-0f79d7`, `roblox-20261224-animation-test-2026-12-15-18-48-45-712f75`
- Lf feedback Tokyo ghoul game (+1): `roblox-20261224-lf-feedback-tokyo-ghoul-game-anims-roblo-736ebe`, `roblox-20261224-lf-feedback-tokyo-ghoul-game-anims-roblo-bebc81`
- FREE Animation Skill (+1): `roblox-20261224-free-animation-skill-jdfgdhj-a9bf1b`, `roblox-20261224-free-animation-skill-2026-11-29-17-45-23-d5485d`
- Training claude to make perfect animations (+1): `roblox-20261224-training-claude-to-make-perfect-animatio-cad877`, `roblox-20261224-training-claude-to-make-perfect-animatio-66b2ae`
- FREE cool assets: `roblox-20261224-free-cool-assets-image-22-f0c9c0`
- koji's ai training (need feedback) (+11): `roblox-20261224-koji-s-ai-training-need-feedback-nv4j51s-87c62b`, `roblox-20261224-koji-s-ai-training-need-feedback-2pv1153-dece26`
