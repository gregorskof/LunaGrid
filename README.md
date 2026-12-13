<!-- Modified for LunaGrid by LunaGrid contributors, 2026. Original upstream notices retained; see NOTICE-LUNAGRID.txt. -->
# LunaGrid

![LunaGrid](assets/app-icon/gridcraft-1024.png)

Free, open-source spreadsheet by Zovanion, based on GridCraft by the ArtCraft Team and contributors. This is an independent fork, not affiliated with or endorsed by ArtCraft.

- Native Rust spreadsheet engine retained from GridCraft.
- Ice-blue LunaGrid interface, layered glass controls, animated panels, and restored original LunaGrid four-square icon.
- Optional right-hand AI assistant with bring-your-own API key; no Zovanion relay.
- English and a new Slovenian interface catalog covering the known upstream interface keys; unlocalized text and function help fall back to English.

## Windows graphical installer

End users run the compiled `LunaGrid-Setup.exe` and do not need Rust. Both languages are included in one binary; switch via File → Options → General → Interface language (or View → Interface language). The source package includes a manual GitHub Actions build workflow and bilingual NSIS installer definition, not the compiled EXE. See `INSTALL-WINDOWS.md` and `RELEASE-STATUS.md` for the private test build process and limits.

## AI privacy

AI is off until you open the panel and send a request. Keys are held in process memory unless the user chooses Save connection securely on Windows. The connection and chat history are then encrypted for the Windows user via DPAPI (chat history saves automatically; raw attachments are not retained, but replies may contain their contents). The Windows installer does not include that account-local storage. The new uninstaller removes the saved connection and its temporary file but leaves chat history and workbooks intact; in-place upgrades preserve the connection. Close all LunaGrid windows before uninstalling. Use one LunaGrid window for chat history to avoid concurrent changes. Remote endpoints require HTTPS; local HTTP is restricted to the documented loopback Ollama endpoint without a key. The panel discloses the endpoint and permits opt-in selection or bounded workbook context; no cell data is sent by default. The assistant can propose up to 12 bounded workbook actions per reply (cell values and formulas, formatting, tables, charts, sheets, sorting and filters). Each action requires a separate local approval and passes the existing engine command registry; stale workbook targets are rejected. File I/O, macros, arbitrary code and unlisted commands cannot be invoked by the AI. Attach files explicitly using the file picker (XLSX, XLS, XLSB, ODS, UTF-8 CSV, TSV, TXT, MD, JSON); attachments are bounded and included in the request review. The AI can propose transformed data for insertion through the same command bridge. PDF, DOCX and images are not supported.

Upstream: https://github.com/storytold/gridcraft. See `NOTICE`, `ATTRIBUTION.md`, `LICENSE-MIT` and `LICENSE-APACHE`.

## License and credits

LunaGrid is released under [MIT](LICENSE-MIT) OR [Apache-2.0](LICENSE-APACHE). Original software copyright (c) 2026 ArtCraft Team and the GridCraft contributors. New contributions copyright (c) 2026 LunaGrid contributors.

Original project: [GridCraft](https://github.com/storytold/gridcraft). Required upstream notices are preserved in [NOTICE](NOTICE); third-party assets and font terms remain in [ATTRIBUTION.md](ATTRIBUTION.md). Some dependencies embed fonts, and optional fonts may carry additional terms. The original ArtCraft brand license is retained as a legal reference; its eight protected graphic marks were removed.

See `RELEASE-STATUS.md` for the still-required dependency and binary compliance review.

## Slovenščina

LunaGrid je brezplačna odprtokodna preglednica podjetja Zovanion. Temelji na programu GridCraft, ki so ga razvili ekipa ArtCraft in sodelavci. Gre za neodvisno izpeljanko brez povezave z ekipo ArtCraft ali njene podpore.

Jezik izbereš v meniju View → Interface language → Slovenščina (Pogled → Jezik vmesnika). Pomočnik UI je izbiren in za pošiljanje podatkov zahteva potrditev. Ključi API se privzeto ne shranjujejo; v sistemu Windows jih lahko uporabnik izrecno shrani s šifriranjem DPAPI. Nova odstranitev programa izbriše shranjeno povezavo, ne pa zgodovine klepetov. Za navodila za namestitev glej `INSTALL-WINDOWS.md`.

## V4 visual preview

The visual update adds sliding AI panel transitions, animated settings navigation and response reveals. Use View → Animations to disable custom motion. Build and test before public release; the existing V3 beta is unaffected.
