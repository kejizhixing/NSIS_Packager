#include "mainwindow.h"
#include "ui_mainwindow.h"
#include "versionreader.h"
#include "compileworker.h"
#include "updatechecker.h"
#include "licenseeditor.h"
#include <QFileDialog>
#include <QMessageBox>
#include <QJsonDocument>
#include <QJsonObject>
#include <QTimer>
#include <QDir>
#include <QDirIterator>
#include <QFileInfo>
#include <QProcess>
#include <QUrl>
#include <QDesktopServices>
#include <QPixmap>
#include <QMouseEvent>
#include <QStandardPaths>
#include <QThread>
#include <QDebug>
#include <QScrollBar>

MainWindow::MainWindow(QWidget *parent) :
    QMainWindow(parent),
    ui(new Ui::MainWindow),
    m_nsisClickCount(0),
    m_compileWorker(nullptr),
    m_updateChecker(nullptr)
{
    ui->setupUi(this);
    setWindowTitle(QString("NSIS可视化构建安装包工具 Ver.%1").arg(VERSION));

    findNSIS();
    loadDefaultConfig();
    initUI();

    // 延迟检查更新
    QTimer::singleShot(1000, this, &MainWindow::onCheckUpdates);
}

MainWindow::~MainWindow()
{
    delete ui;
}

void MainWindow::initUI()
{
    // 设置默认值
    ui->installDirEdit->setText("MyApp");

    QString cwd = QCoreApplication::applicationDirPath();
    QString outputDir = cwd + "/output";
    QDir().mkpath(outputDir);
    ui->outputFileEdit->setText(outputDir + "/MyApp_Setup.exe");

    // 加载内置图标
    loadBuiltinIcons();

    // 设置窗口图标
    setupWindowIcon();

    // 创建ZIP转exe桌面快捷方式
    createZip2ExeShortcut();

    // 连接信号槽
    connect(ui->nsisBrowseBtn, &QPushButton::clicked, this, &MainWindow::onBrowseNSIS);
    connect(ui->sourceBrowseBtn, &QPushButton::clicked, this, &MainWindow::onBrowseSourceDir);
    connect(ui->mainExeBrowseBtn, &QPushButton::clicked, this, &MainWindow::onBrowseMainExe);
    connect(ui->iconBrowseBtn, &QPushButton::clicked, this, &MainWindow::onBrowseIcon);
    connect(ui->outputBrowseBtn, &QPushButton::clicked, this, &MainWindow::onBrowseOutput);
    connect(ui->mainExeCombo, &QComboBox::currentTextChanged, this, &MainWindow::onMainExeSelected);
    connect(ui->useBuiltinIconBtn, &QPushButton::clicked, this, &MainWindow::onUseBuiltinIcon);
    connect(ui->genScriptBtn, &QPushButton::clicked, this, &MainWindow::onGenerateScript);
    connect(ui->compileBtn, &QPushButton::clicked, this, &MainWindow::onCompileInstaller);
    connect(ui->oneClickBtn, &QPushButton::clicked, this, &MainWindow::onOneClickPackage);
    connect(ui->saveConfigBtn, &QPushButton::clicked, this, &MainWindow::onSaveConfig);
    connect(ui->loadConfigBtn, &QPushButton::clicked, this, &MainWindow::onLoadConfig);
    connect(ui->checkUpdateBtn, &QPushButton::clicked, this, &MainWindow::onCheckUpdates);
    connect(ui->editLicenseBtn, &QPushButton::clicked, this, &MainWindow::onEditLicense);

    // 加载关于软件页面内容
    onShowAbout();

    // 赞助二维码
    QFont sponsorFont = ui->sponsorLabel->font();
    sponsorFont.setPointSize(14);
    sponsorFont.setBold(true);
    ui->sponsorLabel->setFont(sponsorFont);

    QPixmap qrPixmap(":/QRZZ.png");
    if (!qrPixmap.isNull()) {
        ui->sponsorQRLabel->setPixmap(qrPixmap.scaled(300, 300, Qt::KeepAspectRatio, Qt::SmoothTransformation));
    }
    ui->sponsorQRLabel->setFixedSize(300, 300);

    // NSIS 设置占位符右键点击 - 安装事件过滤器
    ui->nsisPlaceholder->installEventFilter(this);
}

bool MainWindow::eventFilter(QObject* obj, QEvent* event)
{
    if (obj == ui->nsisPlaceholder && event->type() == QEvent::MouseButtonPress) {
        QMouseEvent* mouseEvent = static_cast<QMouseEvent*>(event);
        if (mouseEvent->button() == Qt::RightButton) {
            m_nsisClickCount++;
            if (m_nsisClickCount >= 6) {
                ui->nsisPlaceholder->hide();
                ui->nsisFrame->show();
                m_nsisClickCount = 0;
                log("NSIS 设置已显示");
            }
            return true;
        }
    }
    return QMainWindow::eventFilter(obj, event);
}

void MainWindow::setupWindowIcon()
{
    QString iconPath = getResourcePath("icno.ico");
    if (!iconPath.isEmpty()) {
        QIcon icon(iconPath);
        QMainWindow::setWindowIcon(icon);
    }
}

QString MainWindow::getResourcePath(const QString& filename)
{
    QStringList paths = {
        filename,
        QCoreApplication::applicationDirPath() + "/" + filename,
        QFileInfo(__FILE__).absolutePath() + "/" + filename
    };

    for (const QString& path : paths) {
        if (QFile::exists(path)) {
            return path;
        }
    }
    return QString();
}

void MainWindow::loadDefaultConfig()
{
    QString configPath = QCoreApplication::applicationDirPath() + "/nsis_packager_config.json";
    if (QFile::exists(configPath)) {
        QFile file(configPath);
        if (file.open(QIODevice::ReadOnly | QIODevice::Text)) {
            QByteArray data = file.readAll();
            file.close();

            QJsonDocument doc = QJsonDocument::fromJson(data);
            if (doc.isObject()) {
                QJsonObject config = doc.object();
                if (config.contains("publisher")) m_appPublisher = config["publisher"].toString();
                if (config.contains("copyright")) m_appCopyright = config["copyright"].toString();
                if (config.contains("url")) m_appUrl = config["url"].toString();
                if (config.contains("nsis_dir")) m_nsisDir = config["nsis_dir"].toString();
                if (config.contains("ignored_version")) m_ignoredVersion = config["ignored_version"].toString();
            }
        }
    }

    if (m_appPublisher.isEmpty()) m_appPublisher = "科技之星（NSIS核心构建）";
    if (m_appCopyright.isEmpty()) m_appCopyright = "科技之星";
    if (m_appUrl.isEmpty()) m_appUrl = "www.kejizhixing.com";

    ui->appPublisherEdit->setText(m_appPublisher);
    ui->appCopyrightEdit->setText(m_appCopyright);
    ui->appUrlEdit->setText(m_appUrl);
    ui->nsisDirEdit->setText(m_nsisDir);
}

