# LunaGrid — graphical Windows installer / grafična namestitev

**This ZIP contains source and a setup build recipe, not a compiled installer.** The app requires no Rust or C++ tools on the end-user machine once built. Windows 10/11 x64 is the first target. The build, installer, provider connections and complete localization remain untested. Do not publicly distribute the preview before the license and runtime review is complete.

## Build once, install without Rust

Use a separate private GitHub test repository, not the existing LunaGrid production repository. The archive's `.github/workflows/lunagrid-windows-preview.yml` is manual-only and has no publishing or signing step. GitHub Actions usage may consume account minutes. Upload all extracted source files including hidden `.github` and `.cargo` folders; ensure the workflow exists on the default branch. In the repository's Actions tab, select **LunaGrid Windows test installer**, then **Run workflow**. If the run succeeds, download **LunaGrid-Windows-x64-test-installer** from its Artifacts section. Extract the artifact and open `LunaGrid-Setup.exe`. The artifact also includes a SHA-256 checksum and dependency notice review. No Rust installation on your PC is required for this route. The setup is unsigned; verify its origin and checksum before running it. Do not disable system security protections.

The graphical wizard includes English and Slovenian, destination selection, install progress, Start menu shortcuts, an uninstall entry and optional launch. It installs per-user, without administrative permissions. Setup language does not determine or restrict application languages. Both English and Slovenian (and retained upstream languages) are built into the same executable.

In LunaGrid, select **File → Options → General → Interface language** or **View → Interface language**. Choose English or Slovenščina. The interface preference is saved; no reinstall is needed. Some untranslated strings/function help remain English. Formula syntax stays canonical English.

AI is opt-in. Keys remain in process memory unless the user chooses Save connection securely (Windows CurrentUser DPAPI). The new uninstaller removes the saved connection but retains chats. In-place upgrades preserve connections. Review the exact data to be shared before sending to a selected provider. System curl.exe is needed for AI requests. API provider costs are separate. Do not share confidential information during preview testing. See `RELEASE-STATUS.md` for outstanding checks.

## Slovenščina

ZIP vsebuje izvorno kodo in navodila za izdelavo namestitvenega programa, ne pa že prevedene izvršne datoteke. Za uporabo že prevedenega programa Rust ni potreben. Za izdelavo lahko uporabiš ločen zasebni repozitorij na GitHubu, ne produkcijskega. Naloži izvorno kodo vključno s skritimi mapami `.github` in `.cargo`. V zavihku Actions izberi **LunaGrid Windows test installer** in **Run workflow**. Če gradnja uspe, prenesi artefakt **LunaGrid-Windows-x64-test-installer**, razširi ga in zaženi `LunaGrid-Setup.exe`. Namestitveni program ni digitalno podpisan. Pred zagonom preveri izvor in kontrolno vsoto SHA-256.

Grafični čarovnik vsebuje angleščino in slovenščino. Oba jezika programa se namestita skupaj. Jezik v programu spremeniš v **Datoteka → Možnosti → Splošno → Jezik vmesnika** ali **Pogled → Jezik vmesnika**. Ponovna namestitev ni potrebna. Nekatera besedila in pomoč za funkcije ostajajo v angleščini. Pomočnik UI zahteva potrditev pošiljanja podatkov; ključ API ostane v pomnilniku, razen če uporabnik izbere varno shranjevanje povezave v sistemu Windows. Nova odstranitev programa izbriše shranjeno povezavo, zgodovino klepetov pa ohrani. Pred javno objavo je treba preveriti delovanje in licence odvisnosti.

## Developer fallback (not an end-user installer)

On a Windows build machine only: install Rust 1.95.0 with MSVC, Visual Studio C++ Build Tools, Windows SDK, Git and NSIS, then run `packaging/lunagrid/Build-Setup.ps1` from PowerShell. A successful build writes `target/lunagrid-setup/LunaGrid-Setup.exe`. The old `packaging/lunagrid/Build-Preview.ps1` remains a source-build fallback. Neither is required on a consumer PC. Existing historical WiX and upstream packaging workflows are not used by the new installer. macOS/Linux builds are still unverified.

## Rebuilding the action-enabled update on an existing Windows build machine

Close LunaGrid. Extract the full archive over the existing source folder (or use the matching small source overlay). Keep `target/lunagrid-build` so Cargo can reuse previously compiled dependencies. From the project folder run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\packaging\lunagrid\Build-Setup.ps1 -OutputDirectory .\target\lunagrid-setup-actions
```

A successful run produces `target/lunagrid-setup-actions/LunaGrid-Setup.exe`. Use a new output directory if retrying a failed staging attempt, or remove only that failed setup directory. Do not remove the Cargo cache. The existing installer can upgrade the previous per-user installation. Close all running app windows first. Test on a disposable workbook. The assistant presents a separate review for each proposed action; external API requests still require their own explicit preview and confirmation.

## Final release candidate

Apply the final overlay to the working V4 source directory and follow `FINAL-RELEASE-INSTRUCTIONS.txt`. Retain the Cargo cache and use a fresh installer output directory.
