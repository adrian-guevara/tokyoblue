// Pure Qt6 TokyoNight Night SDDM Theme
// Zero external dependencies (no QtQuick.Controls, no GraphicalEffects)
import QtQuick

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: config.bg || "#1a1b26"

    // Palette and geometry bindings from theme.conf
    readonly property string fontFamily: config.fontFamily || "JetBrainsMono Nerd Font"
    readonly property int baseFontSize: parseInt(config.fontSize) || 11
    readonly property int borderPx: parseInt(config.borderWidth) || 2

    readonly property color cBg: config.bg || "#1a1b26"
    readonly property color cBgDark: config.bgDark || "#16161e"
    readonly property color cBgCard: config.bgCard || "#cc16161e"
    readonly property color cBgHighlight: config.bgHighlight || "#292e42"
    readonly property color cBorderDim: config.borderDim || "#414868"
    readonly property color cComment: config.comment || "#565f89"
    readonly property color cFgDark: config.fgDark || "#a9b1d6"
    readonly property color cFg: config.fg || "#c0caf5"
    readonly property color cAccent: config.accent || "#7aa2f7"
    readonly property color cCyan: config.cyan || "#7dcfff"
    readonly property color cMagenta: config.magenta || "#bb9af7"
    readonly property color cYellow: config.yellow || "#e0af68"
    readonly property color cRed: config.red || "#f7768e"

    // Runtime state
    property int currentSessionIndex: (sessionModel && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property string errorMessage: ""
    property bool isLoggingIn: false
    property var now: new Date()

    function performLogin() {
        if (isLoggingIn || userInput.text.trim() === "") {
            return
        }
        errorMessage = ""
        isLoggingIn = true
        sddm.login(userInput.text.trim(), passwordInput.text, currentSessionIndex)
    }

    function cycleSession() {
        if (sessionRepeater.count > 0) {
            currentSessionIndex = (currentSessionIndex + 1) % sessionRepeater.count
        }
    }

    // Live clock updater
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    // SDDM authentication signal handlers
    Connections {
        target: sddm
        function onLoginFailed() {
            root.isLoggingIn = false
            root.errorMessage = "Authentication failed"
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
        function onLoginSucceeded() {
            root.isLoggingIn = false
            root.errorMessage = ""
        }
    }

    // Vector wallpaper background rasterized at native screen dimensions
    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background || "wallpaper.svg"
        sourceSize.width: root.width
        sourceSize.height: root.height
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        cache: true
        smooth: true
    }

    // Subtle dark overlay for consistent text contrast
    Rectangle {
        anchors.fill: parent
        color: "#4416161e"
    }

    // Hidden helper to read session names from SDDM C++ model roles in Qt6
    Item {
        id: sessionHelper
        visible: false

        Repeater {
            id: sessionRepeater
            model: sessionModel
            delegate: Item {
                readonly property string itemName: model.name || ""
            }
        }

        function resolveName(idx) {
            if (idx >= 0 && idx < sessionRepeater.count) {
                var item = sessionRepeater.itemAt(idx)
                if (item && item.itemName !== "") {
                    return item.itemName
                }
            }
            return "Wayland"
        }
    }

    // Top bar: Hostname on the left, Date and Clock on the right
    Item {
        id: topBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 24
        height: 40

        Rectangle {
            height: 36
            width: hostLabel.implicitWidth + 28
            color: root.cBgDark
            border.width: root.borderPx
            border.color: root.cBorderDim
            radius: 0

            Text {
                id: hostLabel
                anchors.centerIn: parent
                text: sddm.hostName ? sddm.hostName : "wayblue"
                color: root.cCyan
                font.family: root.fontFamily
                font.pointSize: root.baseFontSize
                font.bold: true
            }
        }

        Rectangle {
            anchors.right: parent.right
            height: 36
            width: clockRow.implicitWidth + 28
            color: root.cBgDark
            border.width: root.borderPx
            border.color: root.cBorderDim
            radius: 0

            Row {
                id: clockRow
                anchors.centerIn: parent
                spacing: 12

                Text {
                    text: Qt.formatDate(root.now, "yyyy-MM-dd")
                    color: root.cFgDark
                    font.family: root.fontFamily
                    font.pointSize: root.baseFontSize
                }

                Text {
                    text: "|"
                    color: root.cComment
                    font.family: root.fontFamily
                    font.pointSize: root.baseFontSize
                }

                Text {
                    text: Qt.formatTime(root.now, "HH:mm:ss")
                    color: root.cAccent
                    font.family: root.fontFamily
                    font.pointSize: root.baseFontSize
                    font.bold: true
                }
            }
        }
    }

    // Center Login Card (Sway / Rofi sharp 2px geometry)
    Rectangle {
        id: loginCard
        width: 420
        height: cardColumn.implicitHeight + 56
        anchors.centerIn: parent
        color: root.cBgCard
        border.width: root.borderPx
        border.color: root.errorMessage !== "" ? root.cRed : root.cAccent
        radius: 0

        Column {
            id: cardColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 28
            spacing: 18

            // Section header
            Row {
                width: parent.width
                spacing: 10

                Rectangle {
                    width: 4
                    height: headerText.implicitHeight
                    color: root.cAccent
                    radius: 0
                }

                Text {
                    id: headerText
                    text: "AUTHENTICATION"
                    color: root.cFg
                    font.family: root.fontFamily
                    font.pointSize: root.baseFontSize + 2
                    font.bold: true
                    font.letterSpacing: 1.5
                }
            }

            // Username field
            Column {
                width: parent.width
                spacing: 6

                Text {
                    text: "USER"
                    color: userInput.activeFocus ? root.cAccent : root.cFgDark
                    font.family: root.fontFamily
                    font.pointSize: root.baseFontSize - 1
                    font.bold: true
                }

                Rectangle {
                    width: parent.width
                    height: 42
                    color: root.cBgDark
                    border.width: root.borderPx
                    border.color: userInput.activeFocus ? root.cAccent : root.cBorderDim
                    radius: 0

                    TextInput {
                        id: userInput
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        verticalAlignment: TextInput.AlignVCenter
                        text: (userModel && userModel.lastUser) ? userModel.lastUser : ""
                        color: root.cFg
                        selectionColor: root.cBgHighlight
                        selectedTextColor: root.cFg
                        font.family: root.fontFamily
                        font.pointSize: root.baseFontSize
                        clip: true
                        KeyNavigation.tab: passwordInput
                        KeyNavigation.backtab: loginButton

                        Keys.onReturnPressed: passwordInput.forceActiveFocus()
                        Keys.onEnterPressed: passwordInput.forceActiveFocus()
                        Keys.onPressed: function(event) {
                            if (event.key === Qt.Key_F2) {
                                root.cycleSession()
                                event.accepted = true
                            } else if (event.key === Qt.Key_F10 && sddm.canSuspend) {
                                sddm.suspend()
                                event.accepted = true
                            } else if (event.key === Qt.Key_F11 && sddm.canReboot) {
                                sddm.reboot()
                                event.accepted = true
                            } else if (event.key === Qt.Key_F12 && sddm.canPowerOff) {
                                sddm.powerOff()
                                event.accepted = true
                            }
                        }
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: "username"
                        color: root.cComment
                        font.family: root.fontFamily
                        font.pointSize: root.baseFontSize
                        visible: userInput.text.length === 0 && !userInput.activeFocus
                    }
                }
            }

            // Password field
            Column {
                width: parent.width
                spacing: 6

                Row {
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "PASSWORD"
                        color: passwordInput.activeFocus ? root.cAccent : root.cFgDark
                        font.family: root.fontFamily
                        font.pointSize: root.baseFontSize - 1
                        font.bold: true
                    }

                    Text {
                        text: "[CAPS LOCK]"
                        color: root.cYellow
                        font.family: root.fontFamily
                        font.pointSize: root.baseFontSize - 2
                        font.bold: true
                        visible: keyboard && keyboard.capsLock
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 42
                    color: root.cBgDark
                    border.width: root.borderPx
                    border.color: root.errorMessage !== ""
                                  ? root.cRed
                                  : (passwordInput.activeFocus ? root.cAccent : root.cBorderDim)
                    radius: 0

                    TextInput {
                        id: passwordInput
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        color: root.cFg
                        selectionColor: root.cBgHighlight
                        selectedTextColor: root.cFg
                        font.family: root.fontFamily
                        font.pointSize: root.baseFontSize
                        clip: true
                        focus: true
                        KeyNavigation.tab: loginButton
                        KeyNavigation.backtab: userInput

                        onTextChanged: {
                            if (root.errorMessage !== "" && text.length > 0) {
                                root.errorMessage = ""
                            }
                        }

                        Keys.onReturnPressed: root.performLogin()
                        Keys.onEnterPressed: root.performLogin()
                        Keys.onPressed: function(event) {
                            if (event.key === Qt.Key_F2) {
                                root.cycleSession()
                                event.accepted = true
                            } else if (event.key === Qt.Key_F10 && sddm.canSuspend) {
                                sddm.suspend()
                                event.accepted = true
                            } else if (event.key === Qt.Key_F11 && sddm.canReboot) {
                                sddm.reboot()
                                event.accepted = true
                            } else if (event.key === Qt.Key_F12 && sddm.canPowerOff) {
                                sddm.powerOff()
                                event.accepted = true
                            }
                        }
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: "••••••••"
                        color: root.cComment
                        font.family: root.fontFamily
                        font.pointSize: root.baseFontSize
                        visible: passwordInput.text.length === 0 && !passwordInput.activeFocus
                    }
                }
            }

            // Authentication status / error feedback
            Text {
                width: parent.width
                visible: root.errorMessage !== "" || root.isLoggingIn
                text: root.isLoggingIn ? "Authenticating..." : root.errorMessage
                color: root.isLoggingIn ? root.cCyan : root.cRed
                font.family: root.fontFamily
                font.pointSize: root.baseFontSize - 1
                elide: Text.ElideRight
            }

            // Submit button
            Rectangle {
                id: loginButton
                width: parent.width
                height: 42
                radius: 0
                focus: false
                KeyNavigation.tab: userInput
                KeyNavigation.backtab: passwordInput
                color: (loginMouse.containsMouse || activeFocus) ? root.cBgHighlight : root.cBgDark
                border.width: root.borderPx
                border.color: (loginMouse.containsMouse || activeFocus) ? root.cAccent : root.cBorderDim

                Text {
                    anchors.centerIn: parent
                    text: root.isLoggingIn ? "WAIT..." : "LOGIN  [ENTER]"
                    color: (loginMouse.containsMouse || loginButton.activeFocus) ? root.cAccent : root.cFg
                    font.family: root.fontFamily
                    font.pointSize: root.baseFontSize
                    font.bold: true
                }

                Keys.onReturnPressed: root.performLogin()
                Keys.onEnterPressed: root.performLogin()

                MouseArea {
                    id: loginMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.performLogin()
                }
            }
        }
    }

    // Bottom Bar: Session selector on the left, Power actions on the right
    Item {
        id: bottomBar
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 24
        height: 38

        Rectangle {
            id: sessionBox
            height: 38
            width: sessionText.implicitWidth + 28
            color: sessionMouse.containsMouse ? root.cBgHighlight : root.cBgDark
            border.width: root.borderPx
            border.color: sessionMouse.containsMouse ? root.cAccent : root.cBorderDim
            radius: 0

            Text {
                id: sessionText
                anchors.centerIn: parent
                text: "SESSION [F2]: " + sessionHelper.resolveName(root.currentSessionIndex)
                color: root.cFg
                font.family: root.fontFamily
                font.pointSize: root.baseFontSize - 1
            }

            MouseArea {
                id: sessionMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.cycleSession()
            }
        }

        Row {
            anchors.right: parent.right
            spacing: 12

            Rectangle {
                visible: sddm.canSuspend
                height: 38
                width: suspendLabel.implicitWidth + 24
                color: suspendMouse.containsMouse ? root.cBgHighlight : root.cBgDark
                border.width: root.borderPx
                border.color: suspendMouse.containsMouse ? root.cMagenta : root.cBorderDim
                radius: 0

                Text {
                    id: suspendLabel
                    anchors.centerIn: parent
                    text: "SUSPEND [F10]"
                    color: suspendMouse.containsMouse ? root.cMagenta : root.cFgDark
                    font.family: root.fontFamily
                    font.pointSize: root.baseFontSize - 1
                }

                MouseArea {
                    id: suspendMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.suspend()
                }
            }

            Rectangle {
                visible: sddm.canReboot
                height: 38
                width: rebootLabel.implicitWidth + 24
                color: rebootMouse.containsMouse ? root.cBgHighlight : root.cBgDark
                border.width: root.borderPx
                border.color: rebootMouse.containsMouse ? root.cYellow : root.cBorderDim
                radius: 0

                Text {
                    id: rebootLabel
                    anchors.centerIn: parent
                    text: "REBOOT [F11]"
                    color: rebootMouse.containsMouse ? root.cYellow : root.cFgDark
                    font.family: root.fontFamily
                    font.pointSize: root.baseFontSize - 1
                }

                MouseArea {
                    id: rebootMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.reboot()
                }
            }

            Rectangle {
                visible: sddm.canPowerOff
                height: 38
                width: powerLabel.implicitWidth + 24
                color: powerMouse.containsMouse ? root.cBgHighlight : root.cBgDark
                border.width: root.borderPx
                border.color: powerMouse.containsMouse ? root.cRed : root.cBorderDim
                radius: 0

                Text {
                    id: powerLabel
                    anchors.centerIn: parent
                    text: "POWEROFF [F12]"
                    color: powerMouse.containsMouse ? root.cRed : root.cFgDark
                    font.family: root.fontFamily
                    font.pointSize: root.baseFontSize - 1
                }

                MouseArea {
                    id: powerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.powerOff()
                }
            }
        }
    }

    Component.onCompleted: {
        if (userInput.text.length === 0) {
            userInput.forceActiveFocus()
        } else {
            passwordInput.forceActiveFocus()
        }
    }
}
