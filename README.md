# Schedule I modpack - matching config

Installs the host's MelonLoader config (`MelonPreferences.cfg`, `ScheduleUnderground.cfg`) so everyone on the collection has the same settings.

Install the collection in Vortex and launch the game once first. Then close the game and run in PowerShell:

```powershell
irm https://raw.githubusercontent.com/AngusBangus/schedule1-modpack-config/main/S1-Config.ps1 | iex
```

Your old files are backed up as `.bak-<time>` in `UserData` before anything is written.
