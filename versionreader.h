#ifndef VERSIONREADER_H
#define VERSIONREADER_H

#include <QString>
#include <QMap>

class VersionInfoReader
{
public:
    static QMap<QString, QString> readVersionInfo(const QString& filePath);
};

#endif // VERSIONREADER_H