void MainWindow::saveDefaultConfig()
{
    QString configPath = QCoreApplication::applicationDirPath() + "/nsis_packager_config.json";
    QJsonObject config;
    config["publisher"] = ui->appPublisherEdit->text();
    config["copyright"] = ui->appCopyrightEdit->text();
    config["url"] = ui->appUrlEdit->text();
    config["nsis_dir"] = ui->nsisDirEdit->text();

    QFile file(configPath);
    if (file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        file.write(QJsonDocument(config).toJson(QJsonDocument::Indented));
        file.close();
    }
}

void MainWindow::findNSIS()
{
    QString appDir = QCoreApplication::applicationDirPath();

    QStringList paths = {
        appDir + "/NSIS",
        appDir,
        appDir + "/../NSIS",
        QFileInfo(appDir).absolutePath(),
        "C:/Program Files (x86)/NSIS",
        "C:/Program Files/NSIS",
        QDir::homePath() + "/AppData/Local/NSIS"
    };

    for (const QString& path : paths) {
        QString makensisPath = path + "/Bin/makensis.exe";
        if (QFile::exists(makensisPath)) {
            m_nsisDir = QFileInfo(path).absoluteFilePath();
            log(QString("自动检测到 NSIS 目录：%1").arg(m_nsisDir));
            return;
        }
    }

    log("未找到 NSIS 目录，请手动指定");
}

void MainWindow::log(const QString& message)
{
    ui->logText->appendPlainText(message);
    ui->logText->verticalScrollBar()->setValue(ui->logText->verticalScrollBar()->maximum());
}

void MainWindow::updateProgress(int value, const QString& text)
{
    ui->progressBar->setValue(value);

    if (text.isEmpty()) {
        ui->progressLabel->setText(QString("编译进度 %1%").arg(value));
    } else {
        ui->progressLabel->setText(text);
    }
}

void MainWindow::onBrowseNSIS()
{
    QString directory = QFileDialog::getExistingDirectory(this, "选择 NSIS 目录");
    if (!directory.isEmpty()) {
        ui->nsisDirEdit->setText(directory);
        m_nsisDir = directory;
        log(QString("NSIS 目录设置为：%1").arg(directory));
        loadBuiltinIcons();
    }
}

void MainWindow::onBrowseSourceDir()
{
    QString directory = QFileDialog::getExistingDirectory(this, "选择程序目录");
    if (!directory.isEmpty()) {
        ui->appNameEdit->clear();
        ui->appVersionEdit->clear();
        ui->iconFileEdit->clear();
        m_sourceDir = directory;
        ui->sourceDirEdit->setText(directory);
        log(QString("程序目录设置为：%1").arg(directory));

        QString dirName = QFileInfo(directory).fileName();
        ui->installDirEdit->setText(dirName);
        log(QString("安装目录名自动设置为：%1").arg(dirName));

        QString cwd = QCoreApplication::applicationDirPath();
        QString outputDir = cwd + "/output";
        QDir().mkpath(outputDir);
        QString outputFile = outputDir + "/" + dirName + "_Setup.exe";
        ui->outputFileEdit->setText(outputFile);
        log(QString("输出文件自动设置为：%1").arg(outputFile));

        populateExeCombo(directory);
        autoDetectIcon(directory);
    }
}

void MainWindow::autoDetectIcon(const QString& directory)
{
    QDir dir(directory);
    QStringList filters;
    filters << "*.ico";
    QStringList icoFiles = dir.entryList(filters, QDir::Files);

    if (!icoFiles.isEmpty()) {
        QString iconPath = directory + "/" + icoFiles.first();
        ui->iconFileEdit->setText(iconPath);
        log(QString("自动检测到图标文件：%1").arg(iconPath));
        ui->iconPreviewLabel->setText("已选择：" + icoFiles.first());
    } else {
        log("未在程序目录中找到 .ico 图标文件");
        ui->iconPreviewLabel->clear();
    }
}

void MainWindow::populateExeCombo(const QString& directory)
{
    QDir dir(directory);
    QStringList filters;
    filters << "*.exe";
    QStringList exeFiles = dir.entryList(filters, QDir::Files, QDir::Name);

    ui->mainExeCombo->clear();
    for (const QString& file : exeFiles) {
        ui->mainExeCombo->addItem(directory + "/" + file);
    }

    if (!exeFiles.isEmpty()) {
        QString dirName = QFileInfo(directory).fileName().toLower();
        QString selected = exeFiles.first();

        for (const QString& file : exeFiles) {
            QString baseName = QFileInfo(file).baseName().toLower();
            if (baseName == dirName) {
                selected = file;
                break;
            }
        }

        int index = ui->mainExeCombo->findText(directory + "/" + selected);
        if (index >= 0) {
            ui->mainExeCombo->setCurrentIndex(index);
        }
        log(QString("自动选择主程序：%1").arg(directory + "/" + selected));
        autoDetectInfo();
    }
}

void MainWindow::onMainExeSelected(const QString& text)
{
    if (!text.isEmpty()) {
        m_mainExe = text;
        autoDetectInfo();
    }
}

void MainWindow::onBrowseMainExe()
{
    QString file_path = QFileDialog::getOpenFileName(this, "选择主程序", "", "Executable Files (*.exe);;All Files (*.*)");
    if (!file_path.isEmpty()) {
        m_mainExe = file_path;
        int index = ui->mainExeCombo->findText(file_path);
        if (index < 0) {
            ui->mainExeCombo->addItem(file_path);
            index = ui->mainExeCombo->count() - 1;
        }
        ui->mainExeCombo->setCurrentIndex(index);

        if (m_sourceDir.isEmpty()) {
            m_sourceDir = QFileInfo(file_path).absolutePath();
            ui->sourceDirEdit->setText(m_sourceDir);
            autoDetectIcon(m_sourceDir);
        }
        autoDetectInfo();
        log(QString("主程序设置为：%1").arg(file_path));
    }
}

void MainWindow::onBrowseIcon()
{
    QString file_path = QFileDialog::getOpenFileName(this, "选择图标文件", "", "Icon Files (*.ico);;All Files (*.*)");
    if (!file_path.isEmpty()) {
        ui->iconFileEdit->setText(file_path);
        log(QString("图标设置为：%1").arg(file_path));
        ui->iconPreviewLabel->setText("已选择：" + QFileInfo(file_path).fileName());
    }
}

void MainWindow::loadBuiltinIcons()
{
    QString nsisPath = ui->nsisDirEdit->text();
    if (nsisPath.isEmpty()) nsisPath = m_nsisDir;
    if (nsisPath.isEmpty()) nsisPath = "NSIS";

    QString iconDir = nsisPath + "/Contrib/Graphics/Icons";
    QDir dir(iconDir);
    if (dir.exists()) {
        QStringList filters;
        filters << "*.ico";
        QStringList icons = dir.entryList(filters, QDir::Files, QDir::Name);
        ui->iconCombo->clear();
        ui->iconCombo->addItems(icons);
    }
}

