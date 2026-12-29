import QtQuick 2.9
import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3

import StreamingPreferences 1.0

NavigableDialog {
    id: pinDialog
    closePolicy: Popup.CloseOnEscape

    property string promptText: qsTr("Enter Connection PIN:")
    property var onVerifiedCallback: null
    property var onCanceledCallback: null
    property bool verified: false

    function prompt(verifiedCb, customPromptText, canceledCb, initialError) {
        if (!StreamingPreferences.hasConnectionPin) {
            if (verifiedCb) {
                verifiedCb()
            }
            return
        }

        onVerifiedCallback = verifiedCb || null
        onCanceledCallback = canceledCb || null
        promptText = customPromptText || qsTr("Enter Connection PIN:")
        verified = false
        pinInput.clear()
        errorLabel.text = initialError || ""
        open()
    }

    function tryUnlock() {
        if (!pinInput.text) {
            errorLabel.text = qsTr("Please enter your PIN.")
            pinInput.forceActiveFocus()
            return
        }

        if (!StreamingPreferences.verifyConnectionPin(pinInput.text)) {
            errorLabel.text = qsTr("Incorrect PIN. Please try again.")
            pinInput.clear()
            pinInput.forceActiveFocus()
            return
        }

        verified = true
        accept()
    }

    onOpened: {
        pinInput.forceActiveFocus()
    }

    onClosed: {
        pinInput.clear()
        errorLabel.text = ""

        var verifiedCb = onVerifiedCallback
        var canceledCb = onCanceledCallback
        var wasVerified = verified

        onVerifiedCallback = null
        onCanceledCallback = null
        verified = false

        if (wasVerified) {
            if (verifiedCb) {
                verifiedCb()
            }
        }
        else if (canceledCb) {
            canceledCb()
        }
    }

    ColumnLayout {
        spacing: 8

        Label {
            text: pinDialog.promptText
            font.bold: true
            wrapMode: Text.Wrap
            Layout.maximumWidth: 320
        }

        TextField {
            id: pinInput
            echoMode: TextInput.Password
            placeholderText: qsTr("PIN")
            Layout.fillWidth: true
            Layout.minimumWidth: 260
            focus: true

            onTextChanged: {
                errorLabel.text = ""
            }

            Keys.onReturnPressed: {
                pinDialog.tryUnlock()
            }

            Keys.onEnterPressed: {
                pinDialog.tryUnlock()
            }
        }

        Label {
            id: errorLabel
            visible: text.length > 0
            color: "#FF6B6B"
            wrapMode: Text.Wrap
            Layout.maximumWidth: 320
        }
    }

    footer: DialogButtonBox {
        Button {
            text: qsTr("OK")
            flat: true
            DialogButtonBox.buttonRole: DialogButtonBox.ActionRole
            onClicked: pinDialog.tryUnlock()
            Keys.onReturnPressed: clicked()
            Keys.onEnterPressed: clicked()
            Keys.onRightPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocus)
            Keys.onLeftPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.TabFocus)
        }

        Button {
            text: qsTr("Cancel")
            flat: true
            DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
            Keys.onReturnPressed: clicked()
            Keys.onEnterPressed: clicked()
            Keys.onRightPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocus)
            Keys.onLeftPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.TabFocus)
        }
    }
}
