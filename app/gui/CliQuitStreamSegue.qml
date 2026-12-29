import QtQuick 2.0
import QtQuick.Controls 2.2

import ComputerManager 1.0
import Session 1.0
import StreamingPreferences 1.0

Item {
    function onSearchingComputer() {
        stageLabel.text = qsTr("Establishing connection to PC...")
    }

    function onQuittingApp() {
        stageLabel.text = qsTr("Quitting app...")
    }

    function onFailure(message) {
        errorDialog.text = message
        errorDialog.open()
    }

    function startLauncher() {
        stageRow.visible = true
        launcher.searchingComputer.connect(onSearchingComputer)
        launcher.quittingApp.connect(onQuittingApp)
        launcher.failed.connect(onFailure)
        launcher.execute(ComputerManager)
    }

    StackView.onActivated: {
        if (!launcher.isExecuted()) {
            toolBar.visible = false

            if (!cliPinVerified && StreamingPreferences.hasConnectionPin) {
                stageRow.visible = false
                connectionPinDialog.prompt(function() {
                    startLauncher()
                }, qsTr("Enter Connection PIN:"), function() {
                    Qt.quit()
                }, cliPinError)
            }
            else {
                startLauncher()
            }
        }
    }

    Row {
        id: stageRow
        anchors.centerIn: parent
        spacing: 5

        BusyIndicator {
            id: stageSpinner
            running: visible
        }

        Label {
            id: stageLabel
            height: stageSpinner.height
            font.pointSize: 20
            verticalAlignment: Text.AlignVCenter

            wrapMode: Text.Wrap
        }
    }

    ConnectionPinDialog {
        id: connectionPinDialog
    }

    ErrorMessageDialog {
        id: errorDialog

        onClosed: {
            Qt.quit()
        }
    }
}
