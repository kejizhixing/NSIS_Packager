#include "versionreader.h"
#include <QFile>
#include <QFileInfo>
#include <windows.h>
#include <QDebug>

QMap<QString, QString> VersionInfoReader::readVersionInfo(const QString& filePath)
{
    QMap<QString, QString> versionInfo;
    
    if (!QFile::exists(filePath)) {
        return versionInfo;
    }
    
    QString absPath = QFileInfo(filePath).absoluteFilePath();
    
    try {
        // 获取版本信息大小
        DWORD size = GetFileVersionInfoSizeW((LPCWSTR)absPath.utf16(), nullptr);
        if (size == 0) {
            return versionInfo;
        }
        
        std::vector<BYTE> buf(size);
        if (!GetFileVersionInfoW((LPCWSTR)absPath.utf16(), 0, size, buf.data())) {
            return versionInfo;
        }
        
        LPWSTR lptstr = nullptr;
        UINT puLen = 0;
        
        // 尝试常见语言代码页
        QStringList langCodes = {"080404b0", "040904b0"};
        
        for (const QString& langCode : langCodes) {
            QString fileVersionPath = QString("\\StringFileInfo\\%1\\FileVersion").arg(langCode);
            if (VerQueryValueW(buf.data(), (LPCWSTR)fileVersionPath.utf16(), (LPVOID*)&lptstr, &puLen) && lptstr) {
                versionInfo["FileVersion"] = QString::fromUtf16((const ushort*)lptstr);
            }
            
            QString productNamePath = QString("\\StringFileInfo\\%1\\ProductName").arg(langCode);
            if (VerQueryValueW(buf.data(), (LPCWSTR)productNamePath.utf16(), (LPVOID*)&lptstr, &puLen) && lptstr) {
                versionInfo["ProductName"] = QString::fromUtf16((const ushort*)lptstr);
            }
            
            QString companyNamePath = QString("\\StringFileInfo\\%1\\CompanyName").arg(langCode);
            if (VerQueryValueW(buf.data(), (LPCWSTR)companyNamePath.utf16(), (LPVOID*)&lptstr, &puLen) && lptstr) {
                versionInfo["CompanyName"] = QString::fromUtf16((const ushort*)lptstr);
            }
            
            QString legalCopyrightPath = QString("\\StringFileInfo\\%1\\LegalCopyright").arg(langCode);
            if (VerQueryValueW(buf.data(), (LPCWSTR)legalCopyrightPath.utf16(), (LPVOID*)&lptstr, &puLen) && lptstr) {
                versionInfo["LegalCopyright"] = QString::fromUtf16((const ushort*)lptstr);
            }
            
            QString fileDescriptionPath = QString("\\StringFileInfo\\%1\\FileDescription").arg(langCode);
            if (VerQueryValueW(buf.data(), (LPCWSTR)fileDescriptionPath.utf16(), (LPVOID*)&lptstr, &puLen) && lptstr) {
                versionInfo["FileDescription"] = QString::fromUtf16((const ushort*)lptstr);
            }
        }
        
        // 如果没有找到字符串信息，尝试固定信息
        if (versionInfo.isEmpty()) {
            VS_FIXEDFILEINFO* lpFileInfo = nullptr;
            if (VerQueryValueW(buf.data(), L"\\", (LPVOID*)&lpFileInfo, &puLen) && lpFileInfo) {
                DWORD versionMS = lpFileInfo->dwFileVersionMS;
                DWORD versionLS = lpFileInfo->dwFileVersionLS;
                
                QString versionStr = QString("%1.%2.%3.%4").arg(HIWORD(versionMS)).arg(LOWORD(versionMS))
                                                          .arg(HIWORD(versionLS)).arg(LOWORD(versionLS));
                versionInfo["FileVersion"] = versionStr;
            }
        }
        
    } catch (...) {
        qDebug() << "读取版本信息失败";
    }
    
    return versionInfo;
}