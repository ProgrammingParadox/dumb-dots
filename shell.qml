import Quickshell // for PanelWindow
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick // for Text
import QtQuick.Layouts
import QtQuick.Controls

ShellRoot {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: root
            required property var modelData
            screen: modelData

            readonly property var barMonitor: Hyprland.monitorFor(root.screen)
            readonly property var barWorkspaces: {
                const monitor = root.barMonitor;
                if (!monitor) return [];

                return Array.from(Hyprland.workspaces.values).filter(
                    ws => ws.id > 0 && ws.monitor === monitor
                );
            }

            anchors {
                top: true
                left: true
                // right: true
                bottom: true
            }

            property int gapSize: 5
            margins {
                top: gapSize
                left: gapSize
                // right: gapSize
                bottom: gapSize
            }
            property color colBg: "#000000"
            property color colFg: "#ffffff"
            property color colMuted: "#333"
            property color colCyan: "#0db9d7"
            property color colBlue: "#7aa2f7"
            property color colYellow: "#e0af68"
            property string fontFamily: "Iosevka Nerd Font"
            property int fontSize: 14

            implicitWidth: 30
            color: "transparent"

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.5)

                border {
                    // color: root.colMuted
                    color: root.colFg
                    width: 2
                }

                ColumnLayout {
                    anchors {
                        fill: parent

                        topMargin: 10
                        bottomMargin: 5
                    }

                    Repeater {
                        model: root.barWorkspaces



                        Text {
                            required property var modelData
                            readonly property var workspace: modelData
                            readonly property bool isActive: workspace.active
                            readonly property bool isOccupied: workspace.toplevels.values.length > 0

                            text: ((workspace.id - 1) % 9) + 1
                            color: isActive ? "#EEEEEE" : (isOccupied ? root.colBlue : root.colMuted)

                            Layout.alignment: Qt.AlignCenter

                            MouseArea {
                                anchors.fill: parent
                                onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + workspace.id + " })")
                            }

                            font {
                                family: root.fontFamily
                                pixelSize: root.fontSize
                                bold: true
                            }
                        }
                    }

                    Text {
                        text: "M"
                        Layout.alignment: Qt.AlignCenter

                        readonly property var scratchpad: Array.from(Hyprland.workspaces.values)
                            .find(ws => ws.name === "special:magic")

                        readonly property bool scratchpadOpenHere:
                            root.barMonitor?.lastIpcObject?.specialWorkspace?.name === "special:magic"

                        color: scratchpadOpenHere ? "#EEEEEE"
                            : (scratchpad && scratchpad.toplevels.values.length > 0
                                ? root.colBlue
                                : root.colMuted)

                        Connections {
                            target: Hyprland

                            function onRawEvent(event) {
                                if (event.name === "activespecial")
                                    Hyprland.refreshMonitors();
                            }
                        }

                        font {
                            family: root.fontFamily
                            pixelSize: root.fontSize
                            bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: !!root.barMonitor && !!parent.scratchpad

                            onClicked: {
                                const monitor = root.barMonitor;
                                if (!monitor.focused)
                                    Hyprland.dispatch("hl.dsp.focus({ monitor = " + monitor.id + " })");

                                Hyprland.dispatch('hl.dsp.workspace.toggle_special("magic")');
                            }
                        }
                    }

                    Item {
                        Layout.fillHeight: true
                    }

                    Text {
                        id: clock
                        color: root.colFg

                        font {
                            family: root.fontFamily
                            pixelSize: root.fontSize
                            bold: true
                        }

                        Layout.alignment: Qt.AlignCenter
                        text: Qt.formatDateTime(new Date(), "hh\nmm AP").replace(/ (am|pm)/i, "")

                        Timer {
                            interval: 1000
                            running: true
                            repeat: true
                            onTriggered: clock.text = Qt.formatDateTime(new Date(), "hh\nmm AP").replace(/ (am|pm)/i, "")
                        }
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignCenter

                        // width: parent.width // thickness
                        width: 12
                        height: 2 // match parent height or set a fixed value
                        color: root.colFg // line color
                    }

                    Button {
                        id: iconButton
                        background: Rectangle {
                            color: "transparent"
                        }

                        Layout.alignment: Qt.AlignCenter

                        // Set the path to your icon image
                        icon.source: "icons/NixOS.png"

                        display: AbstractButton.IconOnly

                        // Optional: Customize dimensions and color
                        icon.width: 18
                        icon.height: 18
                        // icon.color: "white"
                        icon.color: "transparent"

                        onClicked: Quickshell.execDetached(["powermenu"])
                    }
                }
            }
        }
    }
}
