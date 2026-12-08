import Quickshell // for PanelWindow
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick // for Text
import QtQuick.Layouts
import QtQuick.Controls

PanelWindow {
    id: root
    anchors {
        top: true
        left: true
        // right: true
        bottom: true
    }

    property int gapSize: 10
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
                model: 9

                Text {
                    property var ws: Hyprland.workspaces.values.find(w => w.id === index + 1)
                    property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)

                    text: index + 1
                    color: isActive ? "#EEEEEE" : (ws ? "#7aa2f7" : root.colMuted)

                    Layout.alignment: Qt.AlignCenter

                    MouseArea {
                        anchors.fill: parent
                        onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${index + 1} })`)
                    }

                    font {
                        family: root.fontFamily
                        pixelSize: root.fontSize
                        bold: true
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

                onClicked: Quickshell.execDetached(["sh", "-c", "wlogout"])
            }
        }
    }
}
