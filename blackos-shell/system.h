// System: the small bridge between the black hole (QML) and Linux.
// It runs commands and reports their output back to QML.
#pragma once

#include <QJSValue>
#include <QObject>
#include <QString>

class System : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString home READ home CONSTANT)
    Q_PROPERTY(QString desktopDir READ desktopDir CONSTANT)
    Q_PROPERTY(QString dataDir READ dataDir CONSTANT)

public:
    explicit System(const QString &dataDir, QObject *parent = nullptr);

    QString home() const;
    QString desktopDir() const;
    QString dataDir() const;

    // Start a command and forget about it (apps, settings, etc.)
    Q_INVOKABLE void run(const QString &command);
    // Run a command and call callback(stdout, stderr, exitCode) when it finishes
    Q_INVOKABLE void exec(const QString &command, const QJSValue &callback);
    // End the BlackOS session (back to the login screen)
    Q_INVOKABLE void logout();

private:
    QString m_dataDir;
};
