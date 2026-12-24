// blackos-shell: the BlackOS desktop.
// Opens one full-screen surface behind all windows and loads the black hole into it.
#include "notifications.h"
#include "system.h"

#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

static QString findDataDir()
{
    const QString appDir = QCoreApplication::applicationDirPath();
    const QStringList candidates = {
        qEnvironmentVariable("BLACKOS_SHELL_DATA"),           // manual override
        appDir + QStringLiteral("/../qml"),                    // running from the build folder
        appDir + QStringLiteral("/../share/blackos-shell/qml") // installed
    };
    for (const QString &dir : candidates) {
        if (!dir.isEmpty() && QFileInfo::exists(dir + QStringLiteral("/Shell.qml")))
            return QDir(dir).canonicalPath();
    }
    return QString();
}

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("blackos-shell"));
    app.setOrganizationName(QStringLiteral("BlackOS"));
    app.setDesktopFileName(QStringLiteral("org.blackos.shell"));
    app.setQuitOnLastWindowClosed(false);

    const QString dataDir = findDataDir();
    if (dataDir.isEmpty()) {
        qCritical("blackos-shell: could not find Shell.qml");
        return 1;
    }

    System sys(dataDir);
    NotificationServer notifs;
    notifs.registerService();
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("Sys"), &sys);
    engine.rootContext()->setContextProperty(QStringLiteral("Notifs"), &notifs);
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.load(QUrl::fromLocalFile(dataDir + QStringLiteral("/Shell.qml")));

    // Background helpers a desktop normally provides, started inside our session
    // (only when running as the real session, not while testing inside another desktop)
    if (qEnvironmentVariable("XDG_SESSION_DESKTOP") == QStringLiteral("BlackOS")) {
        // share our session's environment with systemd, then start the usual login items:
        // XDG autostart (polkit agent, VirtualBox clipboard, Bluetooth...), power management, KDE daemon
        sys.run(QStringLiteral("dbus-update-activation-environment --systemd --all; "
                               "systemctl --user start xdg-desktop-autostart.target; "
                               "systemctl --user start plasma-powerdevil.service; "
                               "command -v kded6 >/dev/null && exec kded6"));
    }
    return app.exec();
}
