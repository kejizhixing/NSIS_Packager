#ifndef UPDATECHECKER_H
#define UPDATECHECKER_H

#include <QThread>
#include <QString>

class UpdateChecker : public QThread
{
    Q_OBJECT
public:
    explicit UpdateChecker(const QString& currentVersion, QObject* parent = nullptr);
    
protected:
    void run() override;

signals:
    void updateAvailable(const QString& latestVersion, const QString& downloadUrl, const QString& releaseNotes);
    void noUpdate();
    void checkError(const QString& message);

private:
    QString m_currentVersion;
    bool isNewerVersion(const QString& latestVersion);
    QList<int> parseVersion(const QString& versionStr);
};

#endif // UPDATECHECKER_H