// Live-reload userChrome.css when it changes (e.g. after `themeux apply`).
//
// Run once per browser window by the autoconfig loader (firefox-autoconfig/config.js
// in the dotfiles repo). Firefox's own copy of userChrome.css is read at startup and
// can't be removed, so this script loads its own copy of the file as a user sheet,
// checks the file once a second, and swaps in the new version when it changes.
(function () {
    if (window.location.href !== "chrome://browser/content/browser.xhtml") return;

    const POLL_MS = 1000;
    const file = Services.dirsvc.get("UChrm", Ci.nsIFile);
    file.append("userChrome.css");
    const utils = window.windowUtils;

    let sheetURI = null;   // the copy this script loaded, so it can be removed again
    let lastStamp = null;

    async function stamp() {
        try {
            const s = await IOUtils.stat(file.path);   // follows the themeux symlink
            return `${s.lastModified}:${s.size}`;
        } catch {
            return null;   // missing for a moment, or deleted: keep the current sheet
        }
    }

    function reload() {
        // A new query string makes Firefox read the file again instead of using its cache
        const next = `${Services.io.newFileURI(file).spec}?themeux=${Date.now()}`;
        utils.loadSheetUsingURIString(next, utils.USER_SHEET);
        if (sheetURI) {
            try { utils.removeSheetUsingURIString(sheetURI, utils.USER_SHEET); } catch {}
        }
        sheetURI = next;
    }

    async function check() {
        const s = await stamp();
        if (s && s !== lastStamp) {
            lastStamp = s;
            reload();
        }
    }

    check();
    const timer = window.setInterval(check, POLL_MS);
    window.addEventListener("unload", () => window.clearInterval(timer), { once: true });
})();
