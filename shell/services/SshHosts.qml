pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.config

// Host da ~/.ssh/config (come sshs nel terminale), con ricerca e ordinamento per uso.
// ponytail: niente supporto a "Include" e "Match": aggiungerli se la config li usa.
Singleton {
    id: root

    readonly property var hosts: parse(config.text())

    function parse(text) {
        const out = [];
        let cur = [];
        for (const raw of (text || "").split("\n")) {
            const line = raw.trim();
            if (!line || line.startsWith("#"))
                continue;
            const m = line.match(/^(\S+?)\s*[=\s]\s*(.+)$/);
            if (!m)
                continue;
            const key = m[1].toLowerCase();
            const val = m[2].trim();
            if (key === "host") {
                // un blocco può avere più alias; i pattern (*, ?, !) non sono host veri
                cur = val.split(/\s+/).filter(n => !/[*?!]/.test(n) && !n.startsWith("-")).map(n => ({ name: n, hostname: "", user: "", port: "", isSsh: true }));
                out.push(...cur);
            } else if (key === "match") {
                cur = [];
            } else if (key === "hostname" || key === "user" || key === "port") {
                cur.forEach(h => h[key] = val);
            }
        }
        return out;
    }

    function detail(h) {
        return (h.user ? h.user + "@" : "") + (h.hostname || h.name) + (h.port && h.port !== "22" ? ":" + h.port : "");
    }

    function usage(h) {
        return state.counts[h.name] ?? 0;
    }

    function search(query) {
        const q = query.trim().toLowerCase();
        const byUse = (a, b) => usage(b) - usage(a) || a.name.localeCompare(b.name);
        if (q === "")
            return hosts.slice().sort(byUse);
        const score = h => {
            const n = h.name.toLowerCase();
            if (n === q)
                return 1000;
            if (n.startsWith(q))
                return 800;
            if (n.includes(q))
                return 500;
            if (detail(h).toLowerCase().includes(q))
                return 300;
            let i = 0;
            for (const c of n)
                if (c === q[i])
                    i++;
            return i === q.length ? 100 : 0;
        };
        return hosts.map(h => ({ h, s: score(h) })).filter(x => x.s > 0).sort((x, y) => (y.s + Math.min(usage(y.h), 50) * 3) - (x.s + Math.min(usage(x.h), 50) * 3) || x.h.name.localeCompare(y.h.name)).map(x => x.h);
    }

    function connect(h) {
        const c = Object.assign({}, state.counts);
        c[h.name] = (c[h.name] ?? 0) + 1;
        state.counts = c;
        Quickshell.execDetached([Settings.terminal, "-e", "ssh", h.name]);
    }

    FileView {
        id: config
        path: Quickshell.env("HOME") + "/.ssh/config"
        watchChanges: true
        onFileChanged: reload()
    }

    FileView {
        path: Settings.rootDir + "/state/ssh.json"
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: state
            property var counts: ({})
        }
    }
}
