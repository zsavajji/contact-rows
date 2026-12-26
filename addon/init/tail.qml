
    Container {
        id: others
        horizontalAlignment: HorizontalAlignment.Fill
    }
    // Here and not in a file of its own: Contacts finds no QML type that isn't in its .assets.index, and one it can't find empties the page.
    attachedObjects: ComponentDefinition {
        id: rowDefinition
        Container {
            id: row
            property variant spec: rows.next
            property bool armed: false
            property bool known: false
            property string hidden: ""
            visible: armed && known && (spec.under == "message" ? rows.message : rows.call) && hidden.indexOf(rows.key) < 0
            horizontalAlignment: HorizontalAlignment.Fill
            layout: DockLayout {
            }
            attachedObjects: Invocation {
                id: invocation
                query {
                    invokeTargetId: row.spec.target
                    // Contacts runs in both perimeters: without one the system refuses the invocation (BadRequest). As in ContactList.qml.
                    perimeter: SecurityPerimeter.Personal
                    invokeActionId: "bb.action.SHARE" // an app's own action finds no target from here
                    mimeType: "text/vcard"
                    data: row.spec.data.split("%n").join("" + item.value)
                    onQueryChanged: invocation.query.updateQuery()
                }
                // Only with a target to take it: no row for an app that is gone.
                onArmed: row.armed = true
            }
            Container {
                minHeight: ui.du(10.5)
                leftPadding: ui.du(2)
                rightPadding: ui.du(2)
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                ImageView {
                    imageSource: row.spec.icon ? "file://" + row.spec.icon : ""
                    verticalAlignment: VerticalAlignment.Center
                    minHeight: ui.sdu(8)
                    maxHeight: ui.sdu(8)
                    minWidth: ui.sdu(8)
                    maxWidth: ui.sdu(8)
                    rightMargin: ui.du(2)
                }
                Container {
                    leftPadding: ui.du(2)
                    verticalAlignment: VerticalAlignment.Center
                    Label {
                        text: item.value
                        textStyle.base: SystemDefaults.TextStyles.TitleText
                        textStyle.color: item.navigation.wantsHighlight ? ui.palette.textOnPrimaryDark : SystemDefaults.Paints.defaultText
                        bottomMargin: 0
                    }
                    Label {
                        text: row.spec.title
                        textFormat: TextFormat.Plain
                        textStyle.base: SystemDefaults.TextStyles.BodyText
                        textStyle.color: item.navigation.wantsHighlight ? ui.palette.secondaryTextOnPrimaryDark : ui.palette.secondaryTextOnPlain
                        topMargin: 0
                    }
                }
            }
            // Over the whole row: a stock button keeps the tap, as in JoynNumber.qml. A TapHandler's would reach the list too, which calls.
            // An ImageButton: a Button draws its grey face even when Plain, and stays shorter than the row.
            ImageButton {
                defaultImageSource: "asset:///images/contactrows_tap.png"
                pressedImageSource: "asset:///images/contactrows_tap_pressed.png"
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                preferredWidth: 1440
                minHeight: ui.du(10.5)
                preferredHeight: ui.du(10.5)
                accessibility.name: row.spec.title
                onClicked: {
                    console.log("contact-rows: tap on " + row.spec.title);
                    invocation.trigger("bb.action.SHARE");
                }
            }
            Divider {
                verticalAlignment: VerticalAlignment.Top
            }
        }
    }
}
