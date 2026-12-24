// BlackOS notification server.
// Implements org.freedesktop.Notifications, the standard every Linux app uses
// to show a popup, and hands the active popups to QML.
#pragma once

#include <QDBusContext>
#include <QHash>
#include <QObject>
#include <QStringList>
#include <QVariantList>
#include <QVariantMap>

class QTimer;

class NotificationServer : public QObject, protected QDBusContext
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.freedesktop.Notifications")
    Q_PROPERTY(QVariantList popups READ popups NOTIFY popupsChanged)
    Q_PROPERTY(bool registered READ registered CONSTANT)

public:
    explicit NotificationServer(QObject *parent = nullptr);
    bool registerService();
    bool registered() const { return m_registered; }
    QVariantList popups() const;

    // called from QML
    Q_INVOKABLE void dismiss(uint id);                       // user closed it
    Q_INVOKABLE void invoke(uint id, const QString &actionKey); // user clicked an action

public Q_SLOTS: // exported on D-Bus
    QStringList GetCapabilities();
    uint Notify(const QString &app_name, uint replaces_id, const QString &app_icon,
                const QString &summary, const QString &body, const QStringList &actions,
                const QVariantMap &hints, int expire_timeout);
    void CloseNotification(uint id);
    QString GetServerInformation(QString &vendor, QString &version, QString &spec_version);

Q_SIGNALS:
    void NotificationClosed(uint id, uint reason);
    void ActionInvoked(uint id, const QString &action_key);
    void popupsChanged();

private:
    void close(uint id, uint reason);
    QList<uint> m_order;               // newest last
    QHash<uint, QVariantMap> m_items;
    QHash<uint, QTimer *> m_timers;
    uint m_nextId = 1;
    bool m_registered = false;
};
