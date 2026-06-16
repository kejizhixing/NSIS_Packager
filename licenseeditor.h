#ifndef LICENSEEDITOR_H
#define LICENSEEDITOR_H
#include <QDialog>
#include <QPlainTextEdit>
#include <QPushButton>
class LicenseEditor : public QDialog
{
    Q_OBJECT
public:
    explicit LicenseEditor(const QString& licenseText, QWidget *parent = nullptr);
    ~LicenseEditor();
    QString getLicenseText() const;
private slots:
    void onResetDefault();
    void onOk();
private:
    QPlainTextEdit* m_licenseTextEdit;
    QPushButton* m_resetBtn;
    QPushButton* m_okBtn;
    QPushButton* m_cancelBtn;
    QString m_defaultLicense;
    void initUI();
    QString getDefaultLicense();
};
#endif // LICENSEEDITOR_H
