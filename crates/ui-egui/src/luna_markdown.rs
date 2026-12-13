//! Copyright (c) 2026 LunaGrid contributors. SPDX-License-Identifier: MIT OR Apache-2.0
//! Small native Markdown renderer; no HTML, active links, network resources or scripts.
use egui::{Color32, TextFormat, text::LayoutJob};
fn inline(job: &mut LayoutJob, mut text: &str, color: Color32, size:f32, heading:bool) {
    let plain = || TextFormat::simple(if heading {crate::theme::ui_bold(size)} else {crate::theme::ui_font(size)},color);
    while !text.is_empty() {
        let mut matched=false;
        for (marker,bold,italic,code) in [("***",true,true,false),("**",true,false,false),("__",true,false,false),("*",false,true,false),("_",false,true,false),("`",false,false,true)] {
            if let Some(after)=text.strip_prefix(marker) && let Some(end)=after.find(marker) && end>0 {
                let mut fmt=plain();
                if bold { fmt.font_id=crate::theme::ui_bold(size); }
                if italic { fmt.italics=true; }
                if code { fmt.font_id=egui::FontId::monospace(size); }
                job.append(&after[..end],0.0,fmt); text=&after[end+marker.len()..]; matched=true; break;
            }
        }
        if !matched {
            let n=text.chars().next().map_or(0,char::len_utf8);
            let mut end=n;
            for (i,c) in text.char_indices().skip(1) { if matches!(c,'*'|'_'|'`') {break;} end=i+c.len_utf8(); }
            job.append(&text[..end],0.0,plain()); text=&text[end..];
        }
    }
}
pub(crate) fn show(ui:&mut egui::Ui,text:&str,color:Color32) {
    let mut code=false;
    for line in text.lines() {
        let trimmed=line.trim_start();
        if trimmed.starts_with("```") {code=!code; continue;}
        if code { ui.add(egui::Label::new(egui::RichText::new(line).monospace().color(color)).wrap().selectable(true)); continue; }
        if matches!(trimmed,"---"|"***"|"___") {ui.separator();continue;}
        let hashes=trimmed.bytes().take_while(|b|*b==b'#').count();
        let heading=(1..=6).contains(&hashes)&&trimmed[hashes..].starts_with(' ');
        let mut job=LayoutJob::default();
        let size=if heading { (21.0-hashes as f32).max(15.0) } else {14.0};
        if heading { inline(&mut job,trimmed[hashes..].trim_start(),color,size,true); }
        else if let Some(rest)=trimmed.strip_prefix("- ").or_else(||trimmed.strip_prefix("* ")).or_else(||trimmed.strip_prefix("+ ")) {inline(&mut job,"•  ",color,size,false);inline(&mut job,rest,color,size,false);}
        else {inline(&mut job,line,color,size,false);}
        if job.text.is_empty() {ui.add_space(4.0);} else {ui.add(egui::Label::new(job).wrap().selectable(true));}
    }
}
