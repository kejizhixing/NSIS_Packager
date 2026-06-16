#ifndef COMPILEWORKER_H
#define COMPILEWORKER_H

#include <QThread>
#include <QString>

class CompileWorker : public QThread
{
    Q_OBJECT
public:
    explicit CompileWorker(const QString& makensis, const QString& scriptPath, QObject* parent = nullptr);
    
protected:
    void run() override;

signals:
    void log(const QString& message);
    void progress(int value);
    void finished(bool success, int returnCode);
    void error(const QString& message);

private:
    QString m_makensis;
    QString m_scriptPath;
};

#endif // COMPILEWORKER_H