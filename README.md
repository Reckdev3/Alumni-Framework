# Alumni Framework

**0.1.0 alpha · Roblox Studio · Luau · MIT**

Build a short multiplayer time trial from reusable modules. The demo creates a raised track, three checkpoint gates and an orange grapple anchor. No paid assets or external packages are required in Studio.

## Play the demo

1. Open a fresh baseplate. In Explorer, right-click ReplicatedStorage and use Insert from File to load AlumniKit.rbxmx. Ensure AlumniKit sits directly inside ReplicatedStorage.
2. Move RaceServer into ServerScriptService. Move RaceClient into StarterPlayer → StarterPlayerScripts. Keep Alumni and its children inside AlumniKit.
3. Press Play. Wait for the countdown and run forward through the mint gates. Hold Left Shift to sprint, press Q to dash or C to slide. Aim at the orange block and press E to grapple. Release Shift to recover stamina.

Heats take up to eight players from the same server and last up to 35 seconds. The result appears for four seconds. To use only the modules, omit both demo scripts.

## Customize the race

~~~lua
local A = require(game.ReplicatedStorage.AlumniKit.Alumni)
A.Movement.actions.Slide.speed = 50
local race = A.Core.race(3, 2, workspace:GetServerTimeNow())
-- Call from a validated server checkpoint handler
if A.Core.pass(race, 1, workspace:GetServerTimeNow()) then
    print(race.lap, race.nextGate)
end
~~~

| Module | Usage |
| --- | --- |
| Core | Create one runner(now) per player. Call tick(state, now, sprinting) regularly. spend(state, key, now, cooldown, cost) debits energy only when ready. race(gates, laps, start) expects at least two gates. pass accepts sequential gates and sets time on finish. |
| Movement | Server use(Core, state, actionName, humanoid, root, now) checks energy and locks overlapping actions. Tune speed in studs per second, duration, delay and cost in actions. Slide applies a grounded forward burst. |
| Abilities | grapple(Core, Movement, state, root, target, now) requires an unobstructed BasePart tagged AlumniAnchor from 6 to 85 studs away. |
| Rounds | take(queue, minimum, maximum) removes a group in arrival order. results(racesByPlayer) ranks finishers by time. |
| Camera | Client fov(degrees, seconds), shake(studs, seconds) with default camera, and shot(goalCFrame, seconds). Run shots one at a time. |
| Animation | Animation.bank(humanoid, mappings) expects R6 and R15 subtables mapping names to your animation IDs. Call bank.play(name, fadeSeconds, priority) and bank.destroy() on cleanup. |
| Records | On the server call require(game.ReplicatedStorage.AlumniKit.Alumni.Records)("course1"). The returned load(userId) and save(userId, seconds) functions return success and value or error. Only faster times replace existing records. Use a test universe. Persistence is opt-in and the demo never writes data. |

## Blender

Save your scene, select meshes and run tools/export.py from Blender's Text Editor. It writes Alumni.glb next to the blend file with modifiers applied on export. Rename the output before exporting again. Intended for static assets.

## Testing and limits

Run python -m pip install lupa then python tests/check.py for Lua syntax and game logic. Run python tools/build.py to regenerate the model. Studio integration is unverified. Use Server & Clients with two clients to check countdown sync, skipped gates, repeat touches, cooldowns, departure mid-round and requeue. Check Output on both clients and the server.

Desktop controls only. The demo controls WalkSpeed and FOV. No cross-server queue, bundled animations, anti-cheat or general player inventory. Validate movement independently before awarding prizes. Test data failures and add retry handling before enabling production saves.
