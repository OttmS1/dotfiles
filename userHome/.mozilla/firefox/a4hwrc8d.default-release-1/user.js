// user.js — Firefox user preferences
// Generated from prefs.js on 2026-05-10
// Internal state, timestamps, UUIDs, and cached data are excluded.

// --- Privacy & Security ---
user_pref("privacy.globalprivacycontrol.enabled", true);
user_pref("privacy.userContext.enabled", true);
user_pref("privacy.userContext.ui.enabled", true);
user_pref("privacy.userContext.extension", "tridactyl.vim@cmcaine.co.uk");
user_pref("privacy.clearOnShutdown_v2.formdata", true);
user_pref("dom.security.https_only_mode_ever_enabled", true);
user_pref("browser.contentblocking.category", "standard");

// --- Network ---
user_pref("network.dns.disablePrefetch", true);
user_pref("network.http.speculative-parallel-limit", 0);
user_pref("network.prefetch-next", false);
user_pref("doh-rollout.mode", 2);
user_pref("doh-rollout.self-enabled", true);
user_pref("doh-rollout.uri", "https://mozilla.cloudflare-dns.com/dns-query");

// --- Graphics & Performance ---
user_pref("gfx.webrender.enabled", true);
user_pref("gfx.webrender.compositor.force-disabled", true);
user_pref("gfx.x11-egl.force-disabled", true);
user_pref("layers.acceleration.force-enabled", true);

// --- UI & Appearance ---
user_pref("ui.systemUsesDarkTheme", 1);
user_pref("browser.compactmode.show", true);
user_pref("browser.uidensity", 1);
user_pref("browser.theme.toolbar-theme", 0);
user_pref("layout.css.prefers-color-scheme.content-override", 0);
user_pref("svg.context-properties.content.enabled", true);
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("browser.profiles.enabled", true);

// --- Sidebar & Vertical Tabs ---
user_pref("sidebar.revamp", true);
user_pref("sidebar.revamp.defaultLauncherVisible", false);
user_pref("sidebar.verticalTabs", true);
user_pref("sidebar.main.tools", "aichat,syncedtabs,history,bookmarks,tridactyl.vim@cmcaine.co.uk");
user_pref("sidebar.installed.extensions", "tridactyl.vim@cmcaine.co.uk");

// --- Toolbar Customization ---
user_pref("browser.uiCustomization.state", "{\"placements\":{\"widget-overflow-fixed-list\":[],\"unified-extensions-area\":[\"addon_darkreader_org-browser-action\",\"jid1-bofifl9vbdl2zq_jetpack-browser-action\",\"myallychou_gmail_com-browser-action\",\"_e58d3966-3d76-4cd9-8552-1582fbc800c1_-browser-action\",\"maxurl_qsniyg-browser-action\",\"jid1-zadieub7xozojw_jetpack-browser-action\"],\"nav-bar\":[\"back-button\",\"forward-button\",\"stop-reload-button\",\"customizableui-special-spring1\",\"vertical-spacer\",\"urlbar-container\",\"customizableui-special-spring2\",\"downloads-button\",\"fxa-toolbar-menu-button\",\"unified-extensions-button\",\"_d7742d87-e61d-4b78-b8a1-b469842139fa_-browser-action\",\"ublock0_raymondhill_net-browser-action\",\"firefox-view-button\",\"alltabs-button\",\"_74186d10-f6f2-4f73-b33a-83bb72e50654_-browser-action\"],\"toolbar-menubar\":[\"menubar-items\"],\"TabsToolbar\":[],\"vertical-tabs\":[\"tabbrowser-tabs\"],\"PersonalToolbar\":[\"import-button\",\"personal-bookmarks\"]},\"seen\":[\"save-to-pocket-button\",\"developer-button\",\"screenshot-button\",\"addon_darkreader_org-browser-action\",\"jid1-bofifl9vbdl2zq_jetpack-browser-action\",\"myallychou_gmail_com-browser-action\",\"_e58d3966-3d76-4cd9-8552-1582fbc800c1_-browser-action\",\"_d7742d87-e61d-4b78-b8a1-b469842139fa_-browser-action\",\"maxurl_qsniyg-browser-action\",\"ublock0_raymondhill_net-browser-action\",\"jid1-zadieub7xozojw_jetpack-browser-action\",\"_74186d10-f6f2-4f73-b33a-83bb72e50654_-browser-action\"],\"dirtyAreaCache\":[\"nav-bar\",\"vertical-tabs\",\"PersonalToolbar\",\"toolbar-menubar\",\"TabsToolbar\",\"unified-extensions-area\"],\"currentVersion\":23,\"newElementCount\":4}");
user_pref("browser.uiCustomization.navBarWhenVerticalTabs", "[\"back-button\",\"forward-button\",\"stop-reload-button\",\"customizableui-special-spring1\",\"vertical-spacer\",\"urlbar-container\",\"customizableui-special-spring2\",\"downloads-button\",\"fxa-toolbar-menu-button\",\"unified-extensions-button\",\"_d7742d87-e61d-4b78-b8a1-b469842139fa_-browser-action\",\"ublock0_raymondhill_net-browser-action\",\"firefox-view-button\",\"alltabs-button\",\"_74186d10-f6f2-4f73-b33a-83bb72e50654_-browser-action\"]");
user_pref("browser.uiCustomization.horizontalTabstrip", "[\"firefox-view-button\",\"tabbrowser-tabs\",\"new-tab-button\",\"alltabs-button\"]");

