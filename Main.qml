import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

ApplicationWindow {
    visible: true
    width: 1200
    height: 750

    title: "🌿 Notes Garden"

    Material.theme: Material.Light
    Material.accent: Material.Green

    property var notesList: []
    property var favorites: []

    property string currentTheme: "Lavender"
    property string saveStatus: ""

    function refreshNotes() {
        notesList = backend.getNotes()
        favorites = backend.getFavorites()
    }

    Component.onCompleted: refreshNotes()

    Timer {
        id: autoSaveTimer

        interval: 2000
        repeat: false

        onTriggered: {

            if (titleField.text.trim().length > 0) {

                backend.saveNote(
                            titleField.text,
                            noteArea.text)

                refreshNotes()

                saveStatus = "✓ Auto Saved"
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {

            Layout.preferredWidth: 340
            Layout.fillHeight: true

            color:
                currentTheme === "Lavender"
                ? "#E7E1F2"
                : currentTheme === "Sage"
                  ? "#DCE8D5"
                  : "#DCEAF7"

            ColumnLayout {

                anchors.fill: parent
                anchors.margins: 15
                spacing: 12

                Label {
                    text: "🌿 Notes Garden"
                    font.pixelSize: 24
                    font.bold: true
                    color: "#4B4360"
                }

                ComboBox {

                    Layout.fillWidth: true

                    model: [
                        "Lavender",
                        "Sage",
                        "Sky"
                    ]

                    onCurrentTextChanged: {
                        currentTheme = currentText
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    radius: 10
                    color: "#FFFFFF"
                    border.color: "#DDD6F3"

                    Column {
                        anchors.fill: parent
                        anchors.margins: 10

                        Label {
                            text: "📊 Statistics"
                            font.bold: true
                        }

                        Label {
                            text: "📝 Notes: " + notesList.length
                        }

                        Label {
                            text: "⭐ Favorites: " + favorites.length
                        }
                    }

                    implicitHeight: 90
                }

                TextField {
                    id: searchField
                    placeholderText: "🔍 Search Notes..."
                    Layout.fillWidth: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#DDD6F3"
                }

                ScrollView {

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ListView {

                        model: notesList
                        spacing: 6

                        delegate: Rectangle {

                            width: ListView.view.width
                            height: 60
                            radius: 12

                            visible:
                                modelData.toLowerCase()
                                .includes(
                                    searchField.text.toLowerCase())

                            color:
                                mouseArea.containsMouse
                                ? (
                                      currentTheme === "Lavender"
                                      ? "#CDB4DB"
                                      : currentTheme === "Sage"
                                        ? "#A8D5BA"
                                        : "#BFD7EA"
                                  )
                                : "#FFFFFF"

                            border.color: "#DDD6F3"
                            border.width: 1

                            Behavior on color {
                                ColorAnimation {
                                    duration: 180
                                }
                            }

                            MouseArea {

                                id: mouseArea

                                anchors.fill: parent
                                hoverEnabled: true

                                onClicked: {

                                    titleField.text = modelData

                                    noteArea.text =
                                            backend.loadNote(modelData)
                                }
                            }

                            Row {

                                anchors.left: parent.left
                                anchors.leftMargin: 15
                                anchors.verticalCenter:
                                    parent.verticalCenter

                                spacing: 10

                                Label {

                                    text:
                                        favorites.indexOf(modelData) >= 0
                                        ? "⭐"
                                        : "📝"

                                    font.pixelSize: 18
                                }

                                Label {
                                    text: modelData
                                }
                            }

                            Button {

                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                anchors.verticalCenter:
                                    parent.verticalCenter

                                text:
                                    favorites.indexOf(modelData) >= 0
                                    ? "★"
                                    : "☆"

                                onClicked: {

                                    backend.toggleFavorite(
                                                modelData)

                                    refreshNotes()
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {

            Layout.fillWidth: true
            Layout.fillHeight: true

            color:
                currentTheme === "Lavender"
                ? "#F8F7FC"
                : currentTheme === "Sage"
                  ? "#F4F8F2"
                  : "#F4F9FD"

            ColumnLayout {

                anchors.fill: parent
                anchors.margins: 20
                spacing: 15

                Label {
                    text: "Title"
                    font.bold: true
                }

                TextField {
                    id: titleField

                    placeholderText: "Enter note title"

                    Layout.fillWidth: true
                }

                Label {
                    text: "Content"
                    font.bold: true
                }

                Rectangle {

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    radius: 14

                    color: "#FFFFFF"

                    border.color: "#DDD6F3"
                    border.width: 1

                    TextArea {

                        id: noteArea

                        anchors.fill: parent
                        anchors.margins: 10

                        wrapMode: TextArea.Wrap

                        background: null

                        onTextChanged: {

                            saveStatus = "Typing..."

                            autoSaveTimer.restart()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#DDD6F3"
                }

                RowLayout {

                    Button {

                        text: "➕ New"

                        onClicked: {

                            titleField.text = ""
                            noteArea.text = ""
                        }
                    }

                    Button {

                        text: "💾 Save"

                        onClicked: {

                            backend.saveNote(
                                        titleField.text,
                                        noteArea.text)

                            refreshNotes()

                            saveStatus = "✓ Saved"
                        }
                    }

                    Button {

                        text: "🗑 Delete"

                        onClicked: {

                            backend.deleteNote(
                                        titleField.text)

                            titleField.text = ""
                            noteArea.text = ""

                            refreshNotes()
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {

                        radius: 12
                        color: "#FFFFFF"

                        border.color: "#DDD6F3"

                        implicitWidth: 140
                        implicitHeight: 36

                        Label {

                            anchors.centerIn: parent

                            text:
                                noteArea.text.trim().length === 0
                                ? "Words: 0"
                                : "Words: "
                                  + noteArea.text.trim()
                                  .split(/\s+/).length
                        }
                    }

                    Label {
                        text: saveStatus
                        font.italic: true
                    }
                }
            }
        }
    }
}