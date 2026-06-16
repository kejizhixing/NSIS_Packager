#include "updatechecker.h"
#include <QNetworkAccessManager>
#include <QNetworkRequest>
#include <QNetworkReply>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QEventLoop>
#include <QTimer>
#include <QRegularExpression>

UpdateChecker::UpdateChecker(const QString& currentVersion, QObject* parent)
    : QThread(parent), m_currentVersion(currentVersion)
{
}

void UpdateChecker::run()
{
    QNetworkAccessManager* manager = nullptr;
    QNetworkReply* reply = nullptr;

    try {
        manager = new QNetworkAccessManager();
        QNetworkRequest request(QUrl("https://api.github.com/repos/kejizhixing/NSIS_Packager/releases"));
        request.setRawHeader("User-Agent", "NSIS_Packager");

        reply = manager->get(request);

        QEventLoop loop;
        QTimer::singleShot(10000, &loop, &QEventLoop::quit);
        QObject::connect(reply, &QNetworkReply::finished, &loop, &QEventLoop::quit);
        loop.exec();

        if (reply->error() != QNetworkReply::NoError) {
            emit checkError("网络错误: " + reply->errorString());
            if (reply) reply->deleteLater();
            if (manager) delete manager;
            return;
        }

        QByteArray response = reply->readAll();

        if (reply) {
            reply->deleteLater();
            reply = nullptr;
        }
        if (manager) {
            delete manager;
            manager = nullptr;
        }

        QJsonDocument doc = QJsonDocument::fromJson(response);
        if (!doc.isArray()) {
            emit checkError("解析错误: 无效的响应格式");
            return;
        }

        QJsonArray releases = doc.array();
        if (releases.isEmpty()) {
            emit checkError("暂无发布版本");
            return;
        }

        QJsonObject latestRelease = releases.first().toObject();
        QString latestVersion = latestRelease.value("tag_name").toString();
        QString downloadUrl = latestRelease.value("html_url").toString();
        QString releaseNotes = latestRelease.value("body").toString();

        if (isNewerVersion(latestVersion)) {
            emit updateAvailable(latestVersion, downloadUrl, releaseNotes);
        } else {
            emit noUpdate();
        }
    } catch (...) {
        emit checkError("检查更新失败");
    }

    if (reply) {
        reply->deleteLater();
    }
    if (manager) {
        delete manager;
    }
}

bool UpdateChecker::isNewerVersion(const QString& latestVersion)
{
    try {
        QList<int> current = parseVersion(m_currentVersion);
        QList<int> latest = parseVersion(latestVersion);

        for (int i = 0; i < qMin(current.size(), latest.size()); ++i) {
            if (latest[i] > current[i]) return true;
            if (latest[i] < current[i]) return false;
        }

        return latest.size() > current.size();
    } catch (...) {
        return false;
    }
}

QList<int> UpdateChecker::parseVersion(const QString& versionStr)
{
    QString str = versionStr.trimmed().remove(QRegularExpression("^v"));
    QStringList parts = str.split('.');

    QList<int> result;
    for (const QString& part : parts) {
        bool ok;
        int num = part.toInt(&ok);
        result.append(ok ? num : 0);
    }

    return result;
}