/********************************************************************************
** Form generated from reading UI file 'licenseeditor.ui'
**
** Created by: Qt User Interface Compiler version 6.5.3
**
** WARNING! All changes made in this file will be lost when recompiling UI file!
********************************************************************************/

#ifndef UI_LICENSEEDITOR_H
#define UI_LICENSEEDITOR_H

#include <QtCore/QVariant>
#include <QtWidgets/QApplication>
#include <QtWidgets/QDialog>
#include <QtWidgets/QHBoxLayout>
#include <QtWidgets/QPlainTextEdit>
#include <QtWidgets/QPushButton>
#include <QtWidgets/QSpacerItem>
#include <QtWidgets/QVBoxLayout>

QT_BEGIN_NAMESPACE

class Ui_LicenseEditor
{
public:
    QVBoxLayout *verticalLayout;
    QPlainTextEdit *licenseTextEdit;
    QHBoxLayout *horizontalLayout;
    QPushButton *resetBtn;
    QSpacerItem *horizontalSpacer;
    QPushButton *okBtn;
    QPushButton *cancelBtn;

    void setupUi(QDialog *LicenseEditor)
    {
        if (LicenseEditor->objectName().isEmpty())
            LicenseEditor->setObjectName("LicenseEditor");
        LicenseEditor->resize(600, 400);
        verticalLayout = new QVBoxLayout(LicenseEditor);
        verticalLayout->setSpacing(6);
        verticalLayout->setContentsMargins(11, 11, 11, 11);
        verticalLayout->setObjectName("verticalLayout");
        licenseTextEdit = new QPlainTextEdit(LicenseEditor);
        licenseTextEdit->setObjectName("licenseTextEdit");

        verticalLayout->addWidget(licenseTextEdit);

        horizontalLayout = new QHBoxLayout();
        horizontalLayout->setSpacing(6);
        horizontalLayout->setObjectName("horizontalLayout");
        resetBtn = new QPushButton(LicenseEditor);
        resetBtn->setObjectName("resetBtn");

        horizontalLayout->addWidget(resetBtn);

        horizontalSpacer = new QSpacerItem(40, 20, QSizePolicy::Expanding, QSizePolicy::Minimum);

        horizontalLayout->addItem(horizontalSpacer);

        okBtn = new QPushButton(LicenseEditor);
        okBtn->setObjectName("okBtn");

        horizontalLayout->addWidget(okBtn);

        cancelBtn = new QPushButton(LicenseEditor);
        cancelBtn->setObjectName("cancelBtn");

        horizontalLayout->addWidget(cancelBtn);


        verticalLayout->addLayout(horizontalLayout);


        retranslateUi(LicenseEditor);

        QMetaObject::connectSlotsByName(LicenseEditor);
    } // setupUi

    void retranslateUi(QDialog *LicenseEditor)
    {
        LicenseEditor->setWindowTitle(QCoreApplication::translate("LicenseEditor", "\347\274\226\350\276\221\350\256\270\345\217\257\350\257\201\345\215\217\350\256\256", nullptr));
        resetBtn->setText(QCoreApplication::translate("LicenseEditor", "\346\201\242\345\244\215\351\273\230\350\256\244", nullptr));
        okBtn->setText(QCoreApplication::translate("LicenseEditor", "\347\241\256\345\256\232", nullptr));
        cancelBtn->setText(QCoreApplication::translate("LicenseEditor", "\345\217\226\346\266\210", nullptr));
    } // retranslateUi

};

namespace Ui {
    class LicenseEditor: public Ui_LicenseEditor {};
} // namespace Ui

QT_END_NAMESPACE

#endif // UI_LICENSEEDITOR_H
