#include "notifications.h"

#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QTimer>

// reasons from the spec
enum { Expired = 1, Dismissed = 2, ClosedByCall = 3 };
static const int kDefaultTimeout = 6000;
static const int kMaxPopups = 4;

NotificationServer::NotificationServer(QObject *parent)
    : QObject(parent)
{
}

bool NotificationServer::registerService()
{
    QDBusConnection bus = QDBusConnection::sessionBus();
    if (!bus.isConnected())
        return false;
    if (!bus.registerObject(QStringLiteral("/org/freedesktop/Notifications"), this,
                            QDBusConnection::ExportAllSlots | QDBusConnection::ExportAllSignals)) {
        qWarning("notifications: could not register object");
        return false;
    }
    auto reply = bus.interface()->registerService(QStringLiteral("org.freedesktop.Notifications"),
                                                  QDBusConnectionInterface::ReplaceExistingService,
                                                  QDBusConnectionInterface::DontAllowReplacement);
    m_registered = reply.isValid() && reply.value() == QDBusConnectionInterface::ServiceRegistered;
    if (!m_registered)
        qWarning("notifications: another notification server is already running");
    return m_registered;
}

QVariantList NotificationServer::popups() const
{
    QVariantList out;
    const int start = qMax(0, int(m_order.size()) - kMaxPopups);
    for (int i = m_order.size() - 1; i >= start; --i) // newest first
        out.append(m_items.value(m_order.at(i)));
    return out;
}

QStringList NotificationServer::GetCapabilities()
{
    return {QStringLiteral("body"), QStringLiteral("body-markup"), QStringLiteral("actions"),
            QStringLiteral("icon-static"), QStringLiteral("persistence")};
}

QString NotificationServer::GetServerInformation(QString &vendor, QString &version, QString &spec_version)
{
    vendor = QStringLiteral("BlackOS");
    version = QStringLiteral("2.0");
    spec_version = QStringLiteral("1.2");
    return QStringLiteral("BlackOS Notifications");
}

uint NotificationServer::Notify(const QString &app_name, uint replaces_id, const QString &app_icon,
                                const QString &summary, const QString &body, const QStringList &actions,
                                const QVariantMap &hints, int expire_timeout)
{
    const uint id = (replaces_id && m_items.contains(replaces_id)) ? replaces_id : m_nextId++;

    // actions come as [key1, label1, key2, label2, ...]
    QVariantList actionList;
    bool hasDefault = false;
    for (int i = 0; i + 1 < actions.size(); i += 2) {
        if (actions.at(i) == QLatin1String("default")) {
            hasDefault = true;
            continue;
        }
        actionList.append(QVariantMap{{QStringLiteral("key"), actions.at(i)}, {QStringLiteral("label"), actions.at(i + 1)}});
    }

    QString icon = app_icon;
    if (icon.isEmpty())
        icon = hints.value(QStringLiteral("image-path")).toString();
    if (icon.isEmpty())
        icon = hints.value(QStringLiteral("desktop-entry")).toString();
    if (icon.startsWith(QLatin1Char('/')))
        icon.prepend(QStringLiteral("file://"));

    const int urgency = hints.value(QStringLiteral("urgency"), 1).toInt();

    m_items.insert(id, QVariantMap{
        {QStringLiteral("id"), id},
        {QStringLiteral("appName"), app_name},
        {QStringLiteral("icon"), icon},
        {QStringLiteral("summary"), summary},
        {QStringLiteral("body"), body},
        {QStringLiteral("actions"), actionList},
        {QStringLiteral("hasDefault"), hasDefault},
        {QStringLiteral("critical"), urgency >= 2},
    });
    m_order.removeAll(id);
    m_order.append(id);

    // timeout: -1 = our default, 0 = stay until closed; critical ones always stay
    delete m_timers.take(id);
    int timeout = expire_timeout < 0 ? kDefaultTimeout : expire_timeout;
    if (urgency >= 2)
        timeout = 0;
    if (timeout > 0) {
        auto *t = new QTimer(this);
        t->setSingleShot(true);
        connect(t, &QTimer::timeout, this, [this, id] { close(id, Expired); });
        t->start(timeout);
        m_timers.insert(id, t);
    }

    qInfo("notification %u from %s: %s", id, qUtf8Printable(app_name), qUtf8Printable(summary));
    Q_EMIT popupsChanged();
    return id;
}

void NotificationServer::CloseNotification(uint id)
{
    close(id, ClosedByCall);
}

void NotificationServer::dismiss(uint id)
{
    close(id, Dismissed);
}

void NotificationServer::invoke(uint id, const QString &actionKey)
{
    if (!m_items.contains(id))
        return;
    Q_EMIT ActionInvoked(id, actionKey);
    close(id, Dismissed);
}

void NotificationServer::close(uint id, uint reason)
{
    if (!m_items.remove(id))
        return;
    m_order.removeAll(id);
    if (QTimer *t = m_timers.take(id))
        t->deleteLater();
    Q_EMIT NotificationClosed(id, reason);
    Q_EMIT popupsChanged();
}
