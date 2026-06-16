;Language: 简体中文 (2052)
;翻译者: Nanlon <nljs.site>

!insertmacro LANGFILE "SimpChinese" "SimpChinese" "中文(简体)" "Hanyu (Jiantizi)"

!ifdef MUI_WELCOMEPAGE
  ${LangFileString} MUI_TEXT_WELCOME_INFO_TITLE "欢迎使用 $(^NameDA) 安装程序"
  ${LangFileString} MUI_TEXT_WELCOME_INFO_TEXT "安装程序将引导您完成 $(^NameDA) 的安装。$\r$\n$\r$\n建议您在开始安装前关闭其他所有应用程序。这样可以更新相关的系统文件，而不必重新启动计算机。$\r$\n$\r$\n$_CLICK"
!endif

!ifdef MUI_UNWELCOMEPAGE
  ${LangFileString} MUI_UNTEXT_WELCOME_INFO_TITLE "欢迎使用 $(^NameDA) 卸载程序"
  ${LangFileString} MUI_UNTEXT_WELCOME_INFO_TEXT "卸载程序将引导您完成 $(^NameDA) 的卸载。$\r$\n$\r$\n在开始卸载之前，请确保 $(^NameDA) 没有在运行。$\r$\n$\r$\n$_CLICK"
!endif

!ifdef MUI_LICENSEPAGE
  ${LangFileString} MUI_TEXT_LICENSE_TITLE "许可协议"
  ${LangFileString} MUI_TEXT_LICENSE_SUBTITLE "安装 $(^NameDA) 之前，请审阅许可条款。"
  ${LangFileString} MUI_INNERTEXT_LICENSE_BOTTOM "如果您接受协议条款，请单击“我同意”继续。您必须接受协议才能安装 $(^NameDA)。"
  ${LangFileString} MUI_INNERTEXT_LICENSE_BOTTOM_CHECKBOX "如果您接受协议条款，请选中下方的复选框。您必须接受协议才能安装 $(^NameDA)。$_CLICK"
  ${LangFileString} MUI_INNERTEXT_LICENSE_BOTTOM_RADIOBUTTONS "如果您接受协议条款，请选择下方的第一个选项。您必须接受协议才能安装 $(^NameDA)。$_CLICK"
!endif

!ifdef MUI_UNLICENSEPAGE
  ${LangFileString} MUI_UNTEXT_LICENSE_TITLE "许可协议"
  ${LangFileString} MUI_UNTEXT_LICENSE_SUBTITLE "卸载 $(^NameDA) 之前，请审阅许可条款。"
  ${LangFileString} MUI_UNINNERTEXT_LICENSE_BOTTOM "如果您接受协议条款，请单击“我同意”继续。您必须接受协议才能卸载 $(^NameDA)。"
  ${LangFileString} MUI_UNINNERTEXT_LICENSE_BOTTOM_CHECKBOX "如果您接受协议条款，请选中下方的复选框。您必须接受协议才能卸载 $(^NameDA)。$_CLICK"
  ${LangFileString} MUI_UNINNERTEXT_LICENSE_BOTTOM_RADIOBUTTONS "如果您接受协议条款，请选择下方的第一个选项。您必须接受协议才能卸载 $(^NameDA)。$_CLICK"
!endif

!ifdef MUI_LICENSEPAGE | MUI_UNLICENSEPAGE
  ${LangFileString} MUI_INNERTEXT_LICENSE_TOP "按 PgDn 键查看协议的其余部分。"
!endif

!ifdef MUI_COMPONENTSPAGE
  ${LangFileString} MUI_TEXT_COMPONENTS_TITLE "选择组件"
  ${LangFileString} MUI_TEXT_COMPONENTS_SUBTITLE "选择您想要安装的 $(^NameDA) 功能。"
!endif

!ifdef MUI_UNCOMPONENTSPAGE
  ${LangFileString} MUI_UNTEXT_COMPONENTS_TITLE "选择组件"
  ${LangFileString} MUI_UNTEXT_COMPONENTS_SUBTITLE "选择您想要卸载的 $(^NameDA) 功能。"
!endif

!ifdef MUI_COMPONENTSPAGE | MUI_UNCOMPONENTSPAGE
  ${LangFileString} MUI_INNERTEXT_COMPONENTS_DESCRIPTION_TITLE "描述"
  !ifndef NSIS_CONFIG_COMPONENTPAGE_ALTERNATIVE
    ${LangFileString} MUI_INNERTEXT_COMPONENTS_DESCRIPTION_INFO "将鼠标悬停在组件上可查看其描述。"
  !else
    ${LangFileString} MUI_INNERTEXT_COMPONENTS_DESCRIPTION_INFO "选择一个组件可查看其描述。"
  !endif
!endif

!ifdef MUI_DIRECTORYPAGE
  ${LangFileString} MUI_TEXT_DIRECTORY_TITLE "选择安装位置"
  ${LangFileString} MUI_TEXT_DIRECTORY_SUBTITLE "选择安装 $(^NameDA) 的文件夹。"
!endif

!ifdef MUI_UNDIRECTORYPAGE
  ${LangFileString} MUI_UNTEXT_DIRECTORY_TITLE "选择卸载位置"
  ${LangFileString} MUI_UNTEXT_DIRECTORY_SUBTITLE "选择从中卸载 $(^NameDA) 的文件夹。"
