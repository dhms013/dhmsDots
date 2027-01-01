pragma ComponentBehavior: Bound
import "BorderGeometry.js" as Geometry
import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

// Colors surfaces for the shell. Foundational palette (foreground, background,
// accent, urgent) comes from theme/colors.toml. Per-surface roles come from
// theme/shell.toml — generated per theme from default/themed/shell.toml.tpl,
// or shipped directly by a theme to replace the generated file. Surfaces that
// don't appear in shell.toml fall back to the foundational palette.
QtObject {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string stateHome: home + "/.local/state"
    readonly property string currentThemePath: home + "/.config/themes/current/theme"
    property color foreground: "#cacccc"
    property color background: "#101315"
    property color accent: "#cacccc"
    property color urgent: "#a55555"
    property color orange: "#eb927b"
    property color muted: "#707880"
    // Flat dictionary of "section.key" -> raw string from shell.toml.
    // Reassigning this whole property is what makes surface bindings below
    // re-evaluate when the theme swaps; mutating it in place would not.
    property var shellValues: ({
    })
    component BarGroup: QtObject {
        property color background: root.composed("bar.background", "bar.background-alpha", root.background, 1)
        property color text: root.pick("bar.text", root.foreground)
        property color active: root.pick("bar.active", root.urgent)
    }
    readonly property BarGroup bar: BarGroup {}

    component PopupsGroup: QtObject {
        property color background: root.composed("popups.background", "popups.background-alpha", root.background, 1)
        property color text: root.pick("popups.text", root.foreground)
        property color border: root.composed("popups.border", "popups.border-alpha", root.accent, 1)
    }
    readonly property PopupsGroup popups: PopupsGroup {}

    component TooltipGroup: QtObject {
        property color background: root.composed("tooltip.background", "tooltip.background-alpha", root.background, 1)
        property color text: root.pick("tooltip.text", root.foreground)
        property color border: root.composed("tooltip.border", "tooltip.border-alpha", root.foreground, 1)
    }
    readonly property TooltipGroup tooltip: TooltipGroup {}

    component NotificationsGroup: QtObject {
        property color background: root.composed("notifications.background", "notifications.background-alpha", root.background, 1)
        property color text: root.pick("notifications.text", root.foreground)
        property color border: root.composed("notifications.border", "notifications.border-alpha", root.accent, 1)
        property color countdown: root.pick("notifications.countdown", root.accent)
    }
    readonly property NotificationsGroup notifications: NotificationsGroup {}

    component MenuGroup: QtObject {
        property color background: root.composed("menu.background", "menu.background-alpha", root.background, 1)
        property color text: root.pick("menu.text", root.foreground)
        property color border: root.composed("menu.border", "menu.border-alpha", root.foreground, 1)
        property color scrim: root.composed("menu.scrim", "menu.scrim-alpha", root.background, 0.5)
        property color selectedBackground: root.composed("menu.selected-background", "menu.selected-background-alpha", root.foreground, 0.08)
        property color selectedText: root.pick("menu.selected-text", root.accent)
        property color selectedBorder: root.composed("menu.selected-border", "menu.selected-border-alpha", root.foreground, 0)
    }
    readonly property MenuGroup menu: MenuGroup {}
    // polkit + lock share a single border-alpha across border / border-active /

    // border-error: the three states are mutually exclusive in time, so one
    // companion is enough.
    component PolkitGroup: QtObject {
        property color background: root.composed("polkit.background", "polkit.background-alpha", root.background, 1)
        property color text: root.pick("polkit.text", root.foreground)
        property color textError: root.pick("polkit.text-error", root.urgent)
        property color border: root.composed("polkit.border", "polkit.border-alpha", root.accent, 1)
        property color borderError: root.composed("polkit.border-error", "polkit.border-alpha", root.urgent, 1)
        property color accent: root.pick("polkit.accent", root.accent)
        property color scrim: root.composed("polkit.scrim", "polkit.scrim-alpha", root.background, 0.5)
    }
    readonly property PolkitGroup polkit: PolkitGroup {}

    component LockGroup: QtObject {
        property color background: root.composed("lock.background", "lock.background-alpha", root.background, 0.8)
        property color text: root.pick("lock.text", root.foreground)
        property color placeholder: root.shellValues["lock.placeholder"] ? root.flatColor(root.shellValues["lock.placeholder"], Util.alpha(root.foreground, 0.66)) : Util.alpha(root.foreground, 0.66)
        property color textError: root.pick("lock.text-error", root.urgent)
        property color border: root.composed("lock.border", "lock.border-alpha", root.foreground, 1)
        property color borderActive: root.composed("lock.border-active", "lock.border-alpha", root.accent, 1)
        property color borderError: root.composed("lock.border-error", "lock.border-alpha", root.urgent, 1)
        property color selection: root.composed("lock.selection", "lock.selection-alpha", root.accent, 0.45)
    }
    readonly property LockGroup lock: LockGroup {}
    // The image picker has no card surface; `scrim` is the full-screen dim

    // wash, and per-slice dim overlays / text outlines use the foundational
    // `background` color directly.
    component ImagePickerGroup: QtObject {
        property color scrim: root.composed("image-picker.scrim", "image-picker.scrim-alpha", root.background, 0.87)
        property color text: root.pick("image-picker.text", root.foreground)
        property color selectedBorder: root.composed("image-picker.selected-border", "image-picker.selected-border-alpha", root.accent, 1)
        property color unselectedBorder: root.composed("image-picker.unselected-border", "image-picker.unselected-border-alpha", root.foreground, 0.28)
    }
    readonly property ImagePickerGroup imagePicker: ImagePickerGroup {}

    // Last theme-supplied and user-supplied shell.toml dicts, kept separate so
    // either can be reloaded without re-reading the other. `shellValues` is
    // always the merge of theme (base) and user (override) — see mergeShell.
    property var themeShellValues: ({
    })
    property var userShellValues: ({
    })
    // Startup load only. Runtime theme switches push the payload explicitly
    // through shell IPC.
    property FileView colorsFile

    colorsFile: FileView {
        id: colorsFile

        path: root.currentThemePath + "/colors.toml"
        watchChanges: false
        printErrors: false
        onLoaded: root.loadColors(text())
    }

    property FileView shellFile

    shellFile: FileView {
        id: shellFile

        path: root.currentThemePath + "/shell.toml"
        watchChanges: false
        printErrors: false
        onLoaded: root.loadShell(text())
        onLoadFailed: root.loadShell("")
    }
    // Machine-level override, layered on top of whatever theme is active. This

    // is where `dhms display text size` writes `[font] base-size`. Watched so the
    // CLI takes effect live without restarting the shell; absent by default.
    property FileView userShellFile

    userShellFile: FileView {
        id: userShellFile

        path: root.home + "/.config/dhms/shell.toml"
        watchChanges: true
        printErrors: false
        onLoaded: root.loadUserShell(text())
        // Re-read on change (including first creation) before loading — `text()`
        // is stale in the change signal itself, so route both paths through reload
        // → onLoaded to always parse fresh content.
        onFileChanged: reload()
        onLoadFailed: root.loadUserShell("")
    }

    function pick(key, fallback) {
        var v = shellValues[key];
        return (typeof v === "string" && v.length > 0) ? v : fallback;
    }

    function pickAlpha(key, fallback) {
        var v = shellValues[key];
        if (typeof v !== "string" || v.length === 0)
            return fallback;

        var n = Number(v);
        if (!isFinite(n))
            return fallback;

        return Util.clampAlpha(n);
    }

    function firstColorToken(value) {
        var parts = String(value || "").replace(/^\s+|\s+$/g, "").split(/\s+/);
        for (let i = 0; i < parts.length; i++) {
            if (!parts[i].match(/^-?\d+(?:\.\d+)?deg$/))
                return parts[i];

        }
        return value;
    }

    function flatColor(value, fallback) {
        var token = firstColorToken(value);
        var role = String(token || "").replace(/^\s+|\s+$/g, "").toLowerCase();
        if (root.shellValues[role] && root.shellValues[role] !== token)
            return flatColor(root.shellValues[role], fallback);

        if (role === "foreground" || role === "text")
            return root.foreground;

        if (role === "accent")
            return root.accent;

        if (role === "urgent")
            return root.urgent;

        if (role === "muted")
            return root.muted;

        if (role === "background")
            return root.background;

        if (role === "transparent")
            return Qt.rgba(0, 0, 0, 0);

        var color = Geometry.canonicalColor(token, 1);
        if (typeof color === "string" && color === token && token.charAt(0) !== "#")
            return fallback;

        return color;
    }

    // Compose a color from a base-color key and its `-alpha` companion. If the
    // base token is a gradient, color-only consumers use the first stop.
    function composed(colorKey, alphaKey, colorFallback, alphaFallback) {
        return Util.alpha(flatColor(pick(colorKey, colorFallback), colorFallback), pickAlpha(alphaKey, alphaFallback));
    }

    function loadColors(raw) {
        var lines = String(raw || "").split("\n");
        var foundAccent = false;
        var foundMuted = false;
        var loadedForeground = false;
        var loadedBackground = false;
        var color0Value = "";
        var color4Value = "";
        var color7Value = "";
        var color8Value = "";
        var orangeValue = "";
        var yellowValue = "";
        var color3Value = "";
        for (let i = 0; i < lines.length; i++) {
            let match = lines[i].match(/^\s*([A-Za-z0-9_-]+)\s*=\s*["']?(#[0-9A-Fa-f]{6})/);
            if (!match)
                continue;

            if (match[1] === "foreground") {
                foreground = match[2];
                loadedForeground = true;
            } else if (match[1] === "background") {
                background = match[2];
                loadedBackground = true;
            } else if (match[1] === "accent") {
                // Prefer the explicit `accent` key; only fall back to color4 when the
                // theme doesn't define a separate accent. color4 appears later in the
                // file so the old single-property approach clobbered accent with it.
                accent = match[2];
                foundAccent = true;
            } else if (match[1] === "muted") {
                muted = match[2];
                foundMuted = true;
            } else if (match[1] === "color0")
                color0Value = match[2];
            else if (match[1] === "color4")
                color4Value = match[2];
            else if (match[1] === "color7")
                color7Value = match[2];
            else if (match[1] === "color8")
                color8Value = match[2];
            else if (match[1] === "red" || match[1] === "color1")
                urgent = match[2];
            else if (match[1] === "orange")
                orangeValue = match[2];
            else if (match[1] === "yellow")
                yellowValue = match[2];
            else if (match[1] === "color3")
                color3Value = match[2];
        }
        if (!loadedBackground && color0Value.length > 0)
            background = color0Value;

        if (!loadedForeground && color7Value.length > 0)
            foreground = color7Value;

        if (!foundAccent && color4Value.length > 0)
            accent = color4Value;

        if (!foundMuted)
            muted = color8Value.length > 0 ? color8Value : foreground;

        // Same fallback as theme-template, so a committed theme matches its preview.
        var resolvedOrange = orangeValue || yellowValue || color3Value;
        if (resolvedOrange.length > 0)
            orange = resolvedOrange;

    }

    // Single TOML walker for shell.toml. Both Colors (surface roles) and Style
    // (typography, spacing, bar, control states) consume the resulting dict.
    // Accepts quoted strings, bare numeric values, bare width lists, and bare
    // role names; tolerates inline comments. Numbers are kept as strings here —
    // readers coerce when they pull a value.
    function parseShell(raw) {
        var parsed = {
        };
        var text = String(raw || "");
        if (text) {
            let lines = text.split("\n");
            let section = "";
            for (let i = 0; i < lines.length; i++) {
                let line = lines[i].replace(/^\s+|\s+$/g, "");
                if (!line || line.charAt(0) === "#")
                    continue;

                let sectionMatch = line.match(/^\[([A-Za-z0-9_-]+)\]\s*(#.*)?$/);
                if (sectionMatch) {
                    section = sectionMatch[1];
                    continue;
                }
                let stringKv = line.match(/^([A-Za-z0-9_-]+)\s*=\s*["']([^"']+)["']\s*(#.*)?$/);
                let numKv = line.match(/^([A-Za-z0-9_-]+)\s*=\s*(-?\d+(?:\.\d+)?)\s*(#.*)?$/);
                let widthKv = line.match(/^([A-Za-z0-9_-]+)\s*=\s*(-?\d+(?:\.\d+)?(?:\s+-?\d+(?:\.\d+)?){1,3})\s*(#.*)?$/);
                let bareKv = line.match(/^([A-Za-z0-9_-]+)\s*=\s*([A-Za-z][A-Za-z0-9_-]*)\s*(#.*)?$/);
                let kv = stringKv || numKv || widthKv || bareKv;
                if (!kv || !section)
                    continue;

                parsed[section + "." + kv[1]] = kv[2];
            }
        }
        return parsed;
    }

    // Re-derive `shellValues` from theme base + user override and push it to
    // Style. User keys win, so a machine-level `~/.config/dhms/shell.toml`
    // survives theme switches (which replace only themeShellValues).
    function mergeShell() {
        var merged = {
        };
        for (let tk in themeShellValues) merged[tk] = themeShellValues[tk]
        for (let uk in userShellValues) merged[uk] = userShellValues[uk]
        shellValues = merged;
        Style.applyShellValues(merged);
    }

    function loadShell(raw) {
        themeShellValues = parseShell(raw);
        mergeShell();
    }

    function previewShell(raw) {
        var candidate = parseShell(raw);
        var merged = {};
        for (let key in themeShellValues) merged[key] = themeShellValues[key];
        // Only literal colors are eligible, even in imported themes.
        for (const token in candidate) {
            if (/^#[\da-f]{6}$/i.test(candidate[token]))
                merged[token] = candidate[token];
        }
        for (let userKey in userShellValues) merged[userKey] = userShellValues[userKey];
        shellValues = merged;
        Style.applyShellValues(merged);
    }

    function loadUserShell(raw) {
        userShellValues = parseShell(raw);
        mergeShell();
    }

}
