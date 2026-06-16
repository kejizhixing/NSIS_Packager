#include "licenseeditor.h"
#include <QVBoxLayout>
#include <QHBoxLayout>
#include <QSpacerItem>
#include <QMessageBox>

LicenseEditor::LicenseEditor(const QString& licenseText, QWidget *parent)
    : QDialog(parent)
{
    setWindowTitle("编辑许可证协议");
    setMinimumSize(600, 500);
    resize(600, 500);
    m_defaultLicense = licenseText.isEmpty() ? getDefaultLicense() : licenseText;
    initUI();
}

LicenseEditor::~LicenseEditor()
{
}

void LicenseEditor::initUI()
{
    QVBoxLayout* mainLayout = new QVBoxLayout(this);
    m_licenseTextEdit = new QPlainTextEdit(this);
    m_licenseTextEdit->setPlainText(m_defaultLicense);
    mainLayout->addWidget(m_licenseTextEdit);
    QHBoxLayout* btnLayout = new QHBoxLayout();
    m_resetBtn = new QPushButton("恢复默认", this);
    btnLayout->addWidget(m_resetBtn);
    btnLayout->addStretch();
    m_okBtn = new QPushButton("确定", this);
    m_cancelBtn = new QPushButton("取消", this);
    btnLayout->addWidget(m_okBtn);
    btnLayout->addWidget(m_cancelBtn);
    mainLayout->addLayout(btnLayout);
    connect(m_resetBtn, &QPushButton::clicked, this, &LicenseEditor::onResetDefault);
    connect(m_okBtn, &QPushButton::clicked, this, &LicenseEditor::onOk);
    connect(m_cancelBtn, &QPushButton::clicked, this, &QDialog::reject);
}

QString LicenseEditor::getLicenseText() const
{
    return m_licenseTextEdit->toPlainText();
}

void LicenseEditor::onResetDefault()
{
    m_licenseTextEdit->setPlainText(getDefaultLicense());
    QMessageBox::information(this, "提示", "已恢复默认许可证协议");
}

void LicenseEditor::onOk()
{
    accept();
}

QString LicenseEditor::getDefaultLicense()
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
