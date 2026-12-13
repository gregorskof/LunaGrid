# LunaGrid source preview — validation status

This package is intended for private Windows testing only. It is not a production-ready or legally certified release.

## Implemented in source

- Independent LunaGrid product branding, blue accent tokens and original app icon variants. Protected ArtCraft graphic assets removed; factual credits retained in README, About and NOTICE.
- English retained; Slovenian (`sl`, `Slovenščina`) registered in the existing language picker and locale handling. 1511 Slovenian catalog entries, including the known upstream translated interface keys, new AI controls and additional formerly hard-coded labels. All placeholder sets checked. Untranslated raw/dynamic strings, separate function-help descriptions, some framework/native menus and error messages may still show English. Formula syntax remains canonical English. Complete human localization and visual QA are outstanding.
- Desktop-native right-hand AI panel: OpenAI, Anthropic, Gemini, OpenAI-compatible HTTPS endpoints, Ollama loopback. Static command knowledge and user-opted-in bounded workbook snapshot (500 cells/32 KB). Explicit preview before each send; history sharing off by default; bounded workbook command proposals, individually approved and checked against the original workbook/sheet/revision. Credentials held only in process memory, no app-level persistence, no key on command line; not an OS credential vault or guarantee against memory dumps. Requests go directly to selected provider. No new Rust dependencies.
- Per-user Windows source build/install script (bilingual); existing WiX source rebranded with fresh upgrade/component identifiers but untested. Original active upstream workflows archived; no repo or website changes made. Mac/Linux source retained but native packaging and web assistant not tested.

## Checks actually performed

- Opened uploaded archive and inspected source, license/brand terms and Cargo workspace.
- Byte-for-byte preservation of LICENSE-MIT, LICENSE-APACHE, NOTICE, original brand terms, root Cargo.toml and Cargo.lock.
- Verified all eight protected graphic files were removed and no output file matches their original byte hashes. This is not a perceptual trademark scan of all historical screenshots.
- Verified 1511 Slovenian catalog keys are unique and placeholder names match their translations.
- Parsed WiX XML and policy JSON; verified generated icon file formats.
- Compared source against original archive and added change notices and manifest.

## Not performed / release blockers

No Cargo/Rust compiler or Windows/PowerShell execution environment was available; Rust downloads were blocked by network/DNS. Thus compilation, runtime tests, MSI checks, provider API tests, accessibility, complete Slovenian visual QA, and dependency license verification were **not run**. Some upstream tests/automation may need updating for fork identity and disabled upstream services. The original developer fallback builds locally. The new graphical installer is built on a separate Windows build host or GitHub Actions runner and emits a dependency manifest review. Do not publicly distribute binaries or push to production before resolving these checks.

Before release: build and run `cargo test -p gridcraft-ui-egui`, `cargo test -p gridcraft`, `cargo xtask assets`, `cargo xtask i18n-report`, and review the upstream gate changes needed for a fork. Verify API transport with test endpoints and no real sensitive data. Test XLSX open/save, formulas, charts, dark/light modes, Slovenian text, AI panel and install/uninstall. Audit all Cargo metadata and embedded assets. Retain licensing notices with every distributed binary.

## Graphical installer revision

The source package now contains a bilingual NSIS graphical setup definition and a manually triggered Windows build workflow. Both app languages are always compiled in, independently of setup UI language. No Rust installation is needed on the end-user PC once compiled. The new workflow and NSIS setup have not been executed here; no EXE is included. No push or publication has occurred. The previous CMD installer is retained only as a developer fallback under packaging/lunagrid.

## Action-enabled preview update

- Compact chat layout and collapsible provider settings, light/dark glass-inspired controls and short ribbon hover transitions (View > Animations). New UI keys translated into Slovenian.
- Command execution is intentionally allowlisted, bounded, and reviewed per step; no arbitrary commands, file access, or scripts. A changed workbook target invalidates pending actions. Test the behavior with a disposable workbook before relying on it.
- Windows PowerShell 5.1 installer encoding corrected and obsolete import removed, based on the successful earlier Windows build. New code has not been compiled or run in the current environment.

## Chat persistence and attachment preview

- Includes the Rust E0382 borrowing fix confirmed from the preceding Windows build. New changes have not been compiled or run here.
- Windows DPAPI via built-in Windows PowerShell, no plaintext fallback; chat history is local and automatically saved, connection saved on request. Deletion is local, not provider-side. Single-window use recommended; concurrent windows may overwrite history.
- Attachments: three per request, max 8 MB each, bounded to 48 KB text/cell JSON or 1,000 cells. No PDF, DOCX or image support. Review before sending, approve each proposed workbook action.
- Markdown subset: headings, emphasis, inline/fenced code, bullets and separators; not full CommonMark.
- Added sheet-tab, toast and chat transitions; animation toggle respected. Test at different window sizes.
- Final dependency audit, Windows compile/runtime and privacy validation remain release blockers.

## V4 visual test update

The application UI and restored icon have changed; dependency versions, data handling, existing commands, credentials and chat storage are unchanged. Windows compilation and visual regression testing remain required. V3 dependency evidence is retained in `legal/v3-dependency-supplement/`; it is not an exhaustive audit. Build-Setup now copies those files into the new installer.

## Final Windows release candidate

The existing V4 application was reported working by the operator. This overlay explicitly embeds the legacy favicon in the Windows executable, window and shortcut, stages only the compiled app, icon and legal documents, and removes the account-local encrypted connection on explicit uninstall. In-place upgrades and chat history are preserved. No dependencies or lock changes. The final overlay is not yet compiled or Windows-tested here; the earlier V3 supplemental audit is retained but not an exhaustive audit. Test clean-account install, update and uninstall before publishing the unsigned setup.
