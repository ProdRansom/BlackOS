import QtQuick
import org.kde.kirigami as Kirigami

// round picture preview for image files in the orbit
Kirigami.ShadowedImage {
    radius: width / 2
    color: "transparent"
    fillMode: Image.PreserveAspectCrop
    sourceSize.width: 160
    sourceSize.height: 160
    asynchronous: true
}
