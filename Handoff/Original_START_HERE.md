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
