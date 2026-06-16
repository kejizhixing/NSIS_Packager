#include "compileworker.h"
#include <QProcess>
#include <QFileInfo>
#include <QDebug>

CompileWorker::CompileWorker(const QString& makensis, const QString& scriptPath, QObject* parent)
    : QThread(parent), m_makensis(makensis), m_scriptPath(scriptPath)
{
}

void CompileWorker::run()
{
    try {
        QString scriptDir = QFileInfo(m_scriptPath).absolutePath();
        
        QProcess process;
        process.setWorkingDirectory(scriptDir);
        process.setProgram(m_makensis);
        process.setArguments({m_scriptPath});
        
        // 启动进程
        process.start();
        
        int lineCount = 0;
        while (process.waitForReadyRead(-1)) {
            QByteArray output = process.readAllStandardOutput();
            QString outputStr = QString::fromLocal8Bit(output);
            QStringList lines = outputStr.split('\n');
            
            for (const QString& line : lines) {
                QString trimmedLine = line.trimmed();
                if (!trimmedLine.isEmpty()) {
                    emit log(trimmedLine);
                }
                
                lineCount++;
                int progressValue = qMin(lineCount, 95);
                emit progress(progressValue);
            }
        }
        
        // 读取剩余输出
        QByteArray remaining = process.readAllStandardOutput();
        if (!remaining.isEmpty()) {
            QString remainingStr = QString::fromLocal8Bit(remaining);
            QStringList lines = remainingStr.split('\n');
            for (const QString& line : lines) {
                QString trimmedLine = line.trimmed();
                if (!trimmedLine.isEmpty()) {
                    emit log(trimmedLine);
                }
            }
        }
        
        // 读取错误输出
        QByteArray errorOutput = process.readAllStandardError();
        if (!errorOutput.isEmpty()) {
            QString errorStr = QString::fromLocal8Bit(errorOutput);
            QStringList lines = errorStr.split('\n');
            for (const QString& line : lines) {
                QString trimmedLine = line.trimmed();
                if (!trimmedLine.isEmpty()) {
                    emit log(trimmedLine);
                }
            }
        }
        
        process.waitForFinished();
        emit finished(process.exitCode() == 0, process.exitCode());
        
    } catch (const std::exception& e) {
        emit error(QString::fromStdString(e.what()));
    } catch (...) {
        emit error("未知错误");
    }
}