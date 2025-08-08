# Stuntman Mini-Game (Easy Learning Curve)

A lightweight Roblox game where you play as a stuntman who can roll, vault, and bounce off trampolines to earn points. The learning curve is intentionally simple and forgiving.

## What you get
- Server creates a tiny stunt course (ramp, vault box, trampoline)
- Leaderstats with Score
- Simple antispam for points
- Local controls:
  - R: Roll (small speed burst + points)
  - V: Vault (near vault obstacles)
- HUD: live score, contextual vault prompt, quick tutorial overlay

## How to install in Roblox Studio (3–5 minutes)
1. Open Roblox Studio and create a new "Baseplate" place.
2. In the Explorer:
   - Right-click `ServerScriptService` → Insert Object → `Script`.
   - Rename it to `StuntServer`.
   - Open `/workspace/roblox-stuntman/StuntServer.server.lua` from this folder and copy all contents into that Script.
3. In the Explorer:
   - Expand `StarterPlayer` → `StarterPlayerScripts`.
   - Right-click `StarterPlayerScripts` → Insert Object → `LocalScript`.
   - Rename it to `StuntClient`.
   - Open `/workspace/roblox-stuntman/StuntClient.local.lua` and copy all contents into that LocalScript.
4. Press Play (▶). You should see:
   - A small course with a ramp, a vaultable box, and a green trampoline.
   - A tutorial overlay and score in the top-left.
   - "Press V to vault" prompt appears near the box; R performs a roll.

## Controls
- R: Roll (grounded). Short speed boost and camera FOV bump.
- V: Vault (while facing a vault obstacle within ~6 studs).
- Jump onto the green trampoline to auto-bounce and earn points.

## Notes
- The server script builds a simple map automatically if it doesn’t already exist.
- Points are awarded server-side with simple cooldowns to discourage spam.
- No custom animation assets are required; movement is physics-based for simplicity.

## Customize
- In `StuntServer.server.lua`:
  - Tweak points in `AWARD_POINTS`.
  - Change course layout in `buildCourse()`.
- In `StuntClient.local.lua`:
  - Adjust cooldowns/FOV/speed boost.
  - Change vault detection distance.

## Uninstall
- Delete the `StuntServer` Script from `ServerScriptService` and `StuntClient` from `StarterPlayerScripts`.
- Remove the `StuntCourse` Folder from `Workspace` and `StuntRemotes` Folder from `ReplicatedStorage` if present.