void MainWindow::onUseBuiltinIcon()
{
    QString selected = ui->iconCombo->currentText();
    if (selected.isEmpty()) {
        QMessageBox(QMessageBox::Warning, "警告", "请先选择一个内置图标", QMessageBox::Ok, this).exec();
        return;
    }

    QString nsisPath = ui->nsisDirEdit->text();
    if (nsisPath.isEmpty()) nsisPath = m_nsisDir;
    if (nsisPath.isEmpty()) nsisPath = "NSIS";

    QString iconPath = nsisPath + "/Contrib/Graphics/Icons/" + selected;
    ui->iconFileEdit->setText(iconPath);
    log(QString("使用内置图标：%1").arg(selected));
    ui->iconPreviewLabel->setText("已选择：" + selected);
}

void MainWindow::onBrowseOutput()
{
    QString appName = ui->appNameEdit->text();
    if (appName.isEmpty()) {
        appName = QFileInfo(ui->sourceDirEdit->text()).fileName();
    }
    if (appName.isEmpty()) {
        appName = "MyApp";
    }

    QString defaultFileName = appName + "_Setup.exe";
    QString file_path = QFileDialog::getSaveFileName(this, "选择输出文件", defaultFileName, "Executable Files (*.exe);;All Files (*.*)");
    if (!file_path.isEmpty()) {
        ui->outputFileEdit->setText(file_path);
        log(QString("输出文件设置为：%1").arg(file_path));
    }
}

void MainWindow::autoDetectInfo()
{
    QString exePath = ui->mainExeCombo->currentText();
    if (exePath.isEmpty() || !QFile::exists(exePath)) {
        QMessageBox(QMessageBox::Warning, "警告", "请先选择主程序文件", QMessageBox::Ok, this).exec();
        return;
    }

    log(QString("正在读取版本信息：%1").arg(exePath));
    QMap<QString, QString> versionInfo = VersionInfoReader::readVersionInfo(exePath);

    QString baseName = QFileInfo(exePath).baseName();

    if (!versionInfo.isEmpty()) {
        QString productName = versionInfo.value("ProductName").trimmed();
        if (productName.isEmpty()) {
            productName = baseName;
            log("产品名称未在版本信息中找到，已使用文件名");
        }
        ui->appNameEdit->setText(productName);

        QString fileVersion = versionInfo.value("FileVersion").trimmed();
        if (fileVersion.isEmpty()) {
            fileVersion = "1.0.0.0";
            log("版本号未找到，使用默认 1.0.0.0");
        }
        ui->appVersionEdit->setText(fileVersion);

        if (versionInfo.contains("CompanyName")) {
            ui->appPublisherEdit->setText(versionInfo["CompanyName"]);
        }
        if (versionInfo.contains("LegalCopyright")) {
            ui->appCopyrightEdit->setText(versionInfo["LegalCopyright"]);
        }

        if (ui->installDirEdit->text().isEmpty() || ui->installDirEdit->text() == "MyApp") {
            ui->installDirEdit->setText(productName);
        }

        log("版本信息读取成功");
        log(QString("  产品名称：%1").arg(ui->appNameEdit->text()));
        log(QString("  版本号：%1").arg(ui->appVersionEdit->text()));
        log(QString("  出版商：%1").arg(ui->appPublisherEdit->text()));
    } else {
        log("未能读取到版本信息，将从文件名提取");
        ui->appNameEdit->setText(baseName);
        ui->appVersionEdit->setText("1.0.0.0");
        if (ui->installDirEdit->text().isEmpty() || ui->installDirEdit->text() == "MyApp") {
            ui->installDirEdit->setText(baseName);
        }
        log(QString("  产品名称：%1（从文件名提取）").arg(ui->appNameEdit->text()));
        log(QString("  版本号：%1（默认）").arg(ui->appVersionEdit->text()));
        QMessageBox(QMessageBox::Information, "提示", "未能从文件中读取到版本信息，已自动从文件名提取并使用默认版本号", QMessageBox::Ok, this).exec();
    }

    autoSetOutputFile();
}

void MainWindow::autoSetOutputFile()
{
    QString appName = ui->appNameEdit->text();
    if (appName.isEmpty()) {
        QString mainExe = ui->mainExeCombo->currentText();
        if (!mainExe.isEmpty()) {
            appName = QFileInfo(mainExe).baseName();
        }
    }
    if (appName.isEmpty()) {
        appName = "MyApp";
    }

    QString appVersion = ui->appVersionEdit->text();
    QString versionSuffix;
    if (!appVersion.isEmpty() && appVersion != "1.0.0" && appVersion != "0.0.0.0") {
        versionSuffix = "_" + appVersion;
    }

    QString cwd = QCoreApplication::applicationDirPath();
    QString outputDir = cwd + "/output";
    QDir().mkpath(outputDir);
    QString outputFile = outputDir + "/" + appName + versionSuffix + "_Setup.exe";
    ui->outputFileEdit->setText(outputFile);
    log(QString("输出文件自动设置为：%1").arg(outputFile));
}

void MainWindow::onEditLicense()
{
    LicenseEditor editor(m_licenseText, this);
    if (editor.exec() == QDialog::Accepted) {
        m_licenseText = editor.getLicenseText();
        QMessageBox(QMessageBox::Information, "提示", "许可证协议已保存", QMessageBox::Ok, this).exec();
    }
}

QString MainWindow::getDefaultLicense()
{
    return QStringLiteral(
        "软件许可与版权声明\n\n"
        "一、版权说明\n"
        "本软件著作权归**Journeyer**所有，受《中华人民共和国著作权法》及国际版权条约严格保护。\n\n"
        "二、使用规范\n"
        "1. **禁止篡改**：严禁对本软件进行逆向工程、反编译、篡改版权信息、修改程序逻辑及二次分发发布。\n"
        "2. **合法使用**：用户使用本软件须严格遵守国家相关法律法规，因违规使用所产生的一切法律责任，由用户自行承担。\n\n"
        "三、免责声明\n"
        "本软件按现有状态提供，不作任何明示或默示的使用担保。开发者不对软件使用过程中产生的直接、间接损失承担任何责任。\n\n"
        "请自觉遵守法律法规，尊重知识产权。\n\n"
        "---\n"
        "## 社群信息\n"
        "- 科技之星1群：669812887\n"
        "- 科技之星总群：561116458\n"
        "- 新人报道群：1032931117\n\n"
        "### 群内温馨提示\n"
        "进群后请主动发言或发送数字「1」签到。近期曾出现经济纠纷、诈骗事件，请各位提高警惕。\n"
        "如有问题，请直接在群内@管理员 或 @群主 咨询，切勿私下轻信陌生人员。凡因忽视本提示遭遇诈骗、财产损失，群主及管理员不承担任何相关责任。\n\n"
        "---\n"
        "版权所有 © Journeyer\n"
        "版本号：1.0.0.0\n"
        "出品方：科技之星\n"
        "官方网站：www.kejizhixing.com\n"
    );
}

