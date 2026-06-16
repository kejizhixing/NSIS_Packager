横幅插件
--------

Banner 插件显示一个带有可自定义文本的横幅。它使用 UI 的 IDD_VERIFY 对话框。

有三个函数 - show、getWindow 和 destroy。

用法
----

Banner::show "要显示的文本"

[可选] Banner::getWindow

Banner::destroy

请参阅 Example.nsi 查看示例。

Modern UI
---------

Modern UI 在 IDD_VERIFY 对话框上有两个标签。要更改所有文本，请使用：

Banner::show /set 76 "文本 1（替换"Please wait while Setup is loading..."）" "普通文本"

自定义 UI
---------

如果您的 IDD_VERIFY 对话框上有更多标签，可以使用多个 /set 参数来更改文本。

示例：

Banner::show /set 76 "文本 #1" /set 54 "文本 #2" "普通文本"

/set 的第二个参数是控件 ID。

更多技巧
--------

如果使用 /set 设置主字符串（IDC_STR, 1030），可以为窗口标题和主字符串指定不同的字符串。

如果使用空字符串作为主字符串（Banner::show ""），横幅窗口将不会显示在任务栏上。

致谢
----

brainsucker 和 kichik 的联合成果
