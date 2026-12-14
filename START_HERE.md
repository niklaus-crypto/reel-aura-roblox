# Reel Aura • Local Codex handoff

## 1. Recover the exact workspace on macOS

Use Terminal with Git and Python 3.8 or newer. Allow 3 GB of free space. Sign in to GitHub as niklaus-crypto using GitHub CLI or your Git credential manager. Once the repository has been pushed, run

```bash
git clone https://github.com/niklaus-crypto/reel-aura-roblox.git
cd reel-aura-roblox
python3 restore.py
git status --short
```

For an offline Git bundle, replace the first command with
`git clone ~/Downloads/ReelAura-main.bundle reel-aura-roblox`. After that clone, set the remote with
`git remote set-url origin https://github.com/niklaus-crypto/reel-aura-roblox.git`. If GitHub creation was blocked, run `gh auth login` using your own account and `gh repo create niklaus-crypto/reel-aura-roblox --private` only if the repository is absent. Verify `gh repo view niklaus-crypto/reel-aura-roblox --json visibility` says PRIVATE before running `git push -u origin main`.

The script joins numbered 45,000,000-byte chunks, checks SHA-256 before installing either file and verifies 487 originals. It leaves changed files intact. Run it before editing. The generated files are ignored by Git. Preserve any later XML edits separately before updating chunks and the manifest.

## 2. Open the right project

Open `shared/downloads/ReelAura_Latest.rbxlx` in Studio or use the compact equivalent `ReelAura7/ReelAura.rbxl`. The older archive is reconstructed at `shared/downloads/ReelAura_FullBackup.zip`. The earlier root brief lives at Handoff/Original_START_HERE.md. The latest binary already contains the staged assets.

## 3. Resume safely

Open the repository root in Local Codex. Check Roblox Studio and Blender MCP connections and identify the open place before changes. Compare it with Handoff/Explorer.txt. Keep the owner's Workspace.Map untouched. The cloud copy uses Workspace.Harbour. Save a separate local copy before rebuilding. Do not publish. Read the original pasted requirements in attachments and the full architecture, numbers and next tasks below.
# Reel Aura

Start with [the macOS restore procedure](START_HERE.md). After cloning, run `python3 restore.py`. It restores both oversized files without Git LFS. The recorded cloud project excludes machine credentials, external DataStores and unsaved local Studio changes.

## Project layout and status

# Reel Aura | Local Codex handoff

Paused by request during V7 integration. No publishing. No live Roblox Studio or Mac filesystem was connected. This archive contains the cloud project. It cannot capture unsaved Studio changes or live DataStores. Do not overwrite an open place. Inspect its Workspace.Map first and preserve every part. The cloud place has Workspace.Harbour instead.

## Entry points

- ReelAura7/ReelAura.rbxl is the latest binary. shared/downloads/ReelAura_Latest.rbxlx is the XML export. Handoff/Explorer.txt records the saved hierarchy. Handoff/Verification.txt records the export checks.
- ReelAura7/src contains all 11 runtime scripts. From ReelAura7, Lune 0.11.2 can run build.luau. This regenerates ReelAura.rbxl from tools/Base.rbxl, Assets/rigs.json, templates and src. Back up Studio edits before regeneration. tools/Import.luau constructs the native rigs. tools/Tools.luau provides instance helpers. tools/sculpt.py authored the four Blender projects and FBX, GLB, rig data and previews under Blender 4.3.2. The native rigs approximate the geometry with native parts, welds and Motor6Ds. No custom mesh or PBR texture uploads were made.
- ReelAura6 is the last fully simulated gameplay baseline. See its README.md, CHECKS.txt, Species.csv, art generators, tests and previews. V7 inherited the tests and camera-test generator. They still assume V6 files and layout. Adapt before running the full suite in V7. ReelAuraLighting records the lighting-only intermediate build and map guard. Reef and ReelAura2 through ReelAura5 are historical. shared/downloads includes previous deliverables. Handoff/BuildExtras contains older offline helpers and the mesh preview cache.
- attachments contains the uncompleted user brief. Treat it as reference for resuming work when the owner requests it. Verify local Roblox_Studio and blender MCP availability first.

## Runtime ownership

ServerScriptService/Harbour owns sessions, plots, remotes, shops, leaderboards and payouts. Rules handles rolls, fights, tames, inventory, economy and NPC engagement. Save manages leases, Studio memory and DataStore persistence. Codes lists redemption rewards.
ReplicatedStorage/Atlas defines creatures, prices, upgrades, timing and multipliers. Motion animates existing creatures. Dive drives the camera, underwater sets, avatar, attacks and victory. Kit builds interface controls. Phone implements Drift and TideFeed, inventory, shops and rankings. Score sequences music and effects. StarterPlayer/StarterPlayerScripts/Play controls inputs, HUD, camera and streamed aquarium displays.
See ReelAura6/Species.csv for the 35 base records and Handoff/Variants.csv for all size and mutation combinations. Prices and rewards use Cash. NPC Aura delta equals likes plus five times followers minus dislikes.

## Next work, currently paused

The three new species and rod are stored in ReplicatedStorage.Assets. They are outside Atlas, the live pools, Motion and the current rod selector. Bind the joints, implement ownership and progression, then add the requested mutation system, perfect-cast path, clash, ocean effects, animated interface and AbyssGram. StarterGui.AbyssHUD is empty. Play creates ReelAura at runtime. Preserve existing saves and IDs. Check the generated models, lighting, local sounds, UI and gameplay in real Studio, including two clients, touch, low graphics and rejoining. No live tests have been performed.

## Studio layout

The complete hierarchy is in Handoff/Explorer.txt. Recorded service children are listed here.

```
Workspace Camera, Harbour
Harbour Beacon x2, Cay x17, Cloud x51, Coconut palm x7, Cumulus x69, Exchange, Hall of Fame, Jetty1, Jetty2, Jetty3, Jetty4, Jetty5, Moss x17, Plots, Promenade, Seafront, Start
Plot1 Crown, Deck1, Flower x8, Marker, Paver x3, StudioExhibit
ReplicatedStorage Assets, Atlas, Creatures, Dive, Icons, Kit, Motion, Phone, Rods, Score, Tide, Trench
Icons Base, Fish, Gear, Phone, Pods, Sell
ServerScriptService Codes, Harbour, Rules, Save
ServerStorage Creator Hub credits, Crown, Deck1, Deck2, Upstage
StarterGui AbyssHUD
StarterPlayerScripts Play
Lighting Glints, Reef rays, Sea air, Sea sky, Sunshine
```

Harbour.Plots.Plot1 through Plot5 contain Deck1 with Pod1 through Pod8. ServerStorage supplies upper floors and stairs. ReplicatedStorage.Creatures and Rods supply gameplay. Assets.Monsters holds ReefSerpent, AbyssalLeviathan and VoidKraken. Assets.Rods adds MythicAuraRod. Tide is the remote event. StarterGui.AbyssHUD is a placeholder. StarterPlayer.StarterPlayerScripts.Play constructs the runtime UI. Lighting uses Future and Realistic with quality priority, atmosphere, sky, bloom, colour correction and sun rays.

## Game balance

Players start with zero Cash, Aura and audience, one floor and Reed. Five plots each hold 8 pods per floor up to 4 floors. The next floor costs 60 × 3^(current floors − 1), giving 60, 180 and 540. Storage earns zero. Inventory and drafts plus posts each cap at 120. Only displayed creatures accrue income while connected. Sale quotes expire after 40 seconds. Legendary and above need a second confirmation.

| Water | Aura | Rod / price | Value factor |
|---|---:|---|---:|
| Sunbell Bay | 0 | Reed free | 1 |
| Mango Shoals | 25 | Drift 140 | 3 |
| Iris Strait | 100 | Current 650 | 8 |
| Glacier Sound | 300 | Tempest 2600 | 21 |
| Midnight Rift | 750 | Zenith 8900 | 55 |

Rarity indices 1–7 are Common, Uncommon, Rare, Legendary, Mythic, Secret and Eternal. The water factor multiplies the rarity factor [1,2,4,9,20,55,150]. Multiply by 30 for Cash/min or 75 for sale, then multiply by size and mutation factors and round half up. Tame Aura equals water threshold plus [0,0,5,15,35,105,250] plus size and mutation bonuses. Aura is checked, never spent. A win below threshold still creates a draft.

After the tutorial, roll an integer 1–10000. For rod index r from 1–5 the first matching upper threshold wins in descending rarity order: 4+2r, 27+7r, 100+50r, 550+110r, 1700+210r, 4300+250r, 10000. The power meter rises in 1.14 seconds and mirrors back. Each additional shelf passes if a 1–1000 roll is at most 520+4.25×power, up to the selected rod and Aura cap. Uncharged default power is 50. The tutorial guarantees the Gulping Void.

| Modifier | Probability | Cash factor | Extra Aura | Visual scale |
|---|---:|---:|---:|---:|
| Plain | 82% | 1 | 0 | — |
| Glacier | 3.6% | 1.6 | 35 | — |
| Magma | 3.6% | 1.9 | 55 | — |
| Venom | 3.6% | 2.25 | 75 | — |
| Astral | 3.6% | 2.7 | 110 | — |
| Solar | 3.6% | 3.25 | 160 | — |
| Standard | 78% | 1 | 0 | 1 |
| Giant | 18% | 1.35 | 25 | 1.24 |
| Colossal | 4% | 1.85 | 70 | 1.51 |

Size and mutation are independent. Angler costs 90 for +0.17 reel width. Hunter costs 100 for +1 HP. Creator costs 135 for ×1.5 audience. Prism costs 180 for +35 first-species viewers. Shell costs 300 for +1 HP. SUNBELL gives 75 once.

Base player HP is 3. Foe HP is 1 + ceil(tier/2) + 1 if mutated, tutorial 1. Reel width is 0.32+0.04r plus Angler, tutorial 0.68. Tolerance adds 0.045 each side. Reel timeout 16 seconds, retry 0.5. Fight begins after 2.25 seconds. Dodge window is 0.85+0.08×(5−tier), tutorial 1.55. Attack intervals are puff 2.85, ray 2.42, leviathan 2.10, crab 2.60, squid 2.48 and shark 2.26 seconds plus 0.046×(ID mod 5). Throw 1.94 seconds, each level 0.86, reveal 1.26 or Secret 4.5 or Eternal 6.3, plus 1.34 mutated and 0.76 enlarged. Victory lasts 2.4 seconds.

## TideFeed and planned AbyssGram

Aura delta = likes + 5×new followers − dislikes. Views and comments award zero. For tier t, like chance is (18+10t)%, follow conditional on liking is (12+7t)%, comment chance is (6+4t)% and dislike chance is 6%. Base audience = 20 + min(100,floor(sqrt(followers))). Add Prism if eligible then apply Creator, rounding down. Promotion costs 45 for 40 viewers before Creator. FINO sponsorship unlocks at 25 followers and pays 80. Keep 12 comments per post and show up to four public highlights per other connected player. All engagement is fictional. AbyssGram is pending.

## Verification and priorities

1. Inspect the local place and preserve its layout and save IDs. Verify assets, lighting and permissions in Studio. Studio defaults to temporary server memory. Save uses ReelAura_Test_1 or ReelAura_Live_1, 150-second leases and approximately 45-second autosaves.
2. Wire the four new rigs into Atlas, Motion, pools and equipment. Implement the requested four advanced mutations, 3–4× scaling, PERFECT cast, Aura clash and payout. Current full power still has a miss chance.
3. Complete ocean animation, fade-out notifications, glossy HUD, AbyssGram and depth UI. Keep the five existing water IDs compatible.
4. Use the V6 offline tests as a baseline and adapt them for V7. Run Studio desktop, device emulation and two-client checks, then test persistence in a separate test store. Never publish without explicit authorization.
