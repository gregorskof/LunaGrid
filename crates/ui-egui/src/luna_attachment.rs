//! Copyright (c) 2026 LunaGrid contributors. SPDX-License-Identifier: MIT OR Apache-2.0
//! Read only a user-selected file; never follow model-supplied paths or execute workbook content.
use std::{io::Read, path::Path};
use serde_json::{Value,json};
pub(crate) struct Attachment { pub(crate) name: String, pub(crate) data: Value, pub(crate) truncated: bool }
pub(crate) fn read(path: &str) -> Result<Attachment, &'static str> {
    let p=Path::new(path);
    let name=p.file_name().and_then(|x|x.to_str()).ok_or("Unsupported attachment.")?.to_owned();
    let ext=p.extension().and_then(|x|x.to_str()).unwrap_or_default().to_ascii_lowercase();
    let mut bytes=Vec::new();
    std::fs::File::open(p).map_err(|_|"Could not read attachment.")?.take(8_000_001).read_to_end(&mut bytes).map_err(|_|"Could not read attachment.")?;
    if bytes.len()>8_000_000 { return Err("Attachment exceeds the 8 MB file limit."); }
    if matches!(ext.as_str(),"txt"|"md"|"csv"|"tsv"|"json") {
        let text=std::str::from_utf8(&bytes).map_err(|_|"Attachment must be UTF-8 text.")?.trim_start_matches('\u{feff}');
        let end=text.floor_char_boundary(48_000.min(text.len()));
        return Ok(Attachment{name,data:json!({"text":&text[..end]}),truncated:end<text.len()});
    }
    if !matches!(ext.as_str(),"xlsx"|"xls"|"xlsb"|"ods") { return Err("Unsupported attachment."); }
    let (book,_)=gridcraft_engine::io::open_bytes(&name,&bytes).map_err(|_|"Could not parse spreadsheet attachment.")?;
    let mut cells=Vec::new(); let mut size=0; let mut truncated=false;
    'sheets: for sheet in &book.sheets {
        for (addr,cell) in sheet.cells.iter() {
            if !cell.has_content() { continue; }
            let item=json!({"sheet":sheet.name,"cell":addr.a1(),"input":cell.input_text(),"value":sheet.value(addr).display()});
            let len=item.to_string().len();
            if cells.len()>=1000 || size+len>48_000 { truncated=true; break 'sheets; }
            size+=len; cells.push(item);
        }
    }
    Ok(Attachment{name,data:json!({"cells":cells}),truncated})
}
