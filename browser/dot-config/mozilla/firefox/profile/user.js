// DNS-over-HTTPS
user_pref("network.trr.mode", 2);
user_pref("network.trr.uri", "https://firefox.dns.nextdns.io/");

// Sidebar
user_pref("sidebar.revamp", true);
user_pref("sidebar.verticalTabs", true);
user_pref("sidebar.main.tools", "history,synced-tabs,extensions");

// Extensions
user_pref("extensions.activeThemeID", "firefox-compact-dark@mozilla.org");
user_pref("extensions.ui.dictionary.hidden", true);
user_pref("extensions.ui.lastCategory", "addons://list/extension");
user_pref("extensions.ui.locale.hidden", true);
user_pref("extensions.ui.mlmodel.hidden", true);
user_pref("extensions.ui.sitepermission.hidden", false);

// Browser
user_pref("browser.startup.page", 3);
user_pref("general.autoScroll", true);
user_pref("browser.newtabpage.enabled", true);
user_pref("browser.toolbars.bookmarks.visibility", "never");
user_pref("browser.ctrlTab.sortByRecentlyUsed", true);
user_pref("browser.preferences.defaultPerformanceSettings.enabled", false);
user_pref("browser.search.suggest.enabled", false);
user_pref("browser.urlbar.suggest.searches", false);
user_pref("browser.download.start_downloads_in_tmp_dir", true);
user_pref("browser.shell.checkDefaultBrowser", false);

// UI Customization
user_pref("browser.newtabpage.activity-stream.newtabWallpapers.wallpaper", "dark-beach");
user_pref("browser.newtabpage.activity-stream.newtabWallpapers.user.enabled", true);
user_pref("browser.newtabpage.activity-stream.newtabWallpapers.user.enabled.migrated", true);
user_pref("browser.newtabpage.activity-stream.newtabWallpapers.wallpaper", "dark-beach");
user_pref("browser.newtabpage.activity-stream.showSponsored", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredCheckboxes", false);
user_pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
user_pref("browser.newtabpage.activity-stream.feeds.topsites", false);
user_pref("browser.newtabpage.activity-stream.widgets.enabled", false);
user_pref("browser.toolbars.bookmarks.visibility", "never");
user_pref("browser.uiCustomization.state", "{\"placements\":{\"widget-overflow-fixed-list\":[],\"unified-extensions-area\":[\"ublock0_raymondhill_net-browser-action\",\"bookmarkdial_sblask-browser-action\",\"_d7742d87-e61d-4b78-b8a1-b469842139fa_-browser-action\"],\"nav-bar\":[\"sidebar-button\",\"customizableui-special-spring2\",\"back-button\",\"forward-button\",\"stop-reload-button\",\"urlbar-container\",\"vertical-spacer\",\"simple-translate_sienori-browser-action\",\"_446900e4-71c2-419f-a6a7-df9c091e268b_-browser-action\",\"unified-extensions-button\",\"downloads-button\",\"bookmarks-menu-button\"],\"toolbar-menubar\":[\"menubar-items\"],\"TabsToolbar\":[],\"vertical-tabs\":[\"tabbrowser-tabs\"],\"PersonalToolbar\":[\"personal-bookmarks\"]},\"currentVersion\":24,\"newElementCount\":6}");

// Search
user_pref("browser.search.defaultenginename", "DuckDuckGo");
user_pref("browser.search.order.1", "DuckDuckGo");

// Telemetry & Tracking Protection
user_pref("datareporting.healthreport.uploadEnabled", false);
user_pref("toolkit.telemetry.enabled", false);
user_pref("experiments.enabled", false);
user_pref("privacy.trackingprotection.enabled", true);
user_pref("privacy.trackingprotection.cryptomining.enabled", true);
user_pref("privacy.trackingprotection.fingerprinting.enabled", true);
user_pref("extensions.pocket.enabled", false);

// Password Manager & Logins
user_pref("signon.rememberSignons", false);
user_pref("signon.autofillForms", false);
user_pref("signon.generation.enabled", false);
user_pref("signon.management.page.breach-alerts.enabled", false);
