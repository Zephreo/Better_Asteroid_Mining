# Better Asteroid Mining

This Factorio 2.1 fork is based on Mylon's MIT-licensed Better Asteroid Mining
1.0.8. [Original mod](https://mods.factorio.com/mod/Better_Asteroid_Mining)

It makes eligible solid ore patches infinite on Space Exploration space
surfaces, including asteroid belts. It converts existing space patches on
load and new patches as their chunks generate. Planetary patches keep their
normal depletion behavior.

Requires Factorio 2.1 and Space Exploration 0.7.59 or later. Space Exploration
0.7 runs with Space Age disabled.

To remove the fork, first turn off **Mod is enabled** in its startup settings.
Load and save the game with the fork still installed so it can restore the
finite ore patches.

## Releases

`info.json` defines the Mod Portal ID, title, version, and homepage. `release.json`
defines what goes into the ZIP and the listing's category, license, description, and
tags. The workflow and ZIP builder read these files from this repository.

Build a ZIP from the repository root with PowerShell 7.

~~~powershell
./scripts/Build-Mod.ps1
~~~

On GitHub, open **Actions → Build or publish Factorio mod → Run workflow**.

- **build** creates a downloadable ZIP under **Artifacts**.
- **publish-new** creates the Mod Portal listing and sets its metadata.
- **upload-release** uploads a new version. Bump the version in `info.json`
  and update `changelog.txt` first.

Set the `FACTORIO_API_KEY` repository secret to a key from your Factorio profile.
Initial publication uses **ModPortal: Publish Mods** and **ModPortal: Edit Mods**.
Later releases use **ModPortal: Upload Mods**. [Factorio profile](https://factorio.com/profile)
