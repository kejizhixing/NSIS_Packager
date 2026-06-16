StartMenu.dll 显示一个自定义页面，允许用户选择开始菜单程序文件夹来放置快捷方式。

要显示对话框，请使用 Select 函数。此函数有一个必需参数（程序组默认名称）
以及一些可选的开关：
  /autoadd - 自动将程序名称添加到所选文件夹
  /noicon - 不在左上角显示图标
  /text [请选择...] - 将顶部文本设置为自定义内容，
                      替代默认的"Select the Start Menu folder in which..."
  /lastused [文件夹] - 将编辑框设置为特定文件夹值。
                       使用此选项使插件记住用户上次选择的文件夹
  /checknoshortcuts 文本 - 显示带有指定文本的复选框。
                           如果用户选中此框，返回值将以 > 作为
                           首字符，您不应创建程序组。
  /rtl - 将选择对话框上每个控件的方向设置为
         从右到左（RTL）。这意味着页面上显示的所有文本
         都将右对齐。

开关的顺序无关紧要，但必需参数必须放在所有开关之后。
必需参数之后的每个开关都将被忽略并留在堆栈上。

该函数将 "success"、"cancel" 或错误信息推入堆栈。如果没有错误
且用户未按取消，它将在 "success" 之后推送所选文件夹名称。
如果用户选中了"不创建快捷方式"复选框，结果将以 '>' 为前缀。
该函数不推送完整路径，只推送选中的子文件夹。由您决定将其
放在当前用户还是所有用户的开始菜单中。

要设置页面上控件的属性（如颜色和字体），请使用 Init 和 Show
而不是 Select。Init 将页面的 HWND 或错误字符串推入堆栈。例如：

StartMenu::Init "Test"
Pop $0
IntCmp $0 0 failed
GetDlgItem $0 $0 1003
SetCtlColors $0 "" FF0000
StartMenu::Show
# 此处继续与 Select 相同的操作
failed:

请查看 Example.nsi 获取完整示例（不使用 Init 和 Select）。

作者：Amir Szekely（即 KiCHiK）
