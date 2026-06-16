;------------------------
;默认 NSIS 配置文件
;------------------------

;编译任何 NSIS 安装程序时都会包含此头文件，
;您可以使用它向每个编译的安装程序添加脚本代码。

;此文件被视为位于您的脚本目录中。
;使用相对路径时，文件必须位于您的构建目录中。

;------------------------
;示例
;------------------------

;使用可执行压缩器（如 UPX / Petite）压缩安装程序 exehead。

;路径应为绝对路径，以便从任何位置构建。
;请注意，可执行压缩器不应压缩第一个图标。

;!packhdr temp.dat '"C:\Program Files\upx\upx" -9 -q temp.dat'
;!packhdr temp.dat '"C:\Program Files\petite\petite" -9 -b0 -r** -p0 -y temp.dat'

;------------------------

;设置默认压缩器

;SetCompressor bzip2

;------------------------

;更改默认图标

;Icon "${NSISDIR}\Contrib\Graphics\Icons\arrow-install.ico"
;UninstallIcon "${NSISDIR}\Contrib\Graphics\Icons\arrow-uninstall.ico"

;------------------------

;定义符号

;!define COMPANYNAME "bla"

;------------------------
;Modern UI
;------------------------

;Modern UI 将在处理设置之前插入 MUI_NSISCONF 宏。
;您可以在此处为 Modern UI 设置默认值。

;------------------------

!define MUI_INSERT_NSISCONF

!macro MUI_NSISCONF

  ;示例：更改默认的 Modern UI 图标

  ;!ifndef MUI_ICON & MUI_UNICON
  ;  !define MUI_ICON "${NSISDIR}\Contrib\Graphics\Icons\arrow-install.ico"
  ;  !define MUI_UNICON "${NSISDIR}\Contrib\Graphics\Icons\arrow-uninstall.ico"
  ;!endif

!macroend