!endif

!ifdef MUI_INSTFILESPAGE
  ${LangFileString} MUI_TEXT_INSTALLING_TITLE "正在安装"
  ${LangFileString} MUI_TEXT_INSTALLING_SUBTITLE "请稍候，正在安装 $(^NameDA)。"
  ${LangFileString} MUI_TEXT_FINISH_TITLE "安装完成"
  ${LangFileString} MUI_TEXT_FINISH_SUBTITLE "安装程序已成功完成。"
  ${LangFileString} MUI_TEXT_ABORT_TITLE "安装已中止"
  ${LangFileString} MUI_TEXT_ABORT_SUBTITLE "安装程序未能成功完成。"
!endif

!ifdef MUI_UNINSTFILESPAGE
  ${LangFileString} MUI_UNTEXT_UNINSTALLING_TITLE "正在卸载"
  ${LangFileString} MUI_UNTEXT_UNINSTALLING_SUBTITLE "请稍候，正在卸载 $(^NameDA)。"
  ${LangFileString} MUI_UNTEXT_FINISH_TITLE "卸载完成"
  ${LangFileString} MUI_UNTEXT_FINISH_SUBTITLE "卸载已成功完成。"
  ${LangFileString} MUI_UNTEXT_ABORT_TITLE "卸载已中止"
  ${LangFileString} MUI_UNTEXT_ABORT_SUBTITLE "卸载未能成功完成。"
!endif

!ifdef MUI_FINISHPAGE
  ${LangFileString} MUI_TEXT_FINISH_INFO_TITLE "正在完成 $(^NameDA) 安装"
  ${LangFileString} MUI_TEXT_FINISH_INFO_TEXT "$(^NameDA) 已安装到您的计算机上。$\r$\n$\r$\n单击“完成”关闭安装程序。"
  ${LangFileString} MUI_TEXT_FINISH_INFO_REBOOT "要完成 $(^NameDA) 的安装，必须重新启动计算机。是否立即重新启动？"
!endif

!ifdef MUI_UNFINISHPAGE
  ${LangFileString} MUI_UNTEXT_FINISH_INFO_TITLE "正在完成 $(^NameDA) 卸载"
  ${LangFileString} MUI_UNTEXT_FINISH_INFO_TEXT "$(^NameDA) 已从您的计算机上卸载。$\r$\n$\r$\n单击“完成”关闭安装程序。"
  ${LangFileString} MUI_UNTEXT_FINISH_INFO_REBOOT "要完成 $(^NameDA) 的卸载，必须重新启动计算机。是否立即重新启动？"
!endif

!ifdef MUI_FINISHPAGE | MUI_UNFINISHPAGE
  ${LangFileString} MUI_TEXT_FINISH_REBOOTNOW "立即重新启动"
  ${LangFileString} MUI_TEXT_FINISH_REBOOTLATER "我稍后自行重新启动"
  ${LangFileString} MUI_TEXT_FINISH_RUN "运行 $(^NameDA)(&R)"
  ${LangFileString} MUI_TEXT_FINISH_SHOWREADME "显示自述文件(&S)"
  ${LangFileString} MUI_BUTTONTEXT_FINISH "完成(&F)"  
!endif

!ifdef MUI_STARTMENUPAGE
  ${LangFileString} MUI_TEXT_STARTMENU_TITLE "选择“开始”菜单文件夹"
  ${LangFileString} MUI_TEXT_STARTMENU_SUBTITLE "选择用于存放 $(^NameDA) 快捷方式的“开始”菜单文件夹。"
  ${LangFileString} MUI_INNERTEXT_STARTMENU_TOP "选择要在其中创建程序快捷方式的“开始”菜单文件夹。您也可以输入名称来创建新文件夹。"
  ${LangFileString} MUI_INNERTEXT_STARTMENU_CHECKBOX "不创建快捷方式"
!endif

!ifdef MUI_UNCONFIRMPAGE
  ${LangFileString} MUI_UNTEXT_CONFIRM_TITLE "卸载 $(^NameDA)"
  ${LangFileString} MUI_UNTEXT_CONFIRM_SUBTITLE "从您的计算机中移除 $(^NameDA)。"
!endif

!ifdef MUI_ABORTWARNING
  ${LangFileString} MUI_TEXT_ABORTWARNING "您确定要退出 $(^Name) 安装程序吗？"
!endif

!ifdef MUI_UNABORTWARNING
  ${LangFileString} MUI_UNTEXT_ABORTWARNING "您确定要退出 $(^Name) 卸载程序吗？"
!endif

!ifdef MULTIUSER_INSTALLMODEPAGE
  ${LangFileString} MULTIUSER_TEXT_INSTALLMODE_TITLE "选择用户"
  ${LangFileString} MULTIUSER_TEXT_INSTALLMODE_SUBTITLE "选择为哪些用户安装 $(^NameDA)。"
  ${LangFileString} MULTIUSER_INNERTEXT_INSTALLMODE_TOP "选择是仅为您自己安装 $(^NameDA)，还是为此计算机的所有用户安装。$(^ClickNext)"
  ${LangFileString} MULTIUSER_INNERTEXT_INSTALLMODE_ALLUSERS "为此计算机的所有用户安装"
  ${LangFileString} MULTIUSER_INNERTEXT_INSTALLMODE_CURRENTUSER "仅为我安装"
!endif