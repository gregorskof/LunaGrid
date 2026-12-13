// Modified for LunaGrid by LunaGrid contributors, 2026. Original upstream notices retained; see NOTICE-LUNAGRID.txt.
use super::Dialog;

/// Help ▸ About GridCraft: the app, its contributors and the AI models that helped. The credits
/// are compiled in (`crate::credits`, docs/contributors.md).
pub(super) fn about(ui: &mut egui::Ui, d: &mut Dialog) {
    let lang = crate::i18n::current(ui.ctx());
    ui.horizontal(|ui| {
        for tab in ["About", "Contributors", "Models"] {
            if ui.selectable_label(d.tab == tab, lang.tr(tab)).clicked() {
                d.tab = tab.to_string();
            }
        }
    });
    ui.separator();
    match d.tab.as_str() {
        "Contributors" => crate::credits::contributors_ui(ui),
        "Models" => crate::credits::models_ui(ui),
        _ => {
            ui.heading(crate::channel::name());
            ui.label(format!("{} {}", lang.tr("Version"), crate::channel::version()));
            if let Some(commit) = crate::channel::commit() {
                ui.label(egui::RichText::new(format!("{} {commit}", lang.tr("Built from"))).small());
            }
            ui.add_space(4.0);
            ui.label(lang.tr("Free and open-source spreadsheet with an optional AI assistant."));
            ui.label(lang.tr("LunaGrid is an independent fork of GridCraft by the ArtCraft Team and contributors. Not affiliated with or endorsed by ArtCraft."));
            ui.label("MIT OR Apache-2.0");
            ui.hyperlink_to(lang.tr("Original project"), "https://github.com/storytold/gridcraft");
            ui.hyperlink_to("Zovanion", "https://zovanion.com");
        }
    }
}
