#ifndef MAINWINDOW_H
#define MAINWINDOW_H

#include <QMainWindow>
#include <QMap>

class QLineEdit;
class QPushButton;
class QComboBox;
class QProgressBar;
class QLabel;
class QPlainTextEdit;
class QGroupBox;
class QFrame;
class CompileWorker;
class UpdateChecker;

namespace Ui {
class MainWindow;
}

class MainWindow : public QMainWindow
{
    Q_OBJECT

public:
    explicit MainWindow(QWidget *parent = nullptr);
    ~MainWindow();

    bool eventFilter(QObject* obj, QEvent* event) override;

private slots:
    void onBrowseNSIS();
    void onBrowseSourceDir();
    void onBrowseMainExe();
    void onBrowseIcon();
    void onBrowseOutput();
    void onMainExeSelected(const QString& text);
    void onUseBuiltinIcon();
    void onGenerateScript();
    void onCompileInstaller();
    void onOneClickPackage();
    void onSaveConfig();
    void onLoadConfig();
    void onShowAbout();
    void onCheckUpdates();
    void onEditLicense();
    
    void onCompileLog(const QString& message);
    void onCompileProgress(int value);
    void onCompileFinished(bool success, int returnCode);
    void onUpdateAvailable(const QString& latestVersion, const QString& downloadUrl, const QString& releaseNotes);
    void onNoUpdate();
    void onUpdateError(const QString& errorMsg);

private:
    Ui::MainWindow *ui;
    
    // 配置变量
    QString m_sourceDir;
    QString m_outputFile;
    QString m_iconFile;
    QString m_mainExe;
    QString m_appName;
    QString m_appVersion;
    QString m_appPublisher;
    QString m_appCopyright;
    QString m_appUrl;
    QString m_installDir;
    QString m_licenseText;
    QString m_nsisDir;
    QString m_ignoredVersion;
    
    // NSIS 设置显示控制
    int m_nsisClickCount;
    
    // 工作线程
    CompileWorker* m_compileWorker;
    UpdateChecker* m_updateChecker;
    
    bool m_compileFinished;
    
    // 常量
    const QString VERSION = "1.3.1";
    
    void initUI();
    void setupWindowIcon();
    void loadDefaultConfig();
    void saveDefaultConfig();
    void findNSIS();
    void loadBuiltinIcons();
    void autoDetectIcon(const QString& directory);
    void populateExeCombo(const QString& directory);
    void autoDetectInfo();
    void autoSetOutputFile();
    QString getDefaultLicense();
    QString createLicenseFile(const QString& sourceDir);
    QString getTempDir();
    QString createNSISScript();
    void generateScript();
    void log(const QString& message);
    void updateProgress(int value, const QString& text = QString());
    QString getResourcePath(const QString& filename);
    bool copyDirectory(const QString& srcPath, const QString& dstPath);
    void createZip2ExeShortcut();
};

#endif // MAINWINDOW_H