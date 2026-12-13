# Dependency and asset audit — source preview

The supplied `Cargo.lock` contains 798 package records: 779 with registry/git sources, 19 without a source field (workspace/path packages). Exact versions, source URLs and registry checksums are listed in `dependency-lock-inventory.csv`. The root `Cargo.toml` and `Cargo.lock` are byte-for-byte unchanged. No new Rust crate was introduced by LunaGrid's assistant; it calls the operating system's preinstalled curl program using a pipe, with no shell or key on the command line. curl itself is not shipped.

## Important limitation

Cargo.lock does not record package licenses. The dependency sources, Cargo, Rust, and network access to the Rust server were unavailable in the preparation environment. Therefore the exact license of each dependency and any vendored native material is **not verified**. Do not treat this inventory as legal release approval. `packaging/lunagrid/Audit-Dependencies.ps1` uses Cargo metadata to list each available package's declared license, flags expressions outside the conservative permissive list, and collects root license/notice files. The Windows preview builder invokes it. Inspect the results, resolve every missing or unusual license, and prepare a complete third-party notice bundle before releasing binary builds.

## Existing separately licensed material (from upstream NOTICE and ATTRIBUTION.md)

- egui-icons and emoji-icon-font: MIT. Hack: MIT and Bitstream Vera; DejaVu contributions public domain. Noto Emoji and Noto Sans Arabic: SIL OFL-1.1. Ubuntu Light: Ubuntu Font Licence 1.0. Preserve original notices, copyright and reserved-name conditions.
- Unicode CLDR data: Unicode-3.0. Polish formula names: PhpSpreadsheet MIT. Adobe AFM metrics and Symbol mapping: separate permission notices in the source/NOTICE. Retain all of these.
- sctk-adwaita: MIT, upstream feature selection avoids Cantarell title font. Recheck if features change.
- Optional craft-fonts: separately licensed OFL font families; preview script deliberately clears the optional embedding input. Do not assume the standard egui fonts are absent.
- Original upstream icons (other than replacements), UI graphics, historical screenshots, sample spreadsheets and installer assets retain their listed upstream licenses. Eight restricted ArtCraft graphic files removed. New LunaGrid icon geometry is original and dual-licensed.

Preserved upstream NOTICE and original copyright/license texts are the authoritative notices. `ATTRIBUTION.md` records asset changes. Review all actual compiled dependency and embedded asset licenses before any public binary or commercial distribution.
