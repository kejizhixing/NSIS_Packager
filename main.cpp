#include "mainwindow.h"
#include <QApplication>
#include <QMessageBox>
#include <QFile>
#include <QByteArray>
#include <QDate>
#include <QCryptographicHash>
#include <QDir>
#include <QScreen>

const QString LICENSE_ENCRYPT_KEY = "Journeyer+kejizhixing2019";

QByteArray xorDecrypt(const QByteArray& data, const QString& key) {
    QByteArray keyBytes = key.toUtf8();
    QByteArray result = data;
    for (int i = 0; i < result.size(); ++i) {
        result[i] = result[i] ^ keyBytes[i % keyBytes.size()];
    }
    return result;
}

QString decryptLicenseDate(const QString& encryptedStr) {
    try {
        QByteArray encryptedBytes = QByteArray::fromBase64(encryptedStr.toUtf8());
        QByteArray decryptedBytes = xorDecrypt(encryptedBytes, LICENSE_ENCRYPT_KEY);
        return QString(decryptedBytes);
    } catch (...) {
        return QString();
    }
}

bool verifyLicense() {
    QStringList possiblePaths;
    possiblePaths << QCoreApplication::applicationDirPath() + "/license.lic";
    possiblePaths << QCoreApplication::applicationDirPath() + "/license.lic";
    
    QString licensePath;
    for (const QString& path : possiblePaths) {
        if (QFile::exists(path)) {
            licensePath = path;
            break;
        }
    }
    
    if (licensePath.isEmpty()) {
        QMessageBox::critical(nullptr, "授权验证失败", 
            "未找到授权文件！\n\n请联系开发者获取授权：\n科技之星1群：669812887\n科技之星总群：561116458");
        return false;
    }
    
    QFile file(licensePath);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        QMessageBox::critical(nullptr, "授权验证失败", 
            "无法读取授权文件！\n\n请联系开发者获取授权：\n科技之星1群：669812887\n科技之星总群：561116458");
        return false;
    }
    
    QString encrypted = file.readAll().trimmed();
    file.close();
    
    if (encrypted.isEmpty()) {
        QMessageBox::critical(nullptr, "授权验证失败", 
            "授权文件为空！\n\n请联系开发者获取授权：\n科技之星1群：669812887\n科技之星总群：561116458");
        return false;
    }
    
    QString expireDateStr = decryptLicenseDate(encrypted);
    if (expireDateStr.isEmpty()) {
        QMessageBox::critical(nullptr, "授权验证失败", 
            "授权文件无效或已损坏！\n\n请联系开发者获取授权：\n科技之星1群：669812887\n科技之星总群：561116458");
        return false;
    }
    
    QDate expireDate = QDate::fromString(expireDateStr, "yyyy-MM-dd");
    if (!expireDate.isValid()) {
        QMessageBox::critical(nullptr, "授权验证失败", 
            "授权文件日期格式无效！\n\n请联系开发者获取授权：\n科技之星1群：669812887\n科技之星总群：561116458");
        return false;
    }
    
    QDate today = QDate::currentDate();
    if (expireDate < today) {
        QMessageBox::critical(nullptr, "授权验证失败", 
            QString("授权已过期！\n过期日期：%1\n\n请联系开发者续期：\n科技之星1群：669812887\n科技之星总群：561116458").arg(expireDateStr));
        return false;
    }
    
    int remainingDays = today.daysTo(expireDate);
    QString msg = QString("授权有效\n到期日期：%1\n剩余天数：%2天").arg(expireDateStr).arg(remainingDays);
    qDebug() << msg;
    return true;
}

int main(int argc, char *argv[])
{
    QApplication a(argc, argv);

    QApplication::setHighDpiScaleFactorRoundingPolicy(Qt::HighDpiScaleFactorRoundingPolicy::PassThrough);

    QDir::setCurrent(QCoreApplication::applicationDirPath());

    // 检查授权
    if (!verifyLicense()) {
        return 0;
    }

    MainWindow w;

    QScreen *screen = a.primaryScreen();
    if (screen) {
        qreal dpi = screen->logicalDotsPerInch();
        qreal scale = dpi / 96.0;
        QFont font = a.font();
        font.setPointSize(qRound(11 * scale));
        a.setFont(font);
        w.resize(qRound(650 * scale), qRound(750 * scale));
    }

    w.show();
    
    return a.exec();
}