// --- New Tab Page ---
user_pref("browser.newtab.extensionControlled", true);
user_pref("browser.newtab.privateAllowed", false);
user_pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.addons", false);
user_pref("browser.newtabpage.activity-stream.asrouter.userprefs.cfr.features", false);
user_pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);
user_pref("browser.newtabpage.activity-stream.showSearch", false);
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("browser.newtabpage.activity-stream.showWeather", false);
user_pref("browser.newtabpage.activity-stream.newtabWallpapers.wallpaper", "solid-color-picker-{{ALACRITTY_BG}}");

// --- Search & URL Bar ---
user_pref("browser.urlbar.placeholderName", "DuckDuckGo");
user_pref("browser.urlbar.placeholderName.private", "DuckDuckGo");
user_pref("browser.urlbar.suggest.bookmark", false);
user_pref("browser.urlbar.suggest.engines", false);
user_pref("browser.urlbar.suggest.history", false);
user_pref("browser.urlbar.suggest.openpage", false);
user_pref("browser.urlbar.suggest.searches", false);
user_pref("browser.urlbar.suggest.topsites", false);
user_pref("browser.urlbar.quicksuggest.scenario", "history");
user_pref("browser.search.region", "US");
user_pref("accessibility.typeaheadfind.flashBar", 0);

// --- Downloads ---
user_pref("browser.download.useDownloadDir", false);
user_pref("browser.download.lastDir", "/home/nolan/walls");
user_pref("browser.download.viewableInternally.typeWasRegistered.avif", true);
user_pref("browser.download.viewableInternally.typeWasRegistered.webp", true);

// --- Passwords & Forms ---
user_pref("signon.rememberSignons", false);
user_pref("signon.firefoxRelay.showToAllBrowsers", true);
user_pref("dom.forms.autocomplete.formautofill", true);

// --- Extensions ---
user_pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
user_pref("extensions.pictureinpicture.enable_picture_in_picture_overrides", true);
user_pref("extensions.webcompat.enable_interventions", true);
user_pref("extensions.webcompat.enable_shims", true);
user_pref("extensions.webcompat.perform_injections", true);
user_pref("extensions.webcompat.perform_ua_overrides", true);

// --- PDF Viewer ---
user_pref("pdfjs.enableAltTextForEnglish", true);

// --- Developer Tools ---
user_pref("devtools.toolsidebar-height.inspector", 350);
user_pref("devtools.toolsidebar-width.inspector", 700);
user_pref("devtools.toolsidebar-width.inspector.splitsidebar", 350);

// --- Sync ---
user_pref("services.sync.engine.addresses", true);
user_pref("services.sync.engine.creditcards", true);
user_pref("services.sync.syncInterval", 600000);
user_pref("services.sync.syncThreshold", 300);
