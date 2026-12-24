import QtQuick
import calamares.slideshow 1.0

// Installer slideshow: BlackOS slides, changing every 6 seconds.
Presentation {
    id: presentation

    Timer {
        interval: 6000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide { Image { anchors.fill: parent; source: "slide1.png"; fillMode: Image.PreserveAspectFit } }
    Slide { Image { anchors.fill: parent; source: "slide2.png"; fillMode: Image.PreserveAspectFit } }
    Slide { Image { anchors.fill: parent; source: "slide3.png"; fillMode: Image.PreserveAspectFit } }
    Slide { Image { anchors.fill: parent; source: "slide4.png"; fillMode: Image.PreserveAspectFit } }
    Slide { Image { anchors.fill: parent; source: "slide5.png"; fillMode: Image.PreserveAspectFit } }
    Slide { Image { anchors.fill: parent; source: "slide6.png"; fillMode: Image.PreserveAspectFit } }
    Slide { Image { anchors.fill: parent; source: "slide7.png"; fillMode: Image.PreserveAspectFit } }

    function onActivate() { presentation.currentSlide = 0 }
    function onLeave() { }
}
