// Modified for LunaGrid by LunaGrid contributors, 2026. Original upstream notices retained; see NOTICE-LUNAGRID.txt.
use super::{SheetApp, desktop_theme};

impl SheetApp {
    /// Runs a command and shows its error in a message box (for menu/ribbon clicks).
    /// Follow the desktop's light/dark choice while the app runs (Linux; the desktop app calls
    /// this once — tests and embedders don't start the watcher thread).
    pub fn watch_desktop_theme(&mut self) {
        self.desktop_theme = desktop_theme::DesktopTheme::start();
    }

    /// Follows the desktop/system theme preference and records the effective theme.
    pub(super) fn sync_theme_preference(&mut self, ctx: &egui::Context) {
        let preference = match (
            self.ui.system_theme,
            ctx.system_theme().or_else(|| self.desktop_dark.map(|d| if d { egui::Theme::Dark } else { egui::Theme::Light })),
        ) {
            (true, Some(egui::Theme::Dark)) => egui::ThemePreference::Dark,
            (true, Some(egui::Theme::Light)) => egui::ThemePreference::Light,
            _ => self.ui.theme_preference(),
        };
        if ctx.options(|o| o.theme_preference) != preference {
            ctx.set_theme(preference);
            ctx.request_repaint();
        }
        self.effective_dark = ctx.theme() == egui::Theme::Dark;
    }

    /// Look for a newer release once, in the background, as the desktop app starts (a no-op on the
    /// web). A found release opens the update prompt; nothing is shown when GridCraft is current.
    /// A nightly channel has no update feed of its own: the Launcher installs and replaces it.
    pub fn start_update_check(&mut self) {
        // Independent fork: never query the upstream update feed.
    }

    pub fn check_for_updates(&mut self) {
        self.message = Some((crate::channel::name().into(), self.ui.language.tr("Automatic updates are disabled in this preview.").into()));
    }

    pub fn start_pending_update(&mut self) {
        // No update helper may replace this fork with an upstream binary.
    }

}
