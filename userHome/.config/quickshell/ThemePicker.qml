import Quickshell
import Quickshell.Io
import QtQuick

// The themeux window's content: a grid of themes, each shown by its wallpaper
// (the `wallpaper = "..."` line in ~/.config/themeux/themes/<name>.toml).
// While the window is open it has the keyboard:
//   h / l     previous / next theme (wraps around)
//   k / j     up / down a row (wraps around)
//   enter     themeux apply <theme>, through the circle-reveal transition
//             (transition/shell.qml); plain apply if that instance isn't running
//   esc q w   close
Item {
    id: picker

    property bool open: false
    property var screen                  // the ShellScreen this picker is on

    // Fades out as the window slides back in; shown at once when opening. Set here,
    // not with a Behavior: its duration binding would still hold the opening value
    // when the fade starts, so it would jump instead of fading.
    opacity: 0
    NumberAnimation {
        id: fadeOut
        target: picker
        property: "opacity"
        to: 0
        duration: Theme.themeuxFadeMs
        easing.type: Easing.OutCubic
    }
    onOpenChanged: {
        if (open) {
            fadeOut.stop()
            opacity = 1
            themesProc.running = true
            forceActiveFocus()
        } else {
            fadeOut.restart()
        }
    }

    readonly property string themesDir: `${Quickshell.env("HOME")}/.config/themeux/themes`

    // [{ name, wallpaper (file:// url), active }]
    property var themes: []
    property string activeTheme: ""

    // name<TAB>wallpaper per theme, then "active<TAB><name>" from themeux status
    Process {
        id: themesProc
        command: ["sh", "-c", `
            for f in "$1"/*.toml; do
                [ -e "$f" ] || continue
                w=$(sed -n 's/^wallpaper *= *"\\(.*\\)"/\\1/p' "$f" | head -n 1)
                printf '%s\\t%s\\n' "$(basename "$f" .toml)" "$w"
            done
            printf 'active\\t%s\\n' "$(PATH="$HOME/.local/bin:$PATH" themeux status 2>/dev/null | sed 's/^Active theme: //')"`,
            "sh", picker.themesDir]
        stdout: StdioCollector {
            onStreamFinished: {
                const home = Quickshell.env("HOME")
                const list = []
                let active = ""
                for (const line of text.split("\n")) {
                    const [name, value] = line.split("\t")
                    if (!name) continue
                    if (name === "active") { active = value ?? ""; continue }
                    const path = (value ?? "").replace(/^~(?=\/)/, home)
                    list.push({ name, wallpaper: path ? `file://${path}` : "" })
                }
                picker.activeTheme = active
                picker.themes = list
                // Start on the active theme
                const i = list.findIndex(t => t.name === active)
                grid.currentIndex = Math.max(0, i)
                grid.positionViewAtIndex(grid.currentIndex, GridView.Contain)
            }
        }
    }

    function step(delta: int): void {
        const n = themes.length
        if (n === 0) return
        grid.currentIndex = ((grid.currentIndex + delta) % n + n) % n
    }

    function apply(): void {
        const t = themes[grid.currentIndex]
        const cell = grid.currentItem
        if (!t || !cell) return
        // Reveal from the centre of the selected thumbnail, in global logical px
        // (the bar's window starts at its screen's top-left corner)
        const c = cell.mapToItem(null, cell.width / 2, cell.height / 2)
        const s = picker.screen
        // Detached: the apply restarts quickshell, which would kill a child process.
        // The picker stays open until the transition has frozen the screen; it closes it.
        Quickshell.execDetached(["sh", "-c",
            'qs -p "$1" ipc call transition start "$2" "$3" "$4" "$5" "$6" "$7" >/dev/null 2>&1 || { qs ipc call focus close; PATH="$HOME/.local/bin:$PATH" themeux apply "$5"; }',
            "sh", `${Quickshell.env("HOME")}/.config/quickshell/transition`,
            s?.name ?? "", String(c.x + (s?.x ?? 0)), String(c.y + (s?.y ?? 0)), t.name,
            String(Theme.border1), String(Theme.border2)])
    }

    Keys.onPressed: event => {
        switch (event.key) {
        case Qt.Key_H: step(-1); break
        case Qt.Key_L: step(1); break
        case Qt.Key_K: step(-Theme.themeuxCols); break
        case Qt.Key_J: step(Theme.themeuxCols); break
        case Qt.Key_Return:
        case Qt.Key_Enter: apply(); break
        case Qt.Key_Escape:
        case Qt.Key_Q:
        case Qt.Key_W: Focus.close(); break
        default: return
        }
        event.accepted = true
    }

    GridView {
        id: grid
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: label.top; bottomMargin: 4 }
        clip: true
        interactive: false
        model: picker.themes
        cellWidth: width / Theme.themeuxCols
        cellHeight: (cellWidth - Theme.themeuxThumbGap) * 9 / 16 + Theme.themeuxThumbGap
        highlightFollowsCurrentItem: false
        // Scroll just enough to keep the selection in view
        onCurrentIndexChanged: positionViewAtIndex(currentIndex, GridView.Contain)

        delegate: Item {
            id: cell
            required property var modelData
            required property int index
            readonly property bool selected: index === grid.currentIndex
            readonly property bool active: modelData.name === picker.activeTheme

            width: grid.cellWidth
            height: grid.cellHeight

            Rectangle {
                id: thumb
                anchors { fill: parent; margins: Theme.themeuxThumbGap / 2 }
                radius: 3
                color: Theme.bg
                clip: true

                Image {
                    anchors.fill: parent
                    anchors.margins: 1
                    source: cell.modelData.wallpaper
                    sourceSize { width: 256; height: 144 }   // decode small: wallpapers are huge
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                    opacity: cell.selected ? 1 : 0.55

                    Behavior on opacity { NumberAnimation { duration: 120 } }
                }

                // No wallpaper: just the name
                Text {
                    visible: cell.modelData.wallpaper === ""
                    anchors.centerIn: parent
                    text: cell.modelData.name
                    color: Theme.muted
                    font { family: Theme.font; pixelSize: Theme.podFontSize }
                }
            }

            // Selection frame; the active theme gets a dot
            Rectangle {
                anchors.fill: thumb
                radius: thumb.radius
                color: "transparent"
                border { width: cell.selected ? 2 : 0; color: Theme.accent }
            }
            Rectangle {
                visible: cell.active
                width: 6; height: 6; radius: 3
                anchors { right: thumb.right; top: thumb.top; margins: 4 }
                color: Theme.accent
                border { width: 1; color: Theme.bg }
            }
        }
    }

    // Name of the selected theme
    Text {
        id: label
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: Theme.podHeight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        readonly property var t: picker.themes[grid.currentIndex]
        text: !t ? "No themes in ~/.config/themeux/themes"
            : t.name + (t.name === picker.activeTheme ? "  (active)" : "  enter: apply")
        color: Theme.fg
        font { family: Theme.font; pixelSize: Theme.podFontSize }
    }
}
