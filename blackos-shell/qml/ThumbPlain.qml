import QtQuick

// fallback preview if the rounded version is unavailable
Image {
    fillMode: Image.PreserveAspectCrop
    sourceSize.width: 160
    sourceSize.height: 160
    asynchronous: true
    scale: 0.75
}