QString MainWindow::createLicenseFile(const QString& sourceDir)
{
    QString licenseContent = m_licenseText.trimmed();
    if (licenseContent.isEmpty()) {
        licenseContent = getDefaultLicense();
    }

    QString tempDir = getTempDir();
    QString licensePath = tempDir + "/license.txt";

    QFile file(licensePath);
    if (file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        file.write("\xEF\xBB\xBF");
        file.write(licenseContent.toUtf8());
        file.close();
        log(QString("许可证文件已生成：%1").arg(licensePath));
        return licensePath;
    } else {
        log(QString("生成许可证文件失败：%1").arg(file.errorString()));
        return QString();
    }
}

QString MainWindow::getTempDir()
{
    QString tempDir = QCoreApplication::applicationDirPath() + "/temp";
    QDir().mkpath(tempDir);
    return tempDir;
}

bool MainWindow::copyDirectory(const QString& srcPath, const QString& dstPath)
{
    QDir dstDir(dstPath);
    if (!dstDir.exists()) {
        dstDir.mkpath(".");
    }

    QDir srcDir(srcPath);
    QStringList entries = srcDir.entryList(QDir::Files | QDir::Dirs | QDir::NoDotAndDotDot);

    for (const QString& entry : entries) {
        QString srcEntry = srcPath + "/" + entry;
        QString dstEntry = dstPath + "/" + entry;

        if (QFileInfo(srcEntry).isDir()) {
            if (!copyDirectory(srcEntry, dstEntry)) {
                return false;
            }
        } else {
            if (!QFile::copy(srcEntry, dstEntry)) {
                qDebug() << "复制文件失败:" << srcEntry;
                return false;
            }
        }
    }
    return true;
}

void MainWindow::createZip2ExeShortcut()
{
    QString appDir = QCoreApplication::applicationDirPath();
    QString zip2exePath = appDir + "/NSIS/bin/zip2exe.exe";

    if (!QFile::exists(zip2exePath)) {
        return;
    }

    QString desktopPath = QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
    QString shortcutPath = desktopPath + "/ZIP转exe.lnk";

    if (QFile::exists(shortcutPath)) {
        return;
    }

    QString psCmd = QString(
        "$ws = New-Object -ComObject WScript.Shell; "
        "$sc = $ws.CreateShortcut('%1'); "
        "$sc.TargetPath = '%2'; "
        "$sc.WorkingDirectory = '%3'; "
        "$sc.Description = 'ZIP转EXE工具'; "
        "$sc.Save()"
    ).arg(shortcutPath.replace("/", "\\"),
          zip2exePath.replace("/", "\\"),
          appDir.replace("/", "\\") + "\\NSIS\\bin");

    QProcess::execute("powershell.exe", {"-NoProfile", "-Command", psCmd});

    if (QFile::exists(shortcutPath)) {
        log("已创建桌面快捷方式：ZIP转exe");
    }
}

void MainWindow::generateScript()
{
    QString sourceDirPath = ui->sourceDirEdit->text();
    if (sourceDirPath.isEmpty() || !QFile::exists(sourceDirPath)) {
        QMessageBox(QMessageBox::Critical, "错误", "请选择有效的程序目录", QMessageBox::Ok, this).exec();
        return;
    }

    if (!QFileInfo(sourceDirPath).isDir()) {
        log(QString("错误：源目录不是有效目录: %1").arg(sourceDirPath));
        QMessageBox(QMessageBox::Critical, "错误", QString("源目录不是有效目录:\n%1").arg(sourceDirPath), QMessageBox::Ok, this).exec();
        return;
    }

    // 使用 QDirIterator 递归列出所有文件
    QStringList files;
    QDirIterator dirIt(sourceDirPath, QDir::Files, QDirIterator::Subdirectories);
    while (dirIt.hasNext()) {
        files.append(dirIt.next());
    }
    if (files.isEmpty()) {
        log("错误：源目录下没有任何文件，无法打包！");
        QMessageBox(QMessageBox::Critical, "错误", "源目录为空，请检查程序目录是否正确", QMessageBox::Ok, this).exec();
        return;
    }

    log(QString("源目录: %1 包含 %2 个文件").arg(sourceDirPath).arg(files.size()));

    QString mainExe = ui->mainExeCombo->currentText();
    if (mainExe.isEmpty() || !QFile::exists(mainExe)) {
        QMessageBox(QMessageBox::Critical, "错误", "请选择有效的主程序", QMessageBox::Ok, this).exec();
        return;
    }

    QString appName = ui->appNameEdit->text();
    if (appName.isEmpty()) {
        QMessageBox(QMessageBox::Critical, "错误", "请填写应用名称", QMessageBox::Ok, this).exec();
        return;
    }

    // 复制源文件到打包目录
    QString tempDir = getTempDir();
    QString filesDir = tempDir + "/Files";

    // 检查源目录是否是安装目录
    QString installPathDefault = QString("%1/%2").arg(QProcessEnvironment::systemEnvironment().value("PROGRAMFILES", "C:/Program Files")).arg(appName);
    if (sourceDirPath.startsWith(installPathDefault, Qt::CaseInsensitive)) {
        log("错误：源目录不能是安装目录！");
        QMessageBox(QMessageBox::Critical, "错误", "源目录不能是安装目录本身！\n请选择其他目录作为源程序。", QMessageBox::Ok, this).exec();
        return;
    }

    // 删除旧的打包目录
    if (QDir(filesDir).exists()) {
        QDir(filesDir).removeRecursively();
    }

    log("正在复制源文件到打包目录...");
    if (!copyDirectory(sourceDirPath, filesDir)) {
        log("错误：复制文件失败，打包目录为空");
        QMessageBox(QMessageBox::Critical, "错误", "复制文件失败，请重试", QMessageBox::Ok, this).exec();
        return;
    }

    // 统计复制的文件数
    QStringList copiedFiles;
    QDirIterator copiedIt(filesDir, QDir::Files, QDirIterator::Subdirectories);
    while (copiedIt.hasNext()) {
        copiedFiles.append(copiedIt.next());
    }
    log(QString("已复制 %1 个文件到打包目录").arg(copiedFiles.size()));

    if (copiedFiles.isEmpty()) {
        log("错误：复制文件失败，打包目录为空");
        QMessageBox(QMessageBox::Critical, "错误", "复制文件失败，请重试", QMessageBox::Ok, this).exec();
        return;
    }

    // 生成脚本
    log("正在生成 NSIS 脚本...");
    QString script = createNSISScript();
    if (script.isEmpty()) {
        log("脚本生成失败：返回空内容");
        QMessageBox(QMessageBox::Critical, "错误", "脚本生成失败：返回空内容", QMessageBox::Ok, this).exec();
        return;
    }

    QString scriptPath = tempDir + "/installer.nsi";
    QFile file(scriptPath);
    if (file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        file.write("\xEF\xBB\xBF");
        file.write(script.toUtf8());
        file.close();
        log(QString("NSIS 脚本已生成：%1").arg(scriptPath));
        QMessageBox(QMessageBox::Information, "成功", QString("NSIS 脚本已生成:\n%1").arg(scriptPath), QMessageBox::Ok, this).exec();
    } else {
        log(QString("生成脚本失败：%1").arg(file.errorString()));
        QMessageBox(QMessageBox::Critical, "错误", QString("生成脚本失败:\n%1").arg(file.errorString()), QMessageBox::Ok, this).exec();
    }
}

