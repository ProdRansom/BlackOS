#include "system.h"

#include <QCoreApplication>
#include <QDir>
#include <QProcess>
#include <QStandardPaths>

System::System(const QString &dataDir, QObject *parent)
    : QObject(parent)
    , m_dataDir(dataDir)
{
}

QString System::home() const
{
    return QDir::homePath();
}

QString System::desktopDir() const
{
    return QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
}

QString System::dataDir() const
{
    return m_dataDir;
}

void System::run(const QString &command)
{
    qInfo("run: %s", qUtf8Printable(command));
    QProcess::startDetached(QStringLiteral("/bin/sh"), {QStringLiteral("-c"), command}, QDir::homePath());
}

void System::exec(const QString &command, const QJSValue &callback)
{
    auto *proc = new QProcess(this);
    proc->setWorkingDirectory(QDir::homePath());
    QJSValue cb = callback;
    connect(proc, &QProcess::finished, this, [proc, cb](int exitCode, QProcess::ExitStatus) mutable {
        if (cb.isCallable()) {
            cb.call({QString::fromUtf8(proc->readAllStandardOutput()),
                     QString::fromUtf8(proc->readAllStandardError()),
                     exitCode});
        }
        proc->deleteLater();
    });
    connect(proc, &QProcess::errorOccurred, this, [proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart)
            proc->deleteLater();
    });
    proc->start(QStringLiteral("/bin/sh"), {QStringLiteral("-c"), command});
}

void System::logout()
{
    QCoreApplication::quit();
}
