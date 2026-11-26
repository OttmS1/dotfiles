// user.js — Zen Browser preferences managed by themeux
// Load chrome/userChrome.css and chrome/userContent.css
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
// No transparent window/web content: userChrome.css paints solid theme colours
user_pref("browser.tabs.allow_transparent_browser", false);
