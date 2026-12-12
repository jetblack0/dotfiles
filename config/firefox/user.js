// Tabs in a sidebar on the left. Containers are on by default.
user_pref("sidebar.verticalTabs", true);

// Every new tab opens next to the current one, not at the end.
user_pref("browser.tabs.insertAfterCurrent", true);

// Hand .onion names to DNS instead of rejecting them.
user_pref("network.dns.blockDotOnion", false);

// Reopen the last session's windows and tabs at start.
user_pref("browser.startup.page", 3);

// History: keep none, and clear form data when Firefox closes. Cookies and
// cache stay, so logins survive a restart. Clearing history on close would
// also wipe the saved session, pinned tabs included.
user_pref("places.history.enabled", false);
user_pref("privacy.sanitize.sanitizeOnShutdown", true);
user_pref("privacy.clearOnShutdown_v2.formdata", true);
user_pref("privacy.clearOnShutdown_v2.browsingHistoryAndDownloads", false);
user_pref("privacy.clearOnShutdown_v2.cookiesAndStorage", false);
user_pref("privacy.clearOnShutdown_v2.cache", false);

// No Alt+letter keys on browser prompts.
user_pref("ui.key.chromeAccess", 0);

// No password popup.
user_pref("signon.rememberSignons", false);

// No shortcut tiles in the new tab popup.
user_pref("browser.newtabpage.activity-stream.feeds.system.topsites", false);

// New tab and home page: the search bar alone.
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.showWeather", false);
user_pref("browser.newtabpage.activity-stream.widgets.enabled", false);
user_pref("browser.newtabpage.activity-stream.logowordmark.alwaysVisible", false);

// Catppuccin (fan-made, AMO); installed by policies.json.
user_pref("extensions.activeThemeID", "{f5525f34-4102-4f6e-8478-3cf23cfeff7a}");

// Bookmarks toolbar: never shown.
user_pref("browser.toolbars.bookmarks.visibility", "never");