QString MainWindow::createNSISScript()
{
    try {
        QString tempDir = getTempDir();
        QString sourceDir = ui->sourceDirEdit->text();
        QString mainExe = ui->mainExeCombo->currentText();
        QString mainExeName = QFileInfo(mainExe).fileName();

        QString appName = ui->appNameEdit->text();
        if (appName.isEmpty()) appName = "Setup_App";
        QString appVersion = ui->appVersionEdit->text();
        if (appVersion.isEmpty()) appVersion = "1.0.0";
        QString appPublisher = ui->appPublisherEdit->text();
        if (appPublisher.isEmpty()) appPublisher = "Journeyer Publisher";
        QString appCopyright = ui->appCopyrightEdit->text();
        QString appUrl = ui->appUrlEdit->text();
        QString installDirName = ui->installDirEdit->text();
        if (installDirName.isEmpty()) installDirName = appName;

        QString appVersionFull = appVersion;
        while (appVersionFull.endsWith(".")) {
            appVersionFull.chop(1);
        }
        QStringList versionParts = appVersionFull.split('.');
        while (versionParts.size() < 4) {
            versionParts.append("0");
        }
        QString appVersionNsis = versionParts.mid(0, 4).join(".");

        QString iconFileWin = ui->iconFileEdit->text().replace("\\", "/");

        QString outputFile = ui->outputFileEdit->text();
        if (outputFile.isEmpty()) {
            QString cwd = QCoreApplication::applicationDirPath();
            QString outputDir = cwd + "/output";
            QDir().mkpath(outputDir);
            QString versionSuffix;
            if (!appVersionFull.isEmpty() && appVersionFull != "1.0.0") {
                versionSuffix = "_" + appVersionFull;
            }
            outputFile = outputDir + "/" + appName + versionSuffix + "_Setup.exe";
        }
        outputFile = QFileInfo(outputFile).absoluteFilePath().replace("\\", "/");
        if (!outputFile.toLower().endsWith(".exe")) {
            outputFile += ".exe";
        }

        QString licensePath = createLicenseFile(sourceDir);
        if (licensePath.isEmpty()) {
            licensePath = QCoreApplication::applicationDirPath() + "/license.txt";
        }
        licensePath = licensePath.replace("\\", "/");

        QString templatePath = QCoreApplication::applicationDirPath() + "/moban.nsi";
        QString templateContent;
        bool useTemplate = true;

        if (QFile::exists(templatePath)) {
            QFile templateFile(templatePath);
            if (templateFile.open(QIODevice::ReadOnly | QIODevice::Text)) {
                templateContent = QString::fromUtf8(templateFile.readAll());
                templateFile.close();
                log(QString("已加载模板文件：%1").arg(templatePath));
            } else {
                useTemplate = false;
                log(QString("无法读取模板文件：%1，将使用内置模板").arg(templatePath));
            }
        } else {
            useTemplate = false;
            log("未找到模板文件，将使用内置模板");
        }

        QString script;

        if (useTemplate) {
            script = templateContent;

            QMap<QString, QString> replacements;
            replacements["__APP_NAME__"] = appName;
            replacements["__APP_VERSION__"] = appVersionNsis;
            replacements["__APP_PUBLISHER__"] = appPublisher;
            replacements["__APP_COPYRIGHT__"] = appCopyright.isEmpty() ? QString("Copyright (C) %1").arg(appPublisher) : appCopyright;
            replacements["__APP_DIR_NAME__"] = installDirName;
            replacements["__SOURCE_ROOT__"] = tempDir + "/Files";
            replacements["__MAIN_EXE__"] = mainExeName;
            replacements["__OUT_EXE_NAME__"] = outputFile;
            replacements["__ICON_FILE__"] = iconFileWin;
            replacements["__LICENSE_FILE__"] = licensePath;
            replacements["__APP_URL__"] = appUrl.isEmpty() ? "www.kejizhixing.com" : appUrl;

            for (auto it = replacements.begin(); it != replacements.end(); ++it) {
                script.replace(it.key(), it.value());
            }
        } else {
            script += "# NSIS 安装脚本\n";
            script += "# 由 NSIS 可视化打包工具生成\n\n";
            script += "Unicode True\n";
            script += "!include \"MUI2.nsh\"\n\n";
            script += QString("Name \"%1\"\n").arg(appName);
            script += QString("OutFile \"%1\"\n").arg(outputFile);
            script += QString("InstallDir \"$PROGRAMFILES32\\%1\"\n\n").arg(installDirName);
            script += QString("!define VERSION \"%1\"\n").arg(appVersionNsis);
            script += QString("!define PRODUCT_NAME \"%1\"\n").arg(appName);
            script += QString("!define PRODUCT_PUBLISHER \"%1\"\n").arg(appPublisher);
            script += QString("!define PRODUCT_WEB_SITE \"%1\"\n").arg(appUrl);
            script += "!define PRODUCT_DIR_REGKEY \"Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\${PRODUCT_NAME}\"\n";
            script += "!define PRODUCT_UNINSTALL_KEY \"Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\${PRODUCT_NAME}\"\n\n";

            if (!iconFileWin.isEmpty() && QFile::exists(iconFileWin)) {
                script += QString("!define MUI_ICON \"%1\"\n").arg(iconFileWin);
                script += QString("!define MUI_UNICON \"%1\"\n\n").arg(iconFileWin);
            }

            script += "SetCompressor /SOLID lzma\n";
            script += QString("BrandingText \"${PRODUCT_NAME} v${VERSION}\"\n\n");

            script += QString("!define MUI_WELCOMEPAGE_TITLE_3LINES \"欢迎使用 %1 安装程序\"\n").arg(appName);
            script += "!insertmacro MUI_PAGE_WELCOME\n\n";
            script += "!define MUI_LICENSEPAGE_TEXT_BOTTOM \"如果您接受许可协议条款，单击我同意继续安装。否则单击不同意退出安装。\"\n";
            script += QString("!insertmacro MUI_PAGE_LICENSE \"%1\"\n\n").arg(licensePath);
            script += "!insertmacro MUI_PAGE_DIRECTORY\n";
            script += "!insertmacro MUI_PAGE_INSTFILES\n\n";
            script += QString("!define MUI_FINISHPAGE_TITLE_3LINES \"%1 安装完成\"\n").arg(appName);
            script += QString("!define MUI_FINISHPAGE_TEXT \"感谢您选择 %1。安装已完成。点击完成退出安装程序。\"\n").arg(appName);
            script += QString("!define MUI_FINISHPAGE_RUN \"$INSTDIR\\%1\"\n").arg(mainExeName);
            script += "!insertmacro MUI_PAGE_FINISH\n\n";
            script += "!insertmacro MUI_UNPAGE_CONFIRM\n";
            script += "!insertmacro MUI_UNPAGE_INSTFILES\n";
            script += "!insertmacro MUI_UNPAGE_FINISH\n\n";
            script += "!insertmacro MUI_LANGUAGE \"SimpChinese\"\n\n";

            script += "Section \"安装\" SecInstall\n";
            script += "    SetOutPath \"$INSTDIR\"\n";
            script += "    !cd \"Files\"\n";
            script += "    File /r \"*\"\n";
            script += "    !cd \"..\"\n\n";
            script += QString("    CreateDirectory \"$SMPROGRAMS\\%1\"\n").arg(appName);
            script += QString("    CreateShortCut \"$SMPROGRAMS\\%1\\%1.lnk\" \"$INSTDIR\\%2\"\n").arg(appName, mainExeName);
            script += QString("    CreateShortCut \"$DESKTOP\\%1.lnk\" \"$INSTDIR\\%2\"\n").arg(appName, mainExeName);
            script += "\n";
            script += QString("    WriteRegStr HKLM \"Software\\%1\\%2\" \"\" \"$INSTDIR\"\n").arg(appPublisher, appName);
            script += "    WriteRegStr HKLM \"${PRODUCT_UNINSTALL_KEY}\" \"DisplayName\" \"" + appName + "\"\n";
            script += "    WriteRegStr HKLM \"${PRODUCT_UNINSTALL_KEY}\" \"UninstallString\" \"$INSTDIR\\uninstall.exe\"\n";
            script += "    WriteRegStr HKLM \"${PRODUCT_UNINSTALL_KEY}\" \"DisplayIcon\" \"$INSTDIR\\" + mainExeName + "\"\n";
            script += "    WriteRegStr HKLM \"${PRODUCT_UNINSTALL_KEY}\" \"DisplayVersion\" \"" + appVersionNsis + "\"\n";
            script += "    WriteRegStr HKLM \"${PRODUCT_UNINSTALL_KEY}\" \"Publisher\" \"" + appPublisher + "\"\n";
            script += "    WriteRegStr HKLM \"${PRODUCT_UNINSTALL_KEY}\" \"URLInfoAbout\" \"" + appUrl + "\"\n";
            script += "    WriteRegDWORD HKLM \"${PRODUCT_UNINSTALL_KEY}\" \"NoModify\" 1\n";
            script += "    WriteRegDWORD HKLM \"${PRODUCT_UNINSTALL_KEY}\" \"NoRepair\" 1\n\n";
            script += "    WriteUninstaller \"$INSTDIR\\uninstall.exe\"\n";
            script += "SectionEnd\n\n";

            script += "Section Uninstall\n";
            script += QString("    Delete \"$SMPROGRAMS\\%1\\%1.lnk\"\n").arg(appName);
            script += QString("    RMDir \"$SMPROGRAMS\\%1\"\n").arg(appName);
            script += QString("    Delete \"$DESKTOP\\%1.lnk\"\n").arg(appName);
            script += QString("    DeleteRegKey HKLM \"Software\\%1\\%2\"\n").arg(appPublisher, appName);
            script += QString("    DeleteRegKey HKCU \"Software\\%1\\%2\"\n").arg(appPublisher, appName);
            script += "    DeleteRegKey HKLM \"${PRODUCT_UNINSTALL_KEY}\"\n";
            script += "    DeleteRegKey HKCU \"${PRODUCT_UNINSTALL_KEY}\"\n";
            script += "    RMDir /r \"$INSTDIR\"\n";
            script += "SectionEnd\n\n";

            script += QString("VIProductVersion \"%1\"\n").arg(appVersionNsis);
            script += QString("VIAddVersionKey \"ProductName\" \"%1\"\n").arg(appName);
            script += QString("VIAddVersionKey \"CompanyName\" \"%1\"\n").arg(appPublisher);
            script += QString("VIAddVersionKey \"LegalCopyright\" \"%1\"\n").arg(appCopyright);
            script += QString("VIAddVersionKey \"FileDescription\" \"%1 安装程序\"\n").arg(appName);
            script += QString("VIAddVersionKey \"FileVersion\" \"%1\"\n").arg(appVersionNsis);
        }

        return script;
    } catch (...) {
        log("创建脚本内容失败：未知错误");
        return QString();
    }
}

void MainWindow::onGenerateScript()
{
    generateScript();
}

void MainWindow::onCompileInstaller()
{
    QString nsisPath = ui->nsisDirEdit->text();
    if (nsisPath.isEmpty()) nsisPath = m_nsisDir;

    QString makensis;
    QStringList searchPaths;

    if (!nsisPath.isEmpty()) {
        searchPaths << nsisPath;
    }
    searchPaths << QCoreApplication::applicationDirPath();
    searchPaths << QCoreApplication::applicationDirPath() + "/NSIS";
    searchPaths << "C:/Program Files (x86)/NSIS";
    searchPaths << "C:/Program Files/NSIS";

    bool found = false;
    for (const QString& path : searchPaths) {
        QString candidate = path + "/Bin/makensis.exe";
        if (QFile::exists(candidate)) {
            makensis = candidate;
            nsisPath = path;
            found = true;
            break;
        }

        candidate = path + "/makensis.exe";
        if (QFile::exists(candidate)) {
            makensis = candidate;
            nsisPath = path;
            found = true;
            break;
        }
    }

    if (!found) {
        QMessageBox(QMessageBox::Critical, "错误", "未找到 makensis.exe，请确保 NSIS 已正确安装或已将主程序放在 NSIS 目录下", QMessageBox::Ok, this).exec();
        return;
    }

    log(QString("使用 NSIS 编译器：%1").arg(makensis));

    QString tempDir = getTempDir();
    QString scriptPath = tempDir + "/installer.nsi";
    if (!QFile::exists(scriptPath)) {
        log("脚本不存在，正在生成...");
        generateScript();
    }
    if (!QFile::exists(scriptPath)) {
        QMessageBox(QMessageBox::Critical, "错误", "NSIS 脚本文件不存在", QMessageBox::Ok, this).exec();
        return;
    }

    log(QString("开始编译：%1").arg(scriptPath));

    QString outputFile = ui->outputFileEdit->text();
    if (!outputFile.isEmpty() && QFile::exists(outputFile)) {
        QFile::remove(outputFile);
        log(QString("删除已存在的输出文件：%1").arg(outputFile));
    }

    ui->compileBtn->setEnabled(false);
    ui->oneClickBtn->setEnabled(false);
    m_compileFinished = false;

    updateProgress(0, "正在编译...");

    m_compileWorker = new CompileWorker(makensis, scriptPath);
    connect(m_compileWorker, &CompileWorker::log, this, &MainWindow::onCompileLog);
    connect(m_compileWorker, &CompileWorker::progress, this, &MainWindow::onCompileProgress);
    connect(m_compileWorker, &CompileWorker::finished, this, &MainWindow::onCompileFinished);
    connect(m_compileWorker, &CompileWorker::error, this, [this](const QString& msg) {
        log(QString("编译出错：%1").arg(msg));
    });
    m_compileWorker->start();
}

void MainWindow::onCompileLog(const QString& message)
{
    log(message);
}

void MainWindow::onCompileProgress(int value)
{
    if (!m_compileFinished) {
        updateProgress(value);
    }
}

void MainWindow::onCompileFinished(bool success, int returnCode)
{
    m_compileFinished = true;
    
    if (success) {
        ui->progressBar->setValue(100);
        ui->progressLabel->setText("编译完成");
        log("编译成功！");
        saveDefaultConfig();

        QString outputFile = QFileInfo(ui->outputFileEdit->text()).absoluteFilePath();
        QString outputDir = QFileInfo(outputFile).absolutePath();

        log(QString("安装包已生成：%1").arg(outputFile));

        // 复制到桌面 Output_Setup 文件夹
        QString desktopPath = QStandardPaths::writableLocation(QStandardPaths::DesktopLocation);
        QString desktopOutputDir = desktopPath + "/Output_Setup";
        QDir dir;
        if (!dir.exists(desktopOutputDir)) {
            dir.mkpath(desktopOutputDir);
            log(QString("创建输出目录：%1").arg(desktopOutputDir));
        }

        QString destFile = desktopOutputDir + "/" + QFileInfo(outputFile).fileName();
        if (QFile::exists(destFile)) {
            QFile::remove(destFile);
        }
        if (QFile::copy(outputFile, destFile)) {
            log(QString("已复制到：%1").arg(destFile));
        } else {
            log(QString("复制失败：%1").arg(destFile));
        }

        QMessageBox::StandardButton reply = [&]() { QMessageBox mb(QMessageBox::Question, "编译成功",
            QString("安装包编译成功！\n\n完整路径：\n%1\n\n是否打开所在目录？").arg(outputFile),
            QMessageBox::Yes | QMessageBox::No, this);
            return mb.exec() == QMessageBox::Yes ? QMessageBox::Yes : QMessageBox::No; }();

        if (reply == QMessageBox::Yes) {
            QString winPath = outputFile.replace("/", "\\");
            QProcess::startDetached("explorer.exe", {"/select,", winPath});
        }
    } else {
        ui->progressBar->setValue(0);
        ui->progressLabel->setText("编译失败");
        log(QString("编译失败，错误代码：%1").arg(returnCode));
        QMessageBox(QMessageBox::Critical, "错误", QString("编译失败，错误代码：%1").arg(returnCode), QMessageBox::Ok, this).exec();
    }

    ui->compileBtn->setEnabled(true);
    ui->oneClickBtn->setEnabled(true);
    
    m_compileWorker->deleteLater();
    m_compileWorker = nullptr;
}

void MainWindow::onOneClickPackage()
{
    log("开始一键打包流程...");
    generateScript();

    QString tempDir = getTempDir();
    QString scriptPath = tempDir + "/installer.nsi";
    if (!QFile::exists(scriptPath)) {
        log("脚本生成失败，无法继续编译");
        return;
    }
    log("脚本生成成功，开始编译...");
    onCompileInstaller();
}

void MainWindow::onSaveConfig()
{
    QString file_path = QFileDialog::getSaveFileName(this, "保存配置", "", "JSON Files (*.json);;All Files (*.*)");
    if (!file_path.isEmpty()) {
        QJsonObject config;
        config["source_dir"] = ui->sourceDirEdit->text();
        config["output_file"] = ui->outputFileEdit->text();
        config["main_exe"] = ui->mainExeCombo->currentText();
        config["icon_file"] = ui->iconFileEdit->text();
        config["app_name"] = ui->appNameEdit->text();
        config["app_version"] = ui->appVersionEdit->text();
        config["app_publisher"] = ui->appPublisherEdit->text();
        config["app_copyright"] = ui->appCopyrightEdit->text();
        config["app_url"] = ui->appUrlEdit->text();
        config["install_dir_name"] = ui->installDirEdit->text();
    config["nsis_dir"] = ui->nsisDirEdit->text();
    config["ignored_version"] = m_ignoredVersion;
        config["license_text"] = m_licenseText;

        QFile file(file_path);
        if (file.open(QIODevice::WriteOnly | QIODevice::Text)) {
            file.write(QJsonDocument(config).toJson(QJsonDocument::Indented));
            file.close();
            log(QString("配置已保存：%1").arg(file_path));
            QMessageBox(QMessageBox::Information, "成功", "配置已保存", QMessageBox::Ok, this).exec();
        } else {
            log(QString("保存配置失败：%1").arg(file.errorString()));
            QMessageBox(QMessageBox::Critical, "错误", QString("保存配置失败:\n%1").arg(file.errorString()), QMessageBox::Ok, this).exec();
        }
    }
}

void MainWindow::onLoadConfig()
{
    QString defaultDir = QFileInfo(__FILE__).absolutePath();
    QString file_path = QFileDialog::getOpenFileName(this, "加载配置", defaultDir, "JSON Files (*.json);;All Files (*.*)");
    if (!file_path.isEmpty()) {
        QFile file(file_path);
        if (file.open(QIODevice::ReadOnly | QIODevice::Text)) {
            QByteArray data = file.readAll();
            file.close();

            QJsonDocument doc = QJsonDocument::fromJson(data);
            if (doc.isObject()) {
                QJsonObject config = doc.object();

                if (config.contains("source_dir")) {
                    ui->sourceDirEdit->setText(config["source_dir"].toString());
                    m_sourceDir = config["source_dir"].toString();
                }
                if (config.contains("output_file")) {
                    ui->outputFileEdit->setText(config["output_file"].toString());
                }
                if (config.contains("main_exe")) {
                    QString mainExe = config["main_exe"].toString();
                    m_mainExe = mainExe;
                    int index = ui->mainExeCombo->findText(mainExe);
                    if (index < 0) {
                        ui->mainExeCombo->addItem(mainExe);
                        index = ui->mainExeCombo->count() - 1;
                    }
                    ui->mainExeCombo->setCurrentIndex(index);
                }
                if (config.contains("icon_file")) {
                    ui->iconFileEdit->setText(config["icon_file"].toString());
                }
                if (config.contains("app_name")) {
                    ui->appNameEdit->setText(config["app_name"].toString());
                }
                if (config.contains("app_version")) {
                    ui->appVersionEdit->setText(config["app_version"].toString());
                }
                if (config.contains("app_publisher")) {
                    ui->appPublisherEdit->setText(config["app_publisher"].toString());
                }
                if (config.contains("app_copyright")) {
                    ui->appCopyrightEdit->setText(config["app_copyright"].toString());
                }
                if (config.contains("app_url")) {
                    ui->appUrlEdit->setText(config["app_url"].toString());
                }
                if (config.contains("install_dir_name")) {
                    ui->installDirEdit->setText(config["install_dir_name"].toString());
                }
                if (config.contains("nsis_dir")) {
                    ui->nsisDirEdit->setText(config["nsis_dir"].toString());
                    m_nsisDir = config["nsis_dir"].toString();
                }
                if (config.contains("license_text")) {
                    m_licenseText = config["license_text"].toString();
                }

                log(QString("配置已加载：%1").arg(file_path));
                QMessageBox(QMessageBox::Information, "成功", "配置已加载", QMessageBox::Ok, this).exec();
                loadBuiltinIcons();
            }
        } else {
            log(QString("加载配置失败：%1").arg(file.errorString()));
            QMessageBox(QMessageBox::Critical, "错误", QString("加载配置失败:\n%1").arg(file.errorString()), QMessageBox::Ok, this).exec();
        }
    }
}

void MainWindow::onShowAbout()
{
    // 获取授权状态
    QString licenseStatus;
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
        licenseStatus = "未找到授权文件\n请联系开发者获取授权：\n科技之星1群：669812887\n科技之星总群：561116458";
    } else {
        QFile file(licensePath);
        if (file.open(QIODevice::ReadOnly | QIODevice::Text)) {
            QString encrypted = file.readAll().trimmed();
            file.close();

            if (!encrypted.isEmpty()) {
                QByteArray encryptedBytes = QByteArray::fromBase64(encrypted.toUtf8());
                QByteArray keyBytes = QString("Journeyer+kejizhixing2019").toUtf8();
                QByteArray decryptedBytes = encryptedBytes;
                for (int i = 0; i < decryptedBytes.size(); ++i) {
                    decryptedBytes[i] = decryptedBytes[i] ^ keyBytes[i % keyBytes.size()];
                }
                QString expireDateStr = QString(decryptedBytes);

                QDate expireDate = QDate::fromString(expireDateStr, "yyyy-MM-dd");
                if (expireDate.isValid()) {
                    QDate today = QDate::currentDate();
                    if (expireDate >= today) {
                        int remainingDays = today.daysTo(expireDate);
                        licenseStatus = QString("授权有效\n到期日期：%1\n剩余天数：%2天").arg(expireDateStr).arg(remainingDays);
                    } else {
                        licenseStatus = QString("授权已过期！\n过期日期：%1").arg(expireDateStr);
                    }
                } else {
                    licenseStatus = "授权文件日期格式无效";
                }
            } else {
                licenseStatus = "授权文件为空";
            }
        } else {
            licenseStatus = "无法读取授权文件";
        }
    }

    QString aboutText = QStringLiteral("【授权状态】\n%1\n\n【软件信息】\n版本: Ver.%2\n作者: Journeyer\n\n【社群信息】\n科技之星1群：669812887\n科技之星总群：561116458\n新人报道群：1032931117\n\n注：进群后请群内冒泡或者数字\"1\"避免再出现前段时间因经济纠纷引起的事件，造成群内部分群友损失被骗！\n有任何问题请直接群内艾特@管理员或者群主，避免上当受骗，所因不重视此说明，被骗与本群主及管理员无任何关联。\n\n软件许可与版权声明\n\n版权归属：本软件著作权归开发者所有，受《中华人民共和国著作权法》及国际版权条约保护。\n禁止篡改：严禁逆向工程、反编译、篡改版权信息、修改程序逻辑并二次发布。\n合法使用：使用需遵守国家法律法规，违规使用产生的法律责任由用户自行承担。\n免责声明：软件按现状提供，无任何明示或默示担保，开发者不承担使用过程中产生的各类损失。\n\n—— 请遵守法律法规，尊重知识产权 ——")
        .arg(licenseStatus, VERSION);

    ui->aboutTextEdit->setPlainText(aboutText);
}

void MainWindow::onCheckUpdates()
{
    m_updateChecker = new UpdateChecker(VERSION);
    connect(m_updateChecker, &UpdateChecker::updateAvailable, this, &MainWindow::onUpdateAvailable);
    connect(m_updateChecker, &UpdateChecker::noUpdate, this, &MainWindow::onNoUpdate);
    connect(m_updateChecker, &UpdateChecker::checkError, this, &MainWindow::onUpdateError);
    m_updateChecker->start();
}

void MainWindow::onUpdateAvailable(const QString& latestVersion, const QString& downloadUrl, const QString& releaseNotes)
{
    if (latestVersion == m_ignoredVersion) {
        m_updateChecker->deleteLater();
        m_updateChecker = nullptr;
        return;
    }

    log(QString("发现新版本: %1").arg(latestVersion));

    QString logText = QString("【发现新版本】\n") +
                      QString("最新版本: %1\n").arg(latestVersion) +
                      QString("当前版本: %1\n").arg(VERSION) +
                      QString("下载地址: %1\n").arg(downloadUrl) +
                      QString("\n【更新日志】\n") +
                      releaseNotes;

    ui->updateLogText->setPlainText(logText);

    QMessageBox msgBox;
    msgBox.setIcon(QMessageBox::Information);
    msgBox.setWindowTitle("发现新版本");
    msgBox.setText(QString("发现新版本: %1").arg(latestVersion));
    msgBox.setInformativeText(QString("当前版本: %1\n\n详细更新日志已显示在检查更新选项卡中").arg(VERSION));
    QPushButton* downloadBtn = msgBox.addButton("立即下载", QMessageBox::AcceptRole);
    QPushButton* ignoreBtn = msgBox.addButton("不再提示此版本", QMessageBox::RejectRole);
    msgBox.addButton("稍后提醒", QMessageBox::RejectRole);
    msgBox.exec();

    if (msgBox.clickedButton() == downloadBtn) {
        QDesktopServices::openUrl(QUrl(downloadUrl));
    } else if (msgBox.clickedButton() == ignoreBtn) {
        m_ignoredVersion = latestVersion;
        saveDefaultConfig();
        log(QString("已忽略版本 %1 的更新提示").arg(latestVersion));
    }

    m_updateChecker->deleteLater();
    m_updateChecker = nullptr;
}

void MainWindow::onNoUpdate()
{
    log("当前已是最新版本");
    ui->updateLogText->setPlainText("【检查结果】\n当前已是最新版本: " + VERSION);

    m_updateChecker->deleteLater();
    m_updateChecker = nullptr;
}

void MainWindow::onUpdateError(const QString& errorMsg)
{
    log(QString("检查更新失败: %1").arg(errorMsg));
    ui->updateLogText->setPlainText("【检查结果】\n检查更新失败: " + errorMsg);

    m_updateChecker->deleteLater();
    m_updateChecker = nullptr;
}
