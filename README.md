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

The release ID is `zephreo_better_asteroid_mining`. Build a ZIP with
PowerShell 7 from the repository root.

~~~powershell
./scripts/Build-Mod.ps1
~~~

In **Actions → Build or publish Factorio mod**, choose `build` for a
downloadable ZIP, `publish-new` for the first Mod Portal listing and its Mining tag, or
`upload-release` for an update. The upload operations use the
`FACTORIO_API_KEY` repository secret. Enable **ModPortal: Publish Mods**
and **ModPortal: Edit Mods** for the first listing. Later releases use
**ModPortal: Upload Mods**.
[Factorio profile](https://factorio.com/profile)
