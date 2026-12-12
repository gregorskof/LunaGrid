# LunaGrid

[LunaGrid for Windows](https://lunagrid.zovanion.com/) is [Zovanion’s](https://www.zovanion.com/#lunagrid) independent fork of [GridCraft](https://github.com/storytold/gridcraft), the open-source spreadsheet application by the ArtCraft Team and contributors.

**The Windows preview is in private testing.** This repository publishes the project website and preserves the earlier Python downloads. The GridCraft-based application source and installer are not available here yet.

## What’s in the Windows preview

LunaGrid uses GridCraft’s Rust spreadsheet engine to open and save XLSX workbooks, work with CSV data, calculate formulas, build pivot tables and create charts offline.

Zovanion’s changes include the LunaGrid interface, Slovenian translations, an optional AI assistant and Windows setup tooling.

- **English and Slovenian** are included together. Switch under **View → Interface language**. Formulas use English function names. Some menus and help text still appear in English.
- **The AI panel** can suggest cell values, formulas, formatting, tables, charts, new sheets, sorting and filters. Each proposed edit requires separate approval.
- **You choose what to send.** Cell data is excluded by default. You can include selected data and preview the request. Cloud requests go directly to the chosen provider using your own API key. Options include OpenAI, Anthropic Claude, Google Gemini, OpenAI-compatible endpoints and a local Ollama server.

For example, ask “Put the average of B2 through B6 in cell B7.” Review the proposed formula, `=AVERAGE(B2:B6)`, and its destination before approving the edit. The [website example](https://lunagrid.zovanion.com/#how-it-works) uses five monthly sales figures.

## Earlier downloads

| Package | Contents |
| --- | --- |
| [LunaGrid v1.3](downloads/Zovanion_LunaGrid_v1.3_Windows_Source_and_EXE_Builder.zip) | Legacy Python source and Windows EXE builder |
| [LunaGrid v1.2](downloads/Zovanion_LunaGrid_v1.2_Windows_Source_and_EXE_Builder.zip) | Earlier Python source and Windows EXE builder |

Both archives predate the GridCraft fork. To move an older `.luma` workbook, keep the original and export an XLSX or CSV copy from the legacy app. Check your formulas and formatting after export.

## Credits

The Windows application is based on GridCraft 0.20.0. Original software © 2026 ArtCraft Team and the GridCraft contributors. GridCraft is available under the [MIT](https://github.com/storytold/gridcraft/blob/main/LICENSE-MIT) or [Apache-2.0](https://github.com/storytold/gridcraft/blob/main/LICENSE-APACHE) license. See the [upstream notices](https://github.com/storytold/gridcraft/blob/main/NOTICE) for attribution.

LunaGrid is developed independently by Zovanion, with no affiliation with or endorsement from ArtCraft. The fork relationship describes the Windows application. This repository hosts its website and earlier downloads.

## Work on the website

The site uses static HTML, CSS and JavaScript. Run `python -m http.server 8000` from the repository root and visit [localhost:8000](http://localhost:8000/). The language and theme controls use example data and make no AI requests.
