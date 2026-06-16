!include LogicLib.nsh
!include Sections.nsh
!include WinMessages.nsh

!include FontUtils.nsh

Name FontUtils
OutFile FontUtils.exe

RequestExecutionLevel admin

XPStyle on
InstallColors /windows
ShowInstDetails show

Page components
Page instfiles

# 测试代码使用非 $FONT 路径
!define USER_INSTALL_PATH

Section /o "Install Inconsolata Font" SEC_INSTALL

!ifdef USER_INSTALL_PATH

	# 将字体释放到非 $FONTS 路径中并安装，即不需要复制到 $FONTS 路径。
	# 这里的示例路径为：$LOCALAPPDATA\Microsoft\Windows\Fonts
	File "/oname=$LOCALAPPDATA\Microsoft\Windows\Fonts\Inconsolata.otf" ".\Inconsolata.otf"
	# 从非 $FONTS 路径安装字体请指定完整路径。
	${InstallFontFile} "$LOCALAPPDATA\Microsoft\Windows\Fonts\Inconsolata.otf"

!else

	# 将字体释放到 $FONTS 中并安装。
	File "/oname=$FONTS\Inconsolata.otf" ".\Inconsolata.otf"
	# 从 $FONTS 路径安装只需指定文件名即可。
	${InstallFontFile} "Inconsolata.otf"

!endif

SectionEnd

Section /o "Remove Inconsolata Font" SEC_REMOVE

!ifdef USER_INSTALL_PATH

	# 从非 $FONTS 路径中卸载字体，请指定完整路径。
	${RemoveFontFile} "$LOCALAPPDATA\Microsoft\Windows\Fonts\Inconsolata.otf"

	# 并删除字体文件，删除文件需始终指定完整路径。
	ClearErrors
	Delete /REBOOTOK "$LOCALAPPDATA\Microsoft\Windows\Fonts\Inconsolata.otf"
	IfErrors 0 lb_delete_success
	DetailPrint "Can not delete font file."
	lb_delete_success:

!else

	# 从 $FONTS 路径中卸载字体，只需指定文件名即可。
	${RemoveFontFile} "Inconsolata.otf"

	# 并删除字体文件，删除文件需始终指定完整路径。
	ClearErrors
	Delete /REBOOTOK "$FONTS\Inconsolata.otf"
	IfErrors 0 lb_delete_success
	DetailPrint "Can not delete font file."
	lb_delete_success:

!endif

SectionEnd

Function .onInit
	InitPluginsDir

!ifdef USER_INSTALL_PATH

	${If} ${FileExists} "$LOCALAPPDATA\Microsoft\Windows\Fonts\Inconsolata.otf"
		StrCpy $0 ${SEC_REMOVE}
	${Else}
		StrCpy $0 ${SEC_INSTALL}
	${EndIf}

!else

	${If} ${FileExists} "$FONTS\Inconsolata.otf"
		StrCpy $0 ${SEC_REMOVE}
	${Else}
		StrCpy $0 ${SEC_INSTALL}
	${EndIf}

!endif

	SectionGetFlags $0 $1
	IntOp $1 $1 | ${SF_SELECTED}
	SectionSetFlags $0 $1
FunctionEnd

Function .onSelChange
	!insertmacro StartRadioButtons $0
	!insertmacro RadioButton ${SEC_INSTALL}
	!insertmacro RadioButton ${SEC_REMOVE}
	!insertmacro EndRadioButtons
FunctionEnd