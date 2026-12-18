// themeux autoconfig loader. Firefox skips the first line of this file, so keep this comment here.
//
// Installed to /opt/zen-browser-bin/config.js (see `make zen-autoconfig`).
// For every browser window, it runs each <profile>/chrome/JS/*.uc.js script with
// that window as its global. Those scripts have full browser privileges, so only
// put scripts there that you have read.
try {
    (function () {
        const Svc = globalThis.Services
            ?? ChromeUtils.importESModule("resource://gre/modules/Services.sys.mjs").Services;
        const Ci = Components.interfaces;

        // Firefox won't run privileged scripts from file:// URLs, so expose the
        // script folder as resource://themeux-js/ (resource: URLs are trusted).
        const resource = Svc.io.getProtocolHandler("resource").QueryInterface(Ci.nsIResProtocolHandler);
        let registered = false;

        function loadScripts(win) {
            const dir = Svc.dirsvc.get("UChrm", Ci.nsIFile);
            dir.append("JS");
            if (!dir.exists() || !dir.isDirectory()) return;
            if (!registered) {
                resource.setSubstitution("themeux-js", Svc.io.newFileURI(dir));
                registered = true;
            }

            const scripts = [];
            const entries = dir.directoryEntries;
            while (entries.hasMoreElements()) {
                const f = entries.nextFile;
                if (f.isFile() && f.leafName.endsWith(".uc.js")) scripts.push(f);
            }
            scripts.sort((a, b) => a.leafName.localeCompare(b.leafName));

            for (const f of scripts) {
                try {
                    Svc.scriptloader.loadSubScriptWithOptions(`resource://themeux-js/${encodeURIComponent(f.leafName)}`,
                        { target: win, ignoreCache: true });
                } catch (e) {
                    Components.utils.reportError(`autoconfig: ${f.leafName}: ${e}`);
                }
            }
        }

        // Fires once per browser window, after it has finished starting up
        Svc.obs.addObserver(win => loadScripts(win), "browser-delayed-startup-finished");
    })();
} catch (e) {
    Components.utils.reportError(`autoconfig loader failed: ${e}`);
}
