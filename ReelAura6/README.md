# Reel Aura 6

Open **ReelAura.rbxl** in Roblox Studio and press Play. **ReelAura.rbxlx** is the same place in XML. Both include the updated island, 35 editable monsters interpreted from both supplied catalogues and all game code. **HarbourKit.rbxm** and **Creatures.rbxm** are optional, separate libraries. The game already contains the assets.

## The Abyssal Nightmares

**Catalogue.rbxl** opens a script-free 3D display of every model in Studio. View it from the front in Edit mode. The five rows represent waters. Creature IDs refer to the numbers on the two reference sheets. The first row lives in Sunbell Bay and the last in Midnight Rift. Columns run from Common to Eternal. The 35 designs are native 3D interpretations of the illustrated reference. No original meshes or painted textures were supplied. **FieldGuide.png** shows the lineup. **Species.csv** lists names, traits, attacks, Aura, rods, payouts and income.

**Creatures.rbxm** inserts all 35 models as a spaced grid. Each model is independently editable. In the game, edit the matching template under **ReplicatedStorage → Creatures**. Keep its invisible Pivot and the Species, Bite and Hinge model attributes intact. The Motion attribute on a part assigns it to a moving group. The game animates the groups locally in the tank, the fight and the TideFeed replay. The standalone models keep the rig data and include no scripts. In the generation source, edit art/Bestiary.luau and art/Horrors.luau for the body layouts, art/Hide.luau for surface detail and art/Anatomy.luau for shared features such as the articulated jaw.

The creatures have different geometry and named attacks. Six families control timing. For example, The Gulping Void inflates before lunging, The Weeping Siren sweeps sideways, and the Skeletal Leviathan breaches in segments. The spiral teeth rotate around the mouth on the Devourer Worm. Skeletons, eyes, tentacles, shell plates, horns and lures are built out of editable parts. Small bright details use Neon. The Phantom and The Drifting Hangman have translucent parts.

The 25 original species keep their IDs. They now rank within each water by threatening silhouette, anatomy and detail. Existing catches will use their current rank and prices. The ten new species form the two highest ranks. **Atlas.pool** is the editable lookup. The art uses shaped parts, modeled ridges, scales, markings and Roblox materials. The illustrated reference sheets were not used as flat sprites.

| Water | Secret | Eternal |
| --- | --- | --- |
| Sunbell Bay | 26 · Drowned Pilgrim, claw tracks | 34 · Bleeding Angler, blood moon |
| Mango Shoals | 30 · Iron Maiden, chain drop | 29 · Broodmother, burst of hatchlings |
| Iris Strait | 28 · String of Souls, rising trails | 31 · Reaping Shadow, rotating scythes |
| Glacier Sound | 32 · False Reef, rising rock | 27 · Chasm Serpent, spiral breach |
| Midnight Rift | 33 · Void Goliath, curtain of teeth | 35 · Abyssal Deceiver, double vortex |

**Aquarium.rbxm** and **Tower.rbxm** are static, editable examples of the single-floor and four-floor displays in the pictures. Import either into a blank Studio project to inspect the owner sign, glass, waterlines, staircases, occupants and income plates. The game creates working player plots and fills them from saves. Leave the sample models out of the running game.

## See the cutscene immediately

Open **CameraTest.rbxl** in Studio. Press Play and tap **Cast** or press F on the starting ring. The camera follows the avatar’s arm, tracks the hook and dives to Midnight Rift. This separate local test gives you 2,450 Aura and a Zenith rod. With default in-memory Studio saves the first cast gives a Colossal Astral Abyssal Deceiver. **Leave** and cast again to advance through the sequence. Later casts take two presses. The order is 35, 26, 34, 30, 29, 28, 31, 32, 27, 33, then back to 35. This test override is confined to CameraTest.rbxl with in-memory Studio profiles. The normal place starts at Sunbell Bay with a Reed rod and The Gulping Void.

Press **E** in the mint reel window, then **Q** when Dodge lights up and **E** in the following strike window. The mutated Deceiver takes six successful hits. The same buttons work on touch. **Leave** cancels an encounter. The victory shot lasts 2.4 seconds and **Continue**, E or Space advances directly to the catch. A release opens the draft instead. If a test player falls off the starting ring, travel back via Fish and select Full cast.

## Wall finishes and camera

- The two supplied clips inspired the quick depth transitions, windup, pursuit and reveal timing. The island, reef sets, shot staging and user interface are original to Reel Aura.
- The reef uses checkerboard panels with alternating, raised tiles. Native Plastic parts have Roblox stud surfaces on the exposed faces. Tile relief works independently of texture downloads. The renderer controls how far away the fine stud pattern remains visible. Wood, brick, metal, sandstone, fabric and slate use the Roblox material library.
- In Studio, expand **Workspace → Harbour → Jetty1 → Reef pass** to edit the walls, coral ledges and waterfall. The check colours are on Ground and Check parts. **ServerStorage → Deck1** and **Deck2** supply the aquarium layouts. Changes to starting galleries also need to be applied to Workspace.Harbour.Plots or regenerated with the build script.
- **ReplicatedStorage → Trench** holds the Sunshaft entry, five Level models and five Garden floors. Each Level has a central pivot, two side walls and a rear face, 24 studs from top to bottom. During the shot only the local player gets a copy of the route down to their target. The corresponding Garden closes the final level. After reeling the client removes the canyon, then keeps the camera at the surface for the fight.
- **ReplicatedStorage → Dive** controls the poses, camera positions, field of view, focus, travelling lure, bubbles, silhouette, breach, splashes and victory orbit. **Atlas** shares shot lengths with the server so the reel timer starts after the reveal. The result screen reads the server's actual catch and tame decision.
- Studio camera settings, graphics level and device can change the lighting, focus and fine details. No uploads are needed for the checker patterns.

## Art and templates

The new harbour uses 20 distinct Roblox MeshPart IDs adapted from official Creator Hub examples. The merchant, counter lamps and treasure chests use Roblox-hosted mesh geometry, so allow Studio to load those assets from Roblox. The blocky trees also use a Roblox template. The creatures, buildings, palm trees, boats and other original scenery use native geometry. See [credits and sources](templates/CREDITS.md) for links and changes. All template scripts were discarded.

- Each dock has its own 3D mascot. Use a chest by a **Rods** sign to open Gear. The captain sells your catches at the central Fish Exchange.
- Unowned plots show four public specimens. The edit-mode display is in each plot's StudioExhibit folder. The server removes those previews and uses client-rendered specimens during Play. When a player joins, their own saved inventory replaces the public exhibit at their plot. Only player catches earn Cash.
- **Your Base** marks your plot. The green **Floors +** kiosk is by the stairs. The Hall of Fame has live leaderboards and shortcuts to the two rankings.
- The HUD uses six original 3D ViewportFrame icons, high-contrast type, and a separate Cash, income and Aura readout. The phone still opens over the game world.
- HarbourKit is for reuse in other Studio files. It contains the Exchange, deck and roof modules, stairs, a sample dock, boat, tackle stand, palm, trench sets and icon library. It excludes gameplay scripts and prompts.

## Capacity and fishing

The harbour has five bases, each with four street-facing tanks and four inside on every floor. Follow the central runner to the second row. Use the side stairs after buying a floor. The cap is four floors with 32 slots per player. New players begin with one floor and eight empty tanks. Each purchased floor adds a staircase and eight new slots. Pod numbers already occupied remain unchanged.

The first shot follows the rod in the player’s right hand. The camera tracks the lure underwater through numbered levels, then reveals the server-selected creature. The reel window begins after the reveal. The HUD compares your Aura with the tame requirement. If Aura is short, you can win a draft. Use Leave to cancel. The cast animation is local to the angler.

The tutorial catch is a single tap. From your second cast, press **Cast** to start a moving gauge and tap **Throw** near the green top. F performs both actions on desktop. The server measures elapsed time. Each additional shelf has a 52% to 94.5% chance of passing, depending on power. With all five levels unlocked, the chance of reaching level five ranges from 7.31% to 79.75%. **Target** caps the descent at that water. **Full cast** uses the full rod and Aura ceiling. Every water includes all seven rarities.

After the tutorial, a Reed rod gives 0.28% Secret and 0.06% Eternal on each cast. A Zenith rod gives 0.48% Secret and 0.14% Eternal. The rod affects rarity, depth ceiling and reeling. Power affects depth. The rank roll is independent of depth. These are initial design settings.

A separate mutation roll gives an 18% chance of one of five equally likely mutations. A size roll gives 78% standard, 18% Giant or 4% Colossal. Growth and mutation can combine. The Aura costs add, and the Cash multipliers multiply for sale value and pod earnings. A mutation adds one enemy hit point. Aura is checked on victory and is never spent. If your Aura falls short, the creature returns to the water and the draft is still available. The variant is retained in your inventory and draft, and on the outside of the pod.

| Modifier | Additional Aura | Cash multiplier |
| --- | ---: | ---: |
| Glacier | 35 | 1.60 |
| Magma | 55 | 1.90 |
| Venom | 75 | 2.25 |
| Astral | 110 | 2.70 |
| Solar | 160 | 3.25 |
| Giant | 25 | 1.35 |
| Colossal | 70 | 1.85 |

The encounter runs locally around the server clock. Each creature has a trajectory, timing and motion profile. Six timing families govern the 35 attacks. Arcs leave the mouth and converge on the player's board. Dodge moves the on-screen copy of the avatar. The player's real character stays on the dock. A successful strike sends a return arc and recoils the creature. Hits are timing-based server decisions. These are visual effects without physics damage to other players. Tanks use restrained growth and camera-distance animation budgets to fit the glass.

## Sound

**Score** sequences an original arrangement of Undertow from built-in Roblox sound paths. It changes tempo for the harbour, cast and fight, with timed accents for depth, growth, mutation and impact. Toggle the music below the right-side shortcuts. **Music/Undertow.wav** and **Undertow.mp3** are a separately synthesized stereo mix timed for the preview. The full track is included locally. The Studio place plays the live sequencer. Its timbre and balance will differ. No audio IDs were uploaded. The video contains no audio ripped from the references.

## First trip

1. Tap **First catch** or press F, then **Cast** at Sunbell Bay. Tap **Reel** or press E inside the mint band. Dodge the swell with Q, then strike with E when the strike button lights up. Each recovery allows one strike. All three actions have touch buttons.
2. Place The Gulping Void in a pod for $30 per minute. Tap **Post** on the draft. Phone or P opens Drift, the in-game phone. The bottom bar goes home and × closes it. Swipe vertically, scroll or use the arrows in TideFeed.
3. Choose **Base** to travel home. Close the phone to inspect the aquarium. After two minutes of displayed income, spend $60 on floor two. The upgrade leaves existing pod assignments intact. **Pods** lets you swap occupants or put a catch back in storage.
4. Choose **Sell** to visit the Fish Exchange. Inspect the payout, confirm the sale, and verify the pod stops earning. Legendary and higher sales need an additional confirmation. The replay stays.
5. Use **Gear** to buy a rod and **Fish** to select a deeper dock. Each water has seven tiers. Even a win below the tame threshold produces a draft. The first two tiers in Sunbell Bay are available even if dislikes take Aura below zero.

## Studio and saves

Studio defaults to an in-memory profile per account on one running server. Stopping Play clears that server. This keeps an unpublished local place playable without API access. The live branch uses DataStoreService, a per-account lease, periodic saves and leave/shutdown saves. Studio can exercise a separate test namespace via the **UseTestStore** attribute of ServerScriptService.Save if a configured test experience with DataStore access is available. Never use production data for this check. No experience was published or connected here.

## Design settings

- Five plots support five simultaneous players. The server enforces the five-plot limit. Roblox matchmaking capacity is an experience setting. Set it to five if deploying later to avoid sending a sixth player into a full harbour. The next floor costs $60, then triples each time. Income accrues while connected.
- Each player retains 120 catches including displayed ones. The most recent 120 reels and drafts are saved together. Old clips roll off when a win exceeds the limit. Channel totals persist. The public feed includes up to four recent posts per other connected player. Leaderboards compare lifetime likes and followers among players in this server.
- Replays are staged animations of the caught species in a ViewportFrame. They do not record player footage or exact input timing. Comments are fictional, and each post retains up to 12. A follower adds 5 Aura, a like adds 1 and a dislike subtracts 1. A paid boost buys an audience, with no minimum engagement. FINO offers $80 per sponsored post at 25 followers.
- The launch code **SUNBELL** awards $75 once per account in the active save store. Replace or add codes in ServerScriptService.Codes before distributing them. No Discord integration or outgoing posts are involved.

## Edit and rebuild

| Studio location | Source | Purpose |
| --- | --- | --- |
| Workspace.Harbour | art/Island, art/Harbour, art/Boardwalk, art/StudioKit, art/Coast and art/Tiles | Promenade, five docks, exchange and starting plots |
| ServerStorage | art/Harbour, art/Island | Deck templates, stairs and movable roof |
| ReplicatedStorage.Trench | art/Trench, art/Tiles | Five reusable 3D underwater environments and the entry area |
| ReplicatedStorage.Creatures and Rods | art/Bestiary, art/Horrors, art/Hide, art/Anatomy, art/Sculpt, art/Rods | Native anchored parts, wedge surfaces, SpecialMesh spheres, model pivots and motion attributes |
| ReplicatedStorage | src/Atlas, Motion, Dive, Score, Kit, Phone and art/Icons | Economy, species, animation, cutscene and phone UI |
| ServerScriptService | src/Harbour.server, Rules, Save, Codes | Player sessions, purchases, fights, posting and persistence |
| StarterPlayer.StarterPlayerScripts | src/Play.client | HUD, camera, fishing, inputs and aquarium animation |

Edit the place directly in Studio or use the source generator. The generator writes fresh place files, so keep Studio edits in a separate copy. From this folder run `lune run build` with Lune 0.11.2. Run `sh test.sh` to rebuild, execute the checks and create the independent CameraTest.rbxl. To rebuild the test place alone after the main build, run `lune run camera-test`. CHECKS.txt records the local run. Use `lune run home-view models` if you want to rebuild just the populated sample models after the main game. The optional field guide uses Blender 4.3, Open Sans, Pillow and NumPy on Linux. Run these commands after the build.

```sh
lune run gallery
blender -b -t 3 -P art/render.py -- /tmp/fish.json /tmp/grid2.png 3360 1745 0 0 -100 0 0 0 77
python art/roster.py
```

## Verification boundary

The Linux build used Lune to compile the scripts, serialize and reopen both place formats, execute the rules and sample native model poses. Tests emulate remotes, inputs, time, service calls, players, UI dimensions and storage. The harness also checks the shoulder transform, camera, depth stages, early input rejection, reveal text, local pod loading, all 32 assignments, four floors and five simultaneous simulated player sessions. The model numbers in CHECKS.txt are maximum sampled X, Y and Z extents from the tank anchor, in studs. Studio and the Roblox client were unavailable. No real Studio play sessions, live DataStore tests or physical-device tests were run.

**Previews** contains offline visual checks. Base.png shows a furnished one-floor example with the label ‘Your Aquarium’. At runtime each player starts with empty tanks and their own sign. Cast.mp4 shows a simulated Colossal Astral Abyssal Deceiver encounter with virtual inputs. The 590 frames at 18 fps use client camera and part transforms. The stand-in avatar, button drawings, typography, lighting, materials and water approximate Roblox rendering. Reel.png and Fight.png are frames from that video. Reveals.jpg shows a sampled frame from each exceptional reveal, with simplified captions. Phone.png uses the recorded GUI layout with example stats, substitute fonts and a rendered model. These images are independent of gameplay. Minor caption wording can vary between the previews and the final place.

### Remaining Studio checks

- On both R6 and R15 avatars inspect hand contact and rod direction from casting through splash. Check that the hook passes every rolled layer, that the correct name, rarity and Aura appear before reeling and that cancelling restores control. Repeat on a lower target and on a high-latency connection. Verify audio availability, key changes, volume and mute in Studio.
- Open each place format. Check the merchant, lamp, chest and HUD meshes after loading. Make sure the gallery clears on claim, returns on departure and never credits a player. In desktop Play, check Output for errors and complete the first trip. Check camera restoration, the sign and waterline, stair traversal, swaps, market prices and both confirmation steps.
- Repeat with the device emulator and a physical touch device. Check safe areas, joystick overlap, text fit, tapping, swiping, and fight timing with latency. The local layout checks use 1440×900, 390×844, 844×390 and 320×568 without Roblox rendering.
- Start a two-client Studio server. Fill a pod on each account. Walk B through A’s plot and try the upgrade prompt. Check that B's pod changes and sale affect only B. Check both signs, NPC-only public reels, draft privacy, rankings and plot reset after departure.
- With a separate persistent test store, leave and rejoin once after buying floor two and again after selling. Verify balances, Aura, pod assignments, redeemed code, saved posts, and that the sold catch stays gone. Also test all five players with 32 populated pods apiece for frame rate and memory. The server holds the occupant anchors. Clients clone nearby creature models and animate them locally.

## Optional preview rebuild

To regenerate the plot pictures, use the following commands after the build. The Linux Blender inspection script reads the 20 original mesh payloads by numeric ID as `/tmp/studiomesh/ID.mesh`. If needed, obtain them from Roblox's asset service using the IDs in templates/MeshIds.txt. Place generation and the test suite do not require this cache. The output files are written to /tmp.

```sh
lune run home-view
blender -b -t 2 -P art/base.py -- 10 1550 reelhome
blender -b -t 3 -P art/base.py -- 12 1310 reeltower
```


The optional camera review tool runs on Linux with an EGL renderer, Python, ModernGL, NumPy, Pillow, Open Sans ExtraBold and FFmpeg. Run these commands after building the main place. They export temporary JSON under /tmp and write Previews/Cast.mp4. The renderer approximates the interface using the recorded text. The preview harness deliberately selects the Abyssal Deceiver and supplies all timing inputs.

```sh
lune run exhibit
lune run tests/phone movie
python art/screen.py
python Music/undertow.py
ffmpeg -i Previews/Cast.mp4 -i Music/Undertow.wav -c:v copy -c:a aac -b:a 192k -movflags faststart Previews/Mixed.mp4
lune run tests/phone stars
RA_STARS=1 python art/screen.py
lune run tests/phone device
python art/device.py
```

The synthesized master uses SciPy. The phone review reads the field guide render from /tmp/grid2.png. The MP4 review script first exports a silent file and the FFmpeg step writes the mixed file.
