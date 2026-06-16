;NSIS Setup Script
;--------------------------------

!pragma warning error all
!pragma warning warning 7010 ; File /NonFatal

!define VER_MAJOR '3'
!define VER_MINOR '12'
!ifdef VER_MAJOR & VER_MINOR
  !define /ifndef VER_REVISION 0
  !define /ifndef VER_BUILD 0
!endif

!define /ifndef VERSION '3.12'

;--------------------------------
;Configuration

!if ${NSIS_PTR_SIZE} > 4
  !define BITS 64
  !define NAMESUFFIX " (64 bit)"
!else
  !define BITS 32
  !define NAMESUFFIX ""
!endif

!ifndef OUTFILE
  !define OUTFILE "..\NSIS${BITS}-${VERSION}-zh-Setup.exe"
  !searchreplace OUTFILE "${OUTFILE}" NSIS32 NSIS
!endif

OutFile "${OUTFILE}"
SetDateSave off
SetCompressor lzma
ShowUninstDetails show
AutoCloseWindow true
ManifestDPIAware system

InstType "完全安装"
InstType "精简安装"
InstType "最小安装"

InstallDir $PROGRAMFILES${BITS}\NSIS
InstallDirRegKey HKLM Software\NSIS ""

RequestExecutionLevel admin

;--------------------------------
;Header Files

!include "MUI2.nsh"
!include "Sections.nsh"
!include "LogicLib.nsh"
!include "Memento.nsh"
!include "WordFunc.nsh"
!include "Util.nsh"
!include "Integration.nsh"

;--------------------------------
;Configuration

;Names
Name "NSIS"
Caption "NSIS ${VERSION}${NAMESUFFIX} 汉化增强版 安装"

!define REG_UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\NSIS"

;Memento Settings
!define MEMENTO_REGISTRY_ROOT HKLM
!define MEMENTO_REGISTRY_KEY "${REG_UNINST_KEY}"

;Interface Settings
!define MUI_ABORTWARNING

!define MUI_ICON "${NSISDIR}\Contrib\Graphics\Icons\nsis3-install.ico"
!define MUI_UNICON "${NSISDIR}\Contrib\Graphics\Icons\nsis3-uninstall.ico"

!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "${NSISDIR}\Contrib\Graphics\Header\nsis3-branding-r.bmp"
!define MUI_WELCOMEFINISHPAGE_BITMAP "${NSISDIR}\Contrib\Graphics\Wizard\nsis3-branding.bmp"

!define MUI_COMPONENTSPAGE_SMALLDESC

;Pages
!define MUI_WELCOMEPAGE_TITLE "欢迎使用 NSIS ${VERSION} 安装向导"
!define MUI_WELCOMEPAGE_TEXT "本向导将指引您完成 NSIS v${VERSION} 的安装。$\r$\n$\r$\nNullsoft Scriptable Install System 是一个专业的 Windows 安装程序制作软件，包含了现代用户界面、LZMA压缩、多语言支持和一个轻量级的插件系统。$\r$\n$\r$\n$_CLICK"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "..\COPYING"
!ifdef VER_MAJOR & VER_MINOR & VER_REVISION & VER_BUILD
Page custom PageReinstall PageLeaveReinstall
!endif
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES

!define MUI_FINISHPAGE_LINK "访问NSIS网站以获取最新消息、常见问题解答和支持"
!define MUI_FINISHPAGE_LINK_LOCATION "http://nsis.sf.net/"

!insertmacro MUI_PAGE_FINISH

;--------------------------------
;Languages

!insertmacro MUI_LANGUAGE "SimpChinese"

;--------------------------------
;Version information

!ifdef VER_MAJOR & VER_MINOR & VER_REVISION & VER_BUILD
VIProductVersion ${VER_MAJOR}.${VER_MINOR}.${VER_REVISION}.${VER_BUILD}
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "FileDescription" "NSIS Setup"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "ProductName" "NSIS Setup"
VIAddVersionKey "LegalCopyright" "http://nsis.sf.net/License"
!endif

;--------------------------------
;Installer Sections

showinstdetails nevershow
ShowUninstDetails nevershow


!macro InstallPlugin pi
  !if ${BITS} >= 64
    File "/oname=$InstDir\Plugins\amd64-unicode\${pi}.dll" ..\Plugins\amd64-unicode\${pi}.dll
  !else
    File "/oname=$InstDir\Plugins\x86-ansi\${pi}.dll" ..\Plugins\x86-ansi\${pi}.dll
    File "/oname=$InstDir\Plugins\x86-unicode\${pi}.dll" ..\Plugins\x86-unicode\${pi}.dll
  !endif
!macroend

!macro InstallStub stub
  !if ${BITS} >= 64
    File ..\Stubs\${stub}-amd64-unicode
  !else
    File ..\Stubs\${stub}-x86-ansi
    File ..\Stubs\${stub}-x86-unicode
  !endif
!macroend

${MementoSection} "核心文件(必选)" SecCore

  SetDetailsPrint textonly
  DetailPrint "正在安装 NSIS 核心文件..."
  SetDetailsPrint listonly

  SectionIn 1 2 3 RO
  SetOutPath $INSTDIR

  IfFileExists $INSTDIR\nsisconf.nsi "" +2
  Rename $INSTDIR\nsisconf.nsi $INSTDIR\nsisconf.nsh
  SetOverwrite off
  File ..\nsisconf.nsh

  SetOverwrite on
  File ..\makensis.exe
  File ..\makensisw.exe
  File ..\COPYING
  File ..\NSIS.chm
  !pragma verifychm "..\NSIS.chm"
  !if /FileExists "..\NSIS.exe"
    !if /FileExists "..\NSIS.exe.manifest"
      File "..\NSIS.exe.manifest"
    !endif
  !else
    !define NO_NSISMENU_HTML 1
    !makensis '-v2 "NSISMenu.nsi" "-XOutFile ..\NSIS.exe"' = 0
  !endif
  File ..\NSIS.exe
  File ..\NSIS图文教程集锦.chm
  File ..\NSIS插件教程合集.chm

  SetOutPath $INSTDIR\Bin
  File ..\Bin\makensis.exe
!ifdef USE_NEW_ZLIB
  File ..\Bin\zlib.dll
!else
  File ..\Bin\zlib1.dll
!endif

  SetOutPath $INSTDIR\Stubs
  File ..\Stubs\uninst
  !insertmacro InstallStub bzip2
  !insertmacro InstallStub bzip2_solid
  !insertmacro InstallStub lzma
  !insertmacro InstallStub lzma_solid
  !insertmacro InstallStub zlib
  !insertmacro InstallStub zlib_solid


  SetOutPath $INSTDIR\Include
  File ..\Include\WinMessages.nsh
  File ..\Include\Sections.nsh
  File ..\Include\Library.nsh
  File ..\Include\UpgradeDLL.nsh
  File ..\Include\LogicLib.nsh
  File ..\Include\StrFunc.nsh
  File ..\Include\Colors.nsh
  File ..\Include\FileFunc.nsh
  File ..\Include\TextFunc.nsh
  File ..\Include\WordFunc.nsh
  File ..\Include\WinVer.nsh
  File ..\Include\x64.nsh
  File ..\Include\Memento.nsh
  File ..\Include\LangFile.nsh
  File ..\Include\InstallOptions.nsh
  File ..\Include\MultiUser.nsh
  File ..\Include\VB6RunTime.nsh
  File ..\Include\Util.nsh
  File ..\Include\Integration.nsh
  File ..\Include\WinCore.nsh
  File ..\Include\UsefulLib.nsh
  File ..\Include\FontUtils.nsh

  SetOutPath $INSTDIR\Include\Win
  File ..\Include\Win\WinDef.nsh
  File ..\Include\Win\WinError.nsh
  File ..\Include\Win\WinNT.nsh
  File ..\Include\Win\WinUser.nsh
  File ..\Include\Win\COM.nsh
  File ..\Include\Win\Propkey.nsh
  File ..\Include\Win\RestartManager.nsh

  SetOutPath $INSTDIR\Docs\StrFunc
  File ..\Docs\StrFunc\StrFunc.txt

  SetOutPath $INSTDIR\Docs\MultiUser
  File ..\Docs\MultiUser\Readme.html

  SetOutPath $INSTDIR\Docs\makensisw
  File ..\Docs\makensisw\*.txt

  Delete $INSTDIR\makensis.htm
  Delete $INSTDIR\Docs\*.html
  Delete $INSTDIR\Docs\style.css
  RMDir $INSTDIR\Docs

  SetOutPath $INSTDIR\Bin
  !if ${BITS} >= 64
    File /NonFatal  ..\Bin\RegTool-x86.bin
    File            ..\Bin\RegTool-amd64.bin
  !else
    File            ..\Bin\RegTool-x86.bin
    !if /FileExists ..\Bin\RegTool-amd64.bin ; It is unlikely that this exists, avoid the /NonFatal warning.
      File          ..\Bin\RegTool-amd64.bin
    !endif
  !endif

  CreateDirectory $INSTDIR\Plugins\x86-ansi
  CreateDirectory $INSTDIR\Plugins\x86-unicode
  !if ${BITS} >= 64
    CreateDirectory $INSTDIR\Plugins\amd64-unicode
  !endif
  !insertmacro InstallPlugin TypeLib

  ReadRegStr $R0 HKCR ".nsi" ""
  StrCmp $R0 "NSISFile" 0 +2
    DeleteRegKey HKCR "NSISFile"

  WriteRegStr HKCR ".nsi" "" "NSIS.Script"
  WriteRegStr HKCR ".nsi" "PerceivedType" "text"
  WriteRegStr HKCR "NSIS.Script" "" "NSIS 脚本文件"
  WriteRegStr HKCR "NSIS.Script\DefaultIcon" "" "$INSTDIR\makensisw.exe,1"
  ReadRegStr $R0 HKCR "NSIS.Script\shell\open\command" ""
  ${If} $R0 == ""
    WriteRegStr HKCR "NSIS.Script\shell" "" "open"
    WriteRegStr HKCR "NSIS.Script\shell\open\command" "" 'notepad.exe "%1"'
  ${EndIf}
  WriteRegStr HKCR "NSIS.Script\shell\compile" "" "编译 NSIS 脚本"
  WriteRegStr HKCR "NSIS.Script\shell\compile\command" "" '"$INSTDIR\makensisw.exe" "%1"'
  WriteRegStr HKCR "NSIS.Script\shell\compile-compressor" "" "编译 NSIS 脚本 (选择压缩方式)"
  WriteRegStr HKCR "NSIS.Script\shell\compile-compressor\command" "" '"$INSTDIR\makensisw.exe" /ChooseCompressor "%1"'

  ReadRegStr $R0 HKCR ".nsh" ""
  StrCmp $R0 "NSHFile" 0 +2
    DeleteRegKey HKCR "NSHFile"

  WriteRegStr HKCR ".nsh" "" "NSIS.Header"
  WriteRegStr HKCR ".nsh" "PerceivedType" "text"
  WriteRegStr HKCR "NSIS.Header" "" "NSIS 头文件"
  WriteRegStr HKCR "NSIS.Header\DefaultIcon" "" "$INSTDIR\makensisw.exe,2"
  ReadRegStr $R0 HKCR "NSIS.Header\shell\open\command" ""
  ${If} $R0 == ""
    WriteRegStr HKCR "NSIS.Header\shell" "" "open"
    WriteRegStr HKCR "NSIS.Header\shell\open\command" "" 'notepad.exe "%1"'
  ${EndIf}

  ${NotifyShell_AssocChanged}

${MementoSectionEnd}

${MementoSection} "脚本示例" SecExample

  SetDetailsPrint textonly
  DetailPrint "正在安装 脚本示例..."
  SetDetailsPrint listonly

  SectionIn 1 2
  SetOutPath $INSTDIR\Examples
  File ..\Examples\makensis.nsi
  File ..\Examples\example1.nsi
  File ..\Examples\example2.nsi
  File ..\Examples\AppGen.nsi
  File ..\Examples\install-per-user.nsi
  File ..\Examples\install-shared.nsi
  File ..\Examples\waplugin.nsi
  File ..\Examples\bigtest.nsi
  File ..\Examples\primes.nsi
  File ..\Examples\rtest.nsi
  File ..\Examples\gfx.nsi
  File ..\Examples\one-section.nsi
  File ..\Examples\languages.nsi
  File ..\Examples\Library.nsi
  File ..\Examples\VersionInfo.nsi
  File ..\Examples\LogicLib.nsi
  File ..\Examples\silent.nsi
  File ..\Examples\StrFunc.nsi
  File ..\Examples\FileFunc.nsi
  File ..\Examples\FileFunc.ini
  File ..\Examples\FileFuncTest.nsi
  File ..\Examples\TextFunc.nsi
  File ..\Examples\TextFunc.ini
  File ..\Examples\TextFuncTest.nsi
  File ..\Examples\WordFunc.nsi
  File ..\Examples\WordFunc.ini
  File ..\Examples\WordFuncTest.nsi
  File ..\Examples\Memento.nsi
  File ..\Examples\MultiUser.nsi
  File ..\Examples\unicode.nsi
  File ..\Examples\NSISMenu.nsi
  File ..\Examples\FontUtils.nsi

  SetOutPath $INSTDIR\Examples\Plugin
  File ..\Examples\Plugin\exdll.c
  File ..\Examples\Plugin\exdll.dpr
  File ..\Examples\Plugin\exdll.dsp
  File ..\Examples\Plugin\exdll.dsw
  File ..\Examples\Plugin\exdll_with_unit.dpr
  File ..\Examples\Plugin\exdll-vs2008.sln
  File ..\Examples\Plugin\exdll-vs2008.vcproj
  File ..\Examples\Plugin\extdll.inc
  File ..\Examples\Plugin\nsis.pas

  SetOutPath $INSTDIR\Examples\Plugin\nsis
  File ..\Examples\Plugin\nsis\pluginapi.h
  File /nonfatal ..\Examples\Plugin\nsis\pluginapi*.lib
  File ..\Examples\Plugin\nsis\api.h
  File ..\Examples\Plugin\nsis\nsis_tchar.h

${MementoSectionEnd}

${MementoSection} "开始菜单快捷方式" SecShortcuts

  SetDetailsPrint textonly
  DetailPrint "正在创建 开始菜单快捷方式..."
  SetDetailsPrint listonly

  SectionIn 1 2
  SetOutPath $INSTDIR
  CreateShortcut "$SMPROGRAMS\NSIS${NAMESUFFIX}.lnk" "$INSTDIR\NSIS.exe"

${MementoSectionEnd}

SectionGroup "用户界面" SecInterfaces

${MementoSection} "现代用户界面" SecInterfacesModernUI

  SetDetailsPrint textonly
  DetailPrint "正在安装 用户界面 | 现代用户界面..."
  SetDetailsPrint listonly

  SectionIn 1 2

  SetOutPath "$INSTDIR\Examples\Modern UI"
  File "..\Examples\Modern UI\Basic.nsi"
  File "..\Examples\Modern UI\HeaderBitmap.nsi"
  File "..\Examples\Modern UI\MultiLanguage.nsi"
  File "..\Examples\Modern UI\StartMenu.nsi"
  File "..\Examples\Modern UI\WelcomeFinish.nsi"

  SetOutPath "$INSTDIR\Contrib\Modern UI"
  File "..\Contrib\Modern UI\System.nsh"
  File "..\Contrib\Modern UI\ioSpecial.ini"

  SetOutPath "$INSTDIR\Docs\Modern UI"
  File "..\Docs\Modern UI\Readme.html"
  File "..\Docs\Modern UI\Changelog.txt"
  File "..\Docs\Modern UI\License.txt"

  SetOutPath "$INSTDIR\Docs\Modern UI\images"
  File "..\Docs\Modern UI\images\header.gif"
  File "..\Docs\Modern UI\images\screen1.png"
  File "..\Docs\Modern UI\images\screen2.png"
  File "..\Docs\Modern UI\images\open.gif"
  File "..\Docs\Modern UI\images\closed.gif"

  SetOutPath $INSTDIR\Contrib\UIs
  File "..\Contrib\UIs\modern.exe"
  File "..\Contrib\UIs\modern_headerbmp.exe"
  File "..\Contrib\UIs\modern_headerbmpr.exe"
  File "..\Contrib\UIs\modern_nodesc.exe"
  File "..\Contrib\UIs\modern_smalldesc.exe"

  SetOutPath $INSTDIR\Include
  File "..\Include\MUI.nsh"

  SetOutPath "$INSTDIR\Contrib\Modern UI 2"
  File "..\Contrib\Modern UI 2\Deprecated.nsh"
  File "..\Contrib\Modern UI 2\Interface.nsh"
  File "..\Contrib\Modern UI 2\Localization.nsh"
  File "..\Contrib\Modern UI 2\MUI2.nsh"
  File "..\Contrib\Modern UI 2\Pages.nsh"

  SetOutPath "$INSTDIR\Contrib\Modern UI 2\Pages"
  File "..\Contrib\Modern UI 2\Pages\Components.nsh"
  File "..\Contrib\Modern UI 2\Pages\Directory.nsh"
  File "..\Contrib\Modern UI 2\Pages\Finish.nsh"
  File "..\Contrib\Modern UI 2\Pages\InstallFiles.nsh"
  File "..\Contrib\Modern UI 2\Pages\License.nsh"
  File "..\Contrib\Modern UI 2\Pages\StartMenu.nsh"
  File "..\Contrib\Modern UI 2\Pages\UninstallConfirm.nsh"
  File "..\Contrib\Modern UI 2\Pages\Welcome.nsh"

  SetOutPath "$INSTDIR\Docs\Modern UI 2"
  File "..\Docs\Modern UI 2\Readme.html"
  File "..\Docs\Modern UI 2\License.txt"

  SetOutPath "$INSTDIR\Docs\Modern UI 2\images"
  File "..\Docs\Modern UI 2\images\header.gif"
  File "..\Docs\Modern UI 2\images\screen1.png"
  File "..\Docs\Modern UI 2\images\screen2.png"
  File "..\Docs\Modern UI 2\images\open.gif"
  File "..\Docs\Modern UI 2\images\closed.gif"

  SetOutPath $INSTDIR\Include
  File "..\Include\MUI2.nsh"

${MementoSectionEnd}

${MementoSection} "默认用户界面" SecInterfacesDefaultUI

  SetDetailsPrint textonly
  DetailPrint "正在安装 用户界面 | 默认用户界面..."
  SetDetailsPrint listonly

  SectionIn 1

  SetOutPath "$INSTDIR\Contrib\UIs"
  File "..\Contrib\UIs\default.exe"

${MementoSectionEnd}

${MementoSection} "微型用户界面" SecInterfacesTinyUI

  SetDetailsPrint textonly
  DetailPrint "正在安装 用户界面 | 微型用户界面..."
  SetDetailsPrint listonly

  SectionIn 1

  SetOutPath "$INSTDIR\Contrib\UIs"
  File "..\Contrib\UIs\sdbarker_tiny.exe"

${MementoSectionEnd}

SectionGroupEnd

${MementoSection} "图标与位图" SecGraphics

  SetDetailsPrint textonly
  DetailPrint "正在安装 图标与位图..."
  SetDetailsPrint listonly

  SectionIn 1

  Delete $INSTDIR\Contrib\Icons\*.ico
  Delete $INSTDIR\Contrib\Icons\*.bmp
  RMDir $INSTDIR\Contrib\Icons
  SetOutPath $INSTDIR\Contrib\Graphics
  File /r "..\Contrib\Graphics\*.ico"
  File /r "..\Contrib\Graphics\*.bmp"
${MementoSectionEnd}

${MementoSection} "语言文件" SecLangFiles

  SetDetailsPrint textonly
  DetailPrint "正在安装 语言文件..."
  SetDetailsPrint listonly

  SectionIn 1

  SetOutPath "$INSTDIR\Contrib\Language files"
  File "..\Contrib\Language files\*.nlf"

  SetOutPath $INSTDIR\Bin
  File ..\Bin\MakeLangID.exe

  ${If} ${SectionIsSelected} ${SecInterfacesModernUI}
    SetOutPath "$INSTDIR\Contrib\Language files"
    File "..\Contrib\Language files\*.nsh"
  ${EndIf}

${MementoSectionEnd}

SectionGroup "工具" SecTools

${MementoSection} "Zip2Exe" SecToolsZ2E

  SetDetailsPrint textonly
  DetailPrint "正在安装 工具 | Zip2Exe..."
  SetDetailsPrint listonly

  SectionIn 1

  SetOutPath $INSTDIR\Bin
  File ..\Bin\zip2exe.exe
  SetOutPath $INSTDIR\Contrib\zip2exe
  File ..\Contrib\zip2exe\Base.nsh
  File ..\Contrib\zip2exe\Modern.nsh
  File ..\Contrib\zip2exe\Classic.nsh

${MementoSectionEnd}

SectionGroupEnd

SectionGroup "插件" SecPluginsPlugins

${MementoSection} "Banner" SecPluginsBanner

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Banner..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin Banner
  SetOutPath $INSTDIR\Docs\Banner
  File ..\Docs\Banner\Readme.txt
  SetOutPath $INSTDIR\Examples\Banner
  File ..\Examples\Banner\Example.nsi
${MementoSectionEnd}

${MementoSection} "Language DLL" SecPluginsLangDLL

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Language DLL..."
  SetDetailsPrint listonly

  SectionIn 1
  !insertmacro InstallPlugin LangDLL
${MementoSectionEnd}

${MementoSection} "nsExec" SecPluginsnsExec

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | nsExec..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin nsExec
  SetOutPath $INSTDIR\Docs\nsExec
  File ..\Docs\nsExec\nsExec.txt
  SetOutPath $INSTDIR\Examples\nsExec
  File ..\Examples\nsExec\test.nsi
${MementoSectionEnd}

${MementoSection} "Splash" SecPluginsSplash

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Splash..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin Splash
  SetOutPath $INSTDIR\Docs\Splash
  File ..\Docs\Splash\splash.txt
  SetOutPath $INSTDIR\Examples\Splash
  File ..\Examples\Splash\Example.nsi
${MementoSectionEnd}

${MementoSection} "AdvSplash" SecPluginsSplashT

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | AdvSplash..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin AdvSplash
  SetOutPath $INSTDIR\Docs\AdvSplash
  File ..\Docs\AdvSplash\advsplash.txt
  SetOutPath $INSTDIR\Examples\AdvSplash
  File ..\Examples\AdvSplash\Example.nsi
${MementoSectionEnd}

${MementoSection} "BgImage" SecPluginsBgImage

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | BgImage..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin BgImage
  SetOutPath $INSTDIR\Docs\BgImage
  File ..\Docs\BgImage\BgImage.txt
  SetOutPath $INSTDIR\Examples\BgImage
  File ..\Examples\BgImage\Example.nsi
${MementoSectionEnd}

${MementoSection} "InstallOptions" SecPluginsIO

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | InstallOptions..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin InstallOptions
  SetOutPath $INSTDIR\Docs\InstallOptions
  File ..\Docs\InstallOptions\Readme.html
  File ..\Docs\InstallOptions\Changelog.txt
  SetOutPath $INSTDIR\Examples\InstallOptions
  File ..\Examples\InstallOptions\test.ini
  File ..\Examples\InstallOptions\test.nsi
  File ..\Examples\InstallOptions\testimgs.ini
  File ..\Examples\InstallOptions\testimgs.nsi
  File ..\Examples\InstallOptions\testlink.ini
  File ..\Examples\InstallOptions\testlink.nsi
  File ..\Examples\InstallOptions\testnotify.ini
  File ..\Examples\InstallOptions\testnotify.nsi
${MementoSectionEnd}

${MementoSection} "nsDialogs" SecPluginsDialogs

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | nsDialogs..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin nsDialogs
  SetOutPath $INSTDIR\Examples\nsDialogs
  File ..\Examples\nsDialogs\example.nsi
  File ..\Examples\nsDialogs\InstallOptions.nsi
  File ..\Examples\nsDialogs\timer.nsi
  File ..\Examples\nsDialogs\welcome.nsi
  SetOutPath $INSTDIR\Include
  File ..\Include\nsDialogs.nsh
  SetOutPath $INSTDIR\Docs\nsDialogs
  File ..\Docs\nsDialogs\Readme.html
${MementoSectionEnd}

${MementoSection} "Math" SecPluginsMath

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Math..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin Math
  SetOutPath $INSTDIR\Docs\Math
  File ..\Docs\Math\Math.txt
  SetOutPath $INSTDIR\Examples\Math
  File ..\Examples\Math\math.nsi
  File ..\Examples\Math\mathtest.txt
  File ..\Examples\Math\mathtest.nsi
  File ..\Examples\Math\mathtest.ini

${MementoSectionEnd}

${MementoSection} "NSISdl" SecPluginsNSISDL

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | NSISdl..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin NSISdl
  SetOutPath $INSTDIR\Docs\NSISdl
  File ..\Docs\NSISdl\ReadMe.txt
  File ..\Docs\NSISdl\License.txt
${MementoSectionEnd}

${MementoSection} "System" SecPluginsSystem

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | System..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin System
  SetOutPath $INSTDIR\Docs\System
  File ..\Docs\System\System.html
  File ..\Docs\System\WhatsNew.txt
  SetOutPath $INSTDIR\Examples\System
  File ..\Examples\System\Resource.dll
  File ..\Examples\System\SysFunc.nsh
  File ..\Examples\System\System.nsh
  File ..\Examples\System\System.nsi
${MementoSectionEnd}

${MementoSection} "StartMenu" SecPluginsStartMenu

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | StartMenu..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin StartMenu
  SetOutPath $INSTDIR\Docs\StartMenu
  File ..\Docs\StartMenu\Readme.txt
  SetOutPath $INSTDIR\Examples\StartMenu
  File ..\Examples\StartMenu\Example.nsi
${MementoSectionEnd}

${MementoSection} "UserInfo" SecPluginsUserInfo

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | UserInfo..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin UserInfo
  SetOutPath $INSTDIR\Examples\UserInfo
  File ..\Examples\UserInfo\UserInfo.nsi
${MementoSectionEnd}

${MementoSection} "Dialer" SecPluginsDialer

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Dialer..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin Dialer
  SetOutPath $INSTDIR\Docs\Dialer
  File ..\Docs\Dialer\Dialer.txt
${MementoSectionEnd}

${MementoSection} "VPatch" SecPluginsVPatch

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | VPatch..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin VPatch
  SetOutPath $INSTDIR\Examples\VPatch
  File ..\Examples\VPatch\example.nsi
  File ..\Examples\VPatch\oldfile.txt
  File ..\Examples\VPatch\newfile.txt
  File ..\Examples\VPatch\patch.pat
  SetOutPath $INSTDIR\Docs\VPatch
  File ..\Docs\VPatch\Readme.html
  SetOutPath $INSTDIR\Bin
  File ..\Bin\GenPat.exe
  SetOutPath $INSTDIR\Include
  File ..\Include\VPatchLib.nsh
${MementoSectionEnd}

${MementoSection} "AccessControl" SecPluginsAccessControl

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | AccessControl..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin AccessControl
  SetOutPath $INSTDIR\Docs\AccessControl
  File ..\Docs\AccessControl\AccessControl.txt
${MementoSectionEnd}

${MementoSection} "BgWorker" SecPluginsBgWorker

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | BgWorker..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin BgWorker
  SetOutPath $INSTDIR\Examples\BgWorker
  File ..\Examples\BgWorker\BgWorker.nsi
${MementoSectionEnd}


${MementoSection} "nsis7z" SecPluginsnsis7z

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | nsis7z..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin nsis7z
  SetOutPath $INSTDIR\Docs\nsis7z
  File ..\Docs\nsis7z\nsis7z.txt
  SetOutPath $INSTDIR\Examples\nsis7z
  File ..\Examples\nsis7z\Sample.nsi
  File ..\Examples\nsis7z\Test.7z
${MementoSectionEnd}

${MementoSection} "Nxs" SecPluginsNxs

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Nxs..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin Nxs
  SetOutPath $INSTDIR\Docs\Nxs
  File ..\Docs\Nxs\Nxs.txt
  SetOutPath $INSTDIR\Examples\Nxs
  File ..\Examples\Nxs\example.nsi
  File ..\Examples\Nxs\instructor.nsi
  File ..\Examples\Nxs\marquee.nsi
${MementoSectionEnd}

${MementoSection} "Inetc" SecPluginsInetc

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Inetc..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin Inetc
  SetOutPath $INSTDIR\Docs\Inetc
  File ..\Docs\Inetc\Inetc.txt
  SetOutPath $INSTDIR\Examples\Inetc
  File ..\Examples\Inetc\translate.nsi
  File ..\Examples\Inetc\tostack.nsi
  File ..\Examples\Inetc\timeout.nsi
  File ..\Examples\Inetc\redirect.php
  File ..\Examples\Inetc\redirect.nsi
  File ..\Examples\Inetc\recursive.nsi
  File ..\Examples\Inetc\put.php
  File ..\Examples\Inetc\put.nsi
  File ..\Examples\Inetc\post_form.html
  File ..\Examples\Inetc\post_file.php
  File ..\Examples\Inetc\post_file.nsi
  File ..\Examples\Inetc\post.php
  File ..\Examples\Inetc\post.nsi
  File ..\Examples\Inetc\inetc_local.nsi
  File ..\Examples\Inetc\https.nsi
  File ..\Examples\Inetc\headers.php
  File ..\Examples\Inetc\headers.nsi
  File ..\Examples\Inetc\head.nsi
  File ..\Examples\Inetc\ftp_auth.nsi
  File ..\Examples\Inetc\Example.nsi
  File ..\Examples\Inetc\auth_dlg.nsi
${MementoSectionEnd}

${MementoSection} "nsisFirewall" SecPluginsnsisFirewall

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | nsisFirewall..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin nsisFirewall
  SetOutPath $INSTDIR\Docs\nsisFirewall
  File ..\Docs\nsisFirewall\nsisFirewall.txt
  SetOutPath $INSTDIR\Examples\nsisFirewall
  File ..\Examples\nsisFirewall\Sample.nsi
${MementoSectionEnd}

${MementoSection} "Process" SecPluginsProcess

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Process..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin Process
  SetOutPath $INSTDIR\Docs\Process
  File ..\Docs\Process\Process.txt
  SetOutPath $INSTDIR\Examples\Process
  File ..\Examples\Process\Process.nsi
${MementoSectionEnd}

${MementoSection} "Services" SecPluginsServices

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Services..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin Services
  SetOutPath $INSTDIR\Docs\Services
  File ..\Docs\Services\Services.txt
${MementoSectionEnd}

${MementoSection} "nsisXML" SecPluginsnsisXML

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | nsisXML..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin nsisXML
  SetOutPath $INSTDIR\Docs\nsisXML
  File ..\Docs\nsisXML\nsisXML.txt
  SetOutPath $INSTDIR\Examples\nsisXML
  File ..\Examples\nsisXML\Sample.nsi
${MementoSectionEnd}

${MementoSection} "nsJSON" SecPluginsnsJSON

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | nsJSON..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin nsJSON
  SetOutPath $INSTDIR\Docs\nsJSON
  File ..\Docs\nsJSON\nsJSON.txt
  SetOutPath $INSTDIR\Examples\nsJSON\Input
  File ..\Examples\nsJSON\Input\Preferences2.json
  File ..\Examples\nsJSON\Input\Preferences.json
  File ..\Examples\nsJSON\Input\Example5.json
  File ..\Examples\nsJSON\Input\Example4.json
  File ..\Examples\nsJSON\Input\Example3.json
  File ..\Examples\nsJSON\Input\Example2.json
  File ..\Examples\nsJSON\Input\Example1_Unicode_UTF8.json
  File ..\Examples\nsJSON\Input\Example1_Unicode_UTF16LE.json
  File ..\Examples\nsJSON\Input\Example1_Unicode_UTF16BE.json
  File ..\Examples\nsJSON\Input\Example1_Unicode.json
  File ..\Examples\nsJSON\Input\Example1.json
  SetOutPath $INSTDIR\Examples\nsJSON\Bin
  File ..\Examples\nsJSON\Bin\HttpWebRequest.php
  File ..\Examples\nsJSON\Bin\ConsoleAppDotNet.exe
  File ..\Examples\nsJSON\Bin\ConsoleApp.exe
  SetOutPath $INSTDIR\Examples\nsJSON
  File ..\Examples\nsJSON\UnicodeNSIS.nsi
  File ..\Examples\nsJSON\Syntax.nsi
  File ..\Examples\nsJSON\Sort.nsi
  File ..\Examples\nsJSON\Quote.nsi
  File ..\Examples\nsJSON\MultiTree.nsi
  File ..\Examples\nsJSON\HttpWebRequest.nsi
  File ..\Examples\nsJSON\Example.nsi
  File ..\Examples\nsJSON\ConsoleExec.nsi
  CreateDirectory $INSTDIR\Examples\nsJSON\Output
${MementoSectionEnd}

${MementoSection} "Registry" SecPluginsRegistry

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | Registry..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin Registry
  SetOutPath $INSTDIR\Include
  File ..\Include\Registry.nsh
  SetOutPath $INSTDIR\Docs\Registry
  File ..\Docs\Registry\Registry.txt
  SetOutPath $INSTDIR\Examples\Registry
  File ..\Examples\Registry\RegistryTest.nsi
${MementoSectionEnd}

${MementoSection} "StdUtils" SecPluginsStdUtils

  SetDetailsPrint textonly
  DetailPrint "正在安装 插件 | StdUtils..."
  SetDetailsPrint listonly

  SectionIn 1

  !insertmacro InstallPlugin StdUtils
  SetOutPath $INSTDIR\Include
  File ..\Include\StdUtils.nsh
  SetOutPath $INSTDIR\Docs\StdUtils
  File ..\Docs\StdUtils\StdUtils.html
  File ..\Docs\StdUtils\StdUtils.txt
  SetOutPath $INSTDIR\Examples\StdUtils
  File ..\Examples\StdUtils\TimerCreate.nsi
  File ..\Examples\StdUtils\StrToUtf8.nsi
  File ..\Examples\StdUtils\StdUtilsTest.nsi
  File ..\Examples\StdUtils\SHFileOperation.nsi
  File ..\Examples\StdUtils\ShellExecWait.nsi
  File ..\Examples\StdUtils\ShellExecAsUser.nsi
  File ..\Examples\StdUtils\ProtectStr.nsi
  File ..\Examples\StdUtils\PathUtils.nsi
  File ..\Examples\StdUtils\OSVersion.nsi
  File ..\Examples\StdUtils\InvokeShellVerb.nsi
  File ..\Examples\StdUtils\HashFunctions.nsi
  File ..\Examples\StdUtils\GetParameters.nsi
  File ..\Examples\StdUtils\AppendToFile.nsi
${MementoSectionEnd}

SectionGroupEnd

;-----------------增量添加的插件开始--------------------

SectionGroup "增量插件" 增量插件
${MementoSection} "增量插件" SecPlugins增量插件
  SetDetailsPrint textonly
  DetailPrint "增量插件"
  SetDetailsPrint listonly

  SectionIn 1

  SetOutPath $INSTDIR\Plugins\x86-ansi
  File ..\Plugins\x86-ansi\Aero.dll
  File ..\Plugins\x86-ansi\Aero64.dll
  File ..\Plugins\x86-ansi\Animate.dll
  File ..\Plugins\x86-ansi\AnimGif.dll
  File ..\Plugins\x86-ansi\AppAssocReg.dll
  File ..\Plugins\x86-ansi\ApplicationID.dll
  File ..\Plugins\x86-ansi\Base64.dll
  File ..\Plugins\x86-ansi\BHOSetupPlugin.dll
  File ..\Plugins\x86-ansi\blowfish.dll
  File ..\Plugins\x86-ansi\BrandingURL.dll
  File ..\Plugins\x86-ansi\ButtonEvent.dll
  File ..\Plugins\x86-ansi\ButtonLinker.dll
  File ..\Plugins\x86-ansi\CabDLL.dll
  File ..\Plugins\x86-ansi\CABSetup.dll
  File ..\Plugins\x86-ansi\CallAnsiPlugin.dll
  File ..\Plugins\x86-ansi\Cdrom.dll
  File ..\Plugins\x86-ansi\ChangeRes.dll
  File ..\Plugins\x86-ansi\Chngvrbl.dll
  File ..\Plugins\x86-ansi\CloseRun2.dll
  File ..\Plugins\x86-ansi\Cpudesc.dll
  File ..\Plugins\x86-ansi\CPUFeatures.dll
  File ..\Plugins\x86-ansi\CRCCheck.dll
  File ..\Plugins\x86-ansi\Crypto.dll
  File ..\Plugins\x86-ansi\CustomLicense.dll
  File ..\Plugins\x86-ansi\DcryptDll.dll
  File ..\Plugins\x86-ansi\Debug.dll
  File ..\Plugins\x86-ansi\Delay.dll
  File ..\Plugins\x86-ansi\DialogBox.dll
  File ..\Plugins\x86-ansi\Dialogs.dll
  File ..\Plugins\x86-ansi\DlgHost.dll
  File ..\Plugins\x86-ansi\DlgProc.dll
  File ..\Plugins\x86-ansi\DotNetChecker.dll
  File ..\Plugins\x86-ansi\DumpLog.dll
  File ..\Plugins\x86-ansi\dumpstate.dll
  File ..\Plugins\x86-ansi\EBanner.dll
  File ..\Plugins\x86-ansi\email.dll
  File ..\Plugins\x86-ansi\EmailValidation.dll
  File ..\Plugins\x86-ansi\EmbeddedLists.dll
  File ..\Plugins\x86-ansi\EmbedHTML.dll
  File ..\Plugins\x86-ansi\EnumCDs.dll
  File ..\Plugins\x86-ansi\EnumINI.dll
  File ..\Plugins\x86-ansi\EnVar.dll
  File ..\Plugins\x86-ansi\EventLog.dll
  File ..\Plugins\x86-ansi\ExDlg.dll
  File ..\Plugins\x86-ansi\ExecCmd.dll
  File ..\Plugins\x86-ansi\ExecPri.dll
  File ..\Plugins\x86-ansi\ExtractDLL.dll
  File ..\Plugins\x86-ansi\ExtractDLLEx.dll
  File ..\Plugins\x86-ansi\Fct.dll
  File ..\Plugins\x86-ansi\FindProcDLL.dll
  File ..\Plugins\x86-ansi\FireCtrl.dll
  File ..\Plugins\x86-ansi\firewall-disabler.dll
  File ..\Plugins\x86-ansi\FlashLib.dll
  File ..\Plugins\x86-ansi\FloatOp.dll
  File ..\Plugins\x86-ansi\FontInfo.dll
  File ..\Plugins\x86-ansi\FontName.dll
  File ..\Plugins\x86-ansi\FreeArc.dll
  File ..\Plugins\x86-ansi\Fsp.dll
  File ..\Plugins\x86-ansi\fxSlideShow.dll
  File ..\Plugins\x86-ansi\Games.dll
  File ..\Plugins\x86-ansi\GetFirstRemovable.dll
  File ..\Plugins\x86-ansi\GetVersion.dll
  File ..\Plugins\x86-ansi\HandleFileDragDrop.dll
  File ..\Plugins\x86-ansi\HddInfo.dll
  File ..\Plugins\x86-ansi\HelpButton.dll
  File ..\Plugins\x86-ansi\HwInfo.dll
  File ..\Plugins\x86-ansi\IEFunctions.dll
  File ..\Plugins\x86-ansi\IEFunctionsDbg.dll
  File ..\Plugins\x86-ansi\InetBgDL.dll
  File ..\Plugins\x86-ansi\inetc(Modify).dll
  File ..\Plugins\x86-ansi\InetLoad.dll
  File ..\Plugins\x86-ansi\InstallOptionsEx.dll
  File ..\Plugins\x86-ansi\InstDrv.dll
  File ..\Plugins\x86-ansi\Internet.dll
  File ..\Plugins\x86-ansi\InvokeShellVerb.dll
  File ..\Plugins\x86-ansi\IP.dll
  File ..\Plugins\x86-ansi\IpConfig.dll
  File ..\Plugins\x86-ansi\ISSkin.dll
  File ..\Plugins\x86-ansi\ISSkinEx.dll
  File ..\Plugins\x86-ansi\isSlideShow.dll
  File ..\Plugins\x86-ansi\kcheck.dll
  File ..\Plugins\x86-ansi\killer.dll
  File ..\Plugins\x86-ansi\KillProc.dll
  File ..\Plugins\x86-ansi\KillProcDLL.dll
  File ..\Plugins\x86-ansi\LauncherSplash.dll
  File ..\Plugins\x86-ansi\Linker.dll
  File ..\Plugins\x86-ansi\Loading.dll
  File ..\Plugins\x86-ansi\Locate.dll
  File ..\Plugins\x86-ansi\LockedList.dll
  File ..\Plugins\x86-ansi\LogEx.dll
  File ..\Plugins\x86-ansi\Marquee.dll
  File ..\Plugins\x86-ansi\Md5dll.dll
  File ..\Plugins\x86-ansi\MessageBox.dll
  File ..\Plugins\x86-ansi\Metadl.dll
  File ..\Plugins\x86-ansi\minizip.dll
  File ..\Plugins\x86-ansi\MoreInfo.dll
  File ..\Plugins\x86-ansi\MoveAnywhere.dll
  File ..\Plugins\x86-ansi\MSSQL_OLEDB.dll
  File ..\Plugins\x86-ansi\Name2IP.dll
  File ..\Plugins\x86-ansi\NewAdvSplash.dll
  File ..\Plugins\x86-ansi\Nmwdll.dll
  File ..\Plugins\x86-ansi\NotifyIcon.dll
  File ..\Plugins\x86-ansi\nsCtrl.dll
  File ..\Plugins\x86-ansi\NScurl.dll
  File ..\Plugins\x86-ansi\nsExpr.dll
  File ..\Plugins\x86-ansi\nsFlash.dll
  File ..\Plugins\x86-ansi\nsInstallAssist.dll
  File ..\Plugins\x86-ansi\NSISArray.dll
  File ..\Plugins\x86-ansi\NSISCONTROLSEX.dll
  File ..\Plugins\x86-ansi\NsisCrypt.dll
  File ..\Plugins\x86-ansi\nsisDDE.dll
  File ..\Plugins\x86-ansi\NSISDirEx.dll
  File ..\Plugins\x86-ansi\NSISdlSmooth.dll
  File ..\Plugins\x86-ansi\nsisdt.dll
  File ..\Plugins\x86-ansi\nsisFile.dll
  File ..\Plugins\x86-ansi\NsisIIS.dll
  File ..\Plugins\x86-ansi\NSISKin.dll
  File ..\Plugins\x86-ansi\NSISList.dll
  File ..\Plugins\x86-ansi\NsisLog.dll
  File ..\Plugins\x86-ansi\nsisMultiMon.dll
  File ..\Plugins\x86-ansi\NSISOS.dll
  File ..\Plugins\x86-ansi\NSISpcre.dll
  File ..\Plugins\x86-ansi\nsisSlideshow.dll
  File ..\Plugins\x86-ansi\nsisSlideshowx.dll
  File ..\Plugins\x86-ansi\nsisStartMenu.dll
  File ..\Plugins\x86-ansi\nsisunz.dll
  File ..\Plugins\x86-ansi\NsisUrlLib.dll
  File ..\Plugins\x86-ansi\nsisUser.dll
  File ..\Plugins\x86-ansi\NsKeyHook.dll
  File ..\Plugins\x86-ansi\nsLink.dll
  File ..\Plugins\x86-ansi\nsMailer.dll
  File ..\Plugins\x86-ansi\nsMCI.dll
  File ..\Plugins\x86-ansi\nsODBC.dll
  File ..\Plugins\x86-ansi\nsPerl.dll
  File ..\Plugins\x86-ansi\nsPluginInstall.dll
  File ..\Plugins\x86-ansi\NsProcess.dll
  File ..\Plugins\x86-ansi\nsPython.dll
  File ..\Plugins\x86-ansi\NsRandom.dll
  File ..\Plugins\x86-ansi\nsResize.dll
  File ..\Plugins\x86-ansi\nsRestartExplorer.dll
  File ..\Plugins\x86-ansi\NsRichEdit.dll
  File ..\Plugins\x86-ansi\nsSCM.dll
  File ..\Plugins\x86-ansi\nsScreenshot.dll
  File ..\Plugins\x86-ansi\nsShellExecAsUser.dll
  File ..\Plugins\x86-ansi\nsStatistics.dll
  File ..\Plugins\x86-ansi\nsTBCIASkinEngine.dll
  File ..\Plugins\x86-ansi\NsThread.dll
  File ..\Plugins\x86-ansi\nsURI.dll
  File ..\Plugins\x86-ansi\NSutils.dll
  File ..\Plugins\x86-ansi\nsWater.dll
  File ..\Plugins\x86-ansi\NsWeb.dll
  File ..\Plugins\x86-ansi\NsWindows.dll
  File ..\Plugins\x86-ansi\NSxfer.dll
  File ..\Plugins\x86-ansi\NxSMSILoaderDlg.dll
  File ..\Plugins\x86-ansi\Nzipdll.dll
  File ..\Plugins\x86-ansi\Nzwdll.dll
  File ..\Plugins\x86-ansi\OnTop.dll
  File ..\Plugins\x86-ansi\PassDialog.dll
  File ..\Plugins\x86-ansi\PictureWindow.dll
  File ..\Plugins\x86-ansi\Pixelshader.dll
  File ..\Plugins\x86-ansi\PluginInstallEx.dll
  File ..\Plugins\x86-ansi\PopupListBox.dll
  File ..\Plugins\x86-ansi\PowerPlayer.dll
  File ..\Plugins\x86-ansi\PPC-registry.dll
  File ..\Plugins\x86-ansi\PPSSetupIMG.dll
  File ..\Plugins\x86-ansi\Processes.dll
  File ..\Plugins\x86-ansi\processwork.dll
  File ..\Plugins\x86-ansi\PS.dll
  File ..\Plugins\x86-ansi\Pwgen.dll
  File ..\Plugins\x86-ansi\python27.dll
  File ..\Plugins\x86-ansi\RealProgress.dll
  File ..\Plugins\x86-ansi\RegBin.dll
  File ..\Plugins\x86-ansi\Rfshdktp.dll
  File ..\Plugins\x86-ansi\Safer.dll
  File ..\Plugins\x86-ansi\ScrollLicense.dll
  File ..\Plugins\x86-ansi\section.dll
  File ..\Plugins\x86-ansi\SelfDel.dll
  File ..\Plugins\x86-ansi\SetCursor.dll
  File ..\Plugins\x86-ansi\SetupIMG.dll
  File ..\Plugins\x86-ansi\SfHelper.dll
  File ..\Plugins\x86-ansi\ShellLink.dll
  File ..\Plugins\x86-ansi\show_pic.dll
  File ..\Plugins\x86-ansi\ShutDown.dll
  File ..\Plugins\x86-ansi\ShutdownAllow.dll
  File ..\Plugins\x86-ansi\SimpleBg.dll
  File ..\Plugins\x86-ansi\SimpleFC.dll
  File ..\Plugins\x86-ansi\SimpleSC.dll
  File ..\Plugins\x86-ansi\SkinBtn.dll
  File ..\Plugins\x86-ansi\SkinButton.dll
  File ..\Plugins\x86-ansi\SkinH.dll
  File ..\Plugins\x86-ansi\SkinnedButton.dll
  File ..\Plugins\x86-ansi\SkinProgress.dll
  File ..\Plugins\x86-ansi\SkinSE.dll
  File ..\Plugins\x86-ansi\SkinSE_NSIS.dll
  File ..\Plugins\x86-ansi\SpiderBanner.dll
  File ..\Plugins\x86-ansi\Stack.dll
  File ..\Plugins\x86-ansi\StrList.dll
  File ..\Plugins\x86-ansi\SysRestore.dll
  File ..\Plugins\x86-ansi\Tapihelp.dll
  File ..\Plugins\x86-ansi\TCP.dll
  File ..\Plugins\x86-ansi\TextReplace.dll
  File ..\Plugins\x86-ansi\ThreadTimer.dll
  File ..\Plugins\x86-ansi\time.dll
  File ..\Plugins\x86-ansi\Timeout.dll
  File ..\Plugins\x86-ansi\timer.dll
  File ..\Plugins\x86-ansi\titprog.dll
  File ..\Plugins\x86-ansi\ToggleInstFiles.dll
  File ..\Plugins\x86-ansi\ToolTips.dll
  File ..\Plugins\x86-ansi\TSFD.dll
  File ..\Plugins\x86-ansi\UAC.dll
  File ..\Plugins\x86-ansi\UACTool.dll
  File ..\Plugins\x86-ansi\Unicode.dll
  File ..\Plugins\x86-ansi\UnTGZ.dll
  File ..\Plugins\x86-ansi\UserMgr.dll
  File ..\Plugins\x86-ansi\Version.dll
  File ..\Plugins\x86-ansi\w7tbp.dll
  File ..\Plugins\x86-ansi\wansis.dll
  File ..\Plugins\x86-ansi\WaterCtrl.dll
  File ..\Plugins\x86-ansi\WebCtrl.dll
  File ..\Plugins\x86-ansi\WinShell.dll
  File ..\Plugins\x86-ansi\WmiInspector.dll
  File ..\Plugins\x86-ansi\WndProc.dll
  File ..\Plugins\x86-ansi\WndSubclass.dll
  File ..\Plugins\x86-ansi\WPatch.dll
  File ..\Plugins\x86-ansi\xID.dll
  File ..\Plugins\x86-ansi\XiMoL.dll
  File ..\Plugins\x86-ansi\XL7InstallUIPlugin.dll
  File ..\Plugins\x86-ansi\XML.dll
  File ..\Plugins\x86-ansi\XtInfoPlugin.dll
  File ..\Plugins\x86-ansi\XZBHelper.dll
  File ..\Plugins\x86-ansi\ZipDLL.dll
  File ..\Plugins\x86-ansi\BaseConvert.dll
  File ..\Plugins\x86-ansi\Button.dll
  File ..\Plugins\x86-ansi\CheckLang.dll
  File ..\Plugins\x86-ansi\CheckNet.dll
  File ..\Plugins\x86-ansi\CLR.dll
  File ..\Plugins\x86-ansi\ComPlusAdmin.dll
  File ..\Plugins\x86-ansi\CreateMutex.dll
  File ..\Plugins\x86-ansi\Decode.dll
  File ..\Plugins\x86-ansi\DesktopWallpaper.dll
  File ..\Plugins\x86-ansi\detect_port.dll
  File ..\Plugins\x86-ansi\DialogEx.dll
  File ..\Plugins\x86-ansi\DialogsA.dll
  File ..\Plugins\x86-ansi\dialogsEx.dll
  File ..\Plugins\x86-ansi\dirpage.dll
  File ..\Plugins\x86-ansi\DownPro.dll
  File ..\Plugins\x86-ansi\dui.dll
  File ..\Plugins\x86-ansi\EnumAdapters.dll
  File ..\Plugins\x86-ansi\EnumDisks.dll
  File ..\Plugins\x86-ansi\exdll.dll
  File ..\Plugins\x86-ansi\exdll2.dll
  File ..\Plugins\x86-ansi\ExecDos.dll
  File ..\Plugins\x86-ansi\filecheck.dll
  File ..\Plugins\x86-ansi\Fileicons32.dll
  File ..\Plugins\x86-ansi\gen_GloboRola.dll
  File ..\Plugins\x86-ansi\gen_WARen.dll
  File ..\Plugins\x86-ansi\ImageList.dll
  File ..\Plugins\x86-ansi\InstallOptionsEx_legacy.dll
  File ..\Plugins\x86-ansi\InstallOptionsEx_newAPI.dll
  File ..\Plugins\x86-ansi\insthelper.dll
  File ..\Plugins\x86-ansi\IsInternetConnectedNSIS.dll
  File ..\Plugins\x86-ansi\ISSkinExU.dll
  File ..\Plugins\x86-ansi\KANCurl.dll
  File ..\Plugins\x86-ansi\KANSelfProtect.dll
  File ..\Plugins\x86-ansi\kan_inetc.dll
  File ..\Plugins\x86-ansi\KillProcInDir.dll
  File ..\Plugins\x86-ansi\KillProcWMI.dll
  File ..\Plugins\x86-ansi\KSetupTool.dll
  File ..\Plugins\x86-ansi\KuWoNsis_new.dll
  File ..\Plugins\x86-ansi\libDialogsA.dll
  File ..\Plugins\x86-ansi\liteFirewall.dll
  File ..\Plugins\x86-ansi\MacroScan.dll
  File ..\Plugins\x86-ansi\md5.dll
  File ..\Plugins\x86-ansi\MSIBanner.dll
  File ..\Plugins\x86-ansi\Mydownload.dll
  File ..\Plugins\x86-ansi\MyInstallOptions.dll
  File ..\Plugins\x86-ansi\MySQL.dll
  File ..\Plugins\x86-ansi\nsArray.dll
  File ..\Plugins\x86-ansi\nsAutoUpdate.dll
  File ..\Plugins\x86-ansi\nsBB.dll
  File ..\Plugins\x86-ansi\nsCommon.dll
  File ..\Plugins\x86-ansi\nsDui.dll
  File ..\Plugins\x86-ansi\nsFileVSI.dll
  File ..\Plugins\x86-ansi\nsis7zU.dll
  File ..\Plugins\x86-ansi\NSISArray_legacy.dll
  File ..\Plugins\x86-ansi\NSISArray_newAPI.dll
	File ..\Plugins\x86-ansi\nsisDDEW.dll
	File ..\Plugins\x86-ansi\nsisFirewallW.dll
	File ..\Plugins\x86-ansi\NSISLittleSoftwareStats.dll
	File ..\Plugins\x86-ansi\NSISLockDetector.dll
	File ..\Plugins\x86-ansi\nsisPlus.dll
	File ..\Plugins\x86-ansi\NSISReplaceSomething.dll
	File ..\Plugins\x86-ansi\NSISSharp.dll
	File ..\Plugins\x86-ansi\NsisSkin.dll
	File ..\Plugins\x86-ansi\nsisSlideshowW.dll
	File ..\Plugins\x86-ansi\NSISVCLStyles.dll
	File ..\Plugins\x86-ansi\NsisWindowSubClass.dll
	File ..\Plugins\x86-ansi\NSIS_EnvSet.dll
	File ..\Plugins\x86-ansi\NSIS_SkinCrafter_Plugin.dll
	File ..\Plugins\x86-ansi\NsJavaLocator.dll
	File ..\Plugins\x86-ansi\nsLAN.dll
	File ..\Plugins\x86-ansi\nsLogView.dll
	File ..\Plugins\x86-ansi\nsMySQL.dll
	File ..\Plugins\x86-ansi\nsNamedPipe.dll
	File ..\Plugins\x86-ansi\nsNiuniuSkin.dll
	File ..\Plugins\x86-ansi\nsProcessW.dll
	File ..\Plugins\x86-ansi\nsSkinEngine.dll
	File ..\Plugins\x86-ansi\NSSkinUI.dll
	File ..\Plugins\x86-ansi\nsSkylar6.dll
	File ..\Plugins\x86-ansi\nsUI.dll
	File ..\Plugins\x86-ansi\nsUnzip.dll
	File ..\Plugins\x86-ansi\nsVersionInfo.dll
	File ..\Plugins\x86-ansi\nsXML.dll
	File ..\Plugins\x86-ansi\PathEnvUtil.dll
	File ..\Plugins\x86-ansi\PayExt.dll
	File ..\Plugins\x86-ansi\perl58.dll
	File ..\Plugins\x86-ansi\PinToTaskbar.exe
	File ..\Plugins\x86-ansi\PinToTaskbarHelper.dll
	File ..\Plugins\x86-ansi\Plugin.dll
	File ..\Plugins\x86-ansi\Printer.dll
	File ..\Plugins\x86-ansi\Proc.dll
	File ..\Plugins\x86-ansi\Processs.dll
	File ..\Plugins\x86-ansi\Protocol.dll
	File ..\Plugins\x86-ansi\ProxyChange.dll
	File ..\Plugins\x86-ansi\QKPlugin.dll
	File ..\Plugins\x86-ansi\quiet.dll
	File ..\Plugins\x86-ansi\Regdll.dll
	File ..\Plugins\x86-ansi\reportsetup.dll
	File ..\Plugins\x86-ansi\Services2.dll
	File ..\Plugins\x86-ansi\setuphelper.dll
	File ..\Plugins\x86-ansi\SetupPlugin.dll
	File ..\Plugins\x86-ansi\ShellExecAsUser.dll
	File ..\Plugins\x86-ansi\Shortcut.dll
	File ..\Plugins\x86-ansi\SkinEngine.dll
	File ..\Plugins\x86-ansi\SkinnedControls.dll
	File ..\Plugins\x86-ansi\smbios.dll
	File ..\Plugins\x86-ansi\StringPlug.dll
	File ..\Plugins\x86-ansi\SysCompImg.dll
	File ..\Plugins\x86-ansi\SysInfo.dll
  File ..\Plugins\x86-ansi\System2.dll
  File ..\Plugins\x86-ansi\Tongji.dll
  File ..\Plugins\x86-ansi\UIEx.dll
  File ..\Plugins\x86-ansi\UMSSQL_OLEDB.dll
  File ..\Plugins\x86-ansi\UnicodePathTest.dll
  File ..\Plugins\x86-ansi\UsrMgr.dll
  File ..\Plugins\x86-ansi\VersionCheck.dll
  File ..\Plugins\x86-ansi\WdyNsis.dll
  File ..\Plugins\x86-ansi\WindowsFirewallControl.dll
  File ..\Plugins\x86-ansi\WPatchW.dll
  File ..\Plugins\x86-ansi\WTSInfo.dll
  File ..\Plugins\x86-ansi\xWinampt.dll

  SetOutPath $INSTDIR\Plugins\x86-unicode
  File ..\Plugins\x86-unicode\Aero.dll
  File ..\Plugins\x86-unicode\Aero64.dll
  File ..\Plugins\x86-unicode\AnimGif.dll
  File ..\Plugins\x86-unicode\AppAssocReg.dll
  File ..\Plugins\x86-unicode\ApplicationID.dll
  File ..\Plugins\x86-unicode\Base64.dll
  File ..\Plugins\x86-unicode\ButtonEvent.dll
  File ..\Plugins\x86-unicode\CabX.dll
  File ..\Plugins\x86-unicode\ChangeRes.dll
  File ..\Plugins\x86-unicode\CallAnsiPlugin.dll
  File ..\Plugins\x86-unicode\CPUFeatures.dll
  File ..\Plugins\x86-unicode\Crypto.dll
  File ..\Plugins\x86-unicode\Debug.dll
  File ..\Plugins\x86-unicode\DotNetChecker.dll
  File ..\Plugins\x86-unicode\DumpLog.dll
  File ..\Plugins\x86-unicode\EmbeddedLists.dll
  File ..\Plugins\x86-unicode\EmbedHTML.dll
  File ..\Plugins\x86-unicode\EnumINI.dll
  File ..\Plugins\x86-unicode\EnVar.dll
  File ..\Plugins\x86-unicode\FindProcDLL.dll
  File ..\Plugins\x86-unicode\FontInfo.dll
  File ..\Plugins\x86-unicode\GetVersion.dll
  File ..\Plugins\x86-unicode\HandleFileDragDrop.dll
  File ..\Plugins\x86-unicode\InetBgDL.dll
  File ..\Plugins\x86-unicode\InvokeShellVerb.dll
  File ..\Plugins\x86-unicode\IpConfig.dll
  File ..\Plugins\x86-unicode\ISSkinExU.dll
  File ..\Plugins\x86-unicode\killer.dll
  File ..\Plugins\x86-unicode\KillProcDLL.dll
  File ..\Plugins\x86-unicode\Linker.dll
  File ..\Plugins\x86-unicode\locate.dll
  File ..\Plugins\x86-unicode\LockedList.dll
  File ..\Plugins\x86-unicode\LogEx.dll
  File ..\Plugins\x86-unicode\md5dll.dll
  File ..\Plugins\x86-unicode\MoveFile.dll
  File ..\Plugins\x86-unicode\MSSQL_OLEDB.dll
  File ..\Plugins\x86-unicode\NotifyIcon.dll
  File ..\Plugins\x86-unicode\nsArray.dll
  File ..\Plugins\x86-unicode\nsAutoUpdate.dll
  File ..\Plugins\x86-unicode\NScurl.dll
  File ..\Plugins\x86-unicode\nsDotNetChecker.dll
  File ..\Plugins\x86-unicode\nsExpr.dll
  File ..\Plugins\x86-unicode\NsFlash.dll
  File ..\Plugins\x86-unicode\nsHttpRequest.dll
  File ..\Plugins\x86-unicode\nsisFile.dll
  File ..\Plugins\x86-unicode\nsisSlideshow.dll
  File ..\Plugins\x86-unicode\NsKeyHook.dll
  File ..\Plugins\x86-unicode\nsLink.dll
  File ..\Plugins\x86-unicode\NsProcess.dll
  File ..\Plugins\x86-unicode\nsResize.dll
  File ..\Plugins\x86-unicode\NsRichEdit.dll
  File ..\Plugins\x86-unicode\nsShellExecAsUser.dll
  File ..\Plugins\x86-unicode\nsSkinEngine.dll
  File ..\Plugins\x86-unicode\nsStatistics.dll
  File ..\Plugins\x86-unicode\NsThread.dll
  File ..\Plugins\x86-unicode\nsURI.dll
  File ..\Plugins\x86-unicode\NSutils.dll
  File ..\Plugins\x86-unicode\nsWater.dll
  File ..\Plugins\x86-unicode\nsWebSkinEngine.dll
  File ..\Plugins\x86-unicode\nsWindows.dll
  File ..\Plugins\x86-unicode\NSxfer.dll
  File ..\Plugins\x86-unicode\PassDialog.dll
  File ..\Plugins\x86-unicode\PS.dll
  File ..\Plugins\x86-unicode\tcp.dll
  File ..\Plugins\x86-unicode\SelfDel.dll
  File ..\Plugins\x86-unicode\ShellLink.dll
  File ..\Plugins\x86-unicode\SimpleFC.dll
  File ..\Plugins\x86-unicode\SimpleSC.dll
  File ..\Plugins\x86-unicode\SkinBtn.dll
  File ..\Plugins\x86-unicode\SkinButton.dll
  File ..\Plugins\x86-unicode\SysRestore.dll
  File ..\Plugins\x86-unicode\ThreadTimer.dll
  File ..\Plugins\x86-unicode\UAC.dll
  File ..\Plugins\x86-unicode\Untgz.dll
  File ..\Plugins\x86-unicode\WebCtrl.dll
  File ..\Plugins\x86-unicode\WimImage.dll
  File ..\Plugins\x86-unicode\WinShell.dll
  File ..\Plugins\x86-unicode\WndProc.dll
  File ..\Plugins\x86-unicode\WndSubclass.dll
  File ..\Plugins\x86-unicode\WPatch.dll
  File ..\Plugins\x86-unicode\xml.dll
  File ..\Plugins\x86-unicode\BaseConvert.dll
	File ..\Plugins\x86-unicode\BHOSetupPlugin.dll
	File ..\Plugins\x86-unicode\CloseRun2.dll
	File ..\Plugins\x86-unicode\CRCCheck.dll
	File ..\Plugins\x86-unicode\CustomLicense.dll
	File ..\Plugins\x86-unicode\DcryptDll.dll
	File ..\Plugins\x86-unicode\DesktopWallpaper.dll
	File ..\Plugins\x86-unicode\DialogsW.dll
	File ..\Plugins\x86-unicode\DuiLib.dll
	File ..\Plugins\x86-unicode\dui_u.dll
	File ..\Plugins\x86-unicode\dumpstate.dll
	File ..\Plugins\x86-unicode\EnumAdapters.dll
	File ..\Plugins\x86-unicode\EnumDisks.dll
	File ..\Plugins\x86-unicode\ExecCmd.dll
	File ..\Plugins\x86-unicode\ExecDos.dll
	File ..\Plugins\x86-unicode\filecheck.dll
	File ..\Plugins\x86-unicode\InstallOptionsEx.dll
	File ..\Plugins\x86-unicode\Internet.dll
	File ..\Plugins\x86-unicode\ip.dll
	File ..\Plugins\x86-unicode\K8Skin.dll
	File ..\Plugins\x86-unicode\libDialogsW.dll
	File ..\Plugins\x86-unicode\LockTaskBar.dll
	File ..\Plugins\x86-unicode\MoreInfo.dll
	File ..\Plugins\x86-unicode\MySQL.dll
	File ..\Plugins\x86-unicode\newadvsplash.dll
	File ..\Plugins\x86-unicode\nsCommon.dll
	File ..\Plugins\x86-unicode\nsDui.dll
	File ..\Plugins\x86-unicode\nsFileVSI.dll
	File ..\Plugins\x86-unicode\nsHelperFunc.dll
	File ..\Plugins\x86-unicode\nsInstallAssist.dll
	File ..\Plugins\x86-unicode\nsis7zU.dll
	File ..\Plugins\x86-unicode\nsiskin.dll
	File ..\Plugins\x86-unicode\NSISList.dll
	File ..\Plugins\x86-unicode\NSISLittleSoftwareStatsUnicode.dll
	File ..\Plugins\x86-unicode\NSISLockDetector.dll
	File ..\Plugins\x86-unicode\NSISpcre.dll
	File ..\Plugins\x86-unicode\nsisPlus.dll
	File ..\Plugins\x86-unicode\nsisunz.dll
	File ..\Plugins\x86-unicode\NSISVCLStyles.dll
	File ..\Plugins\x86-unicode\NSIS_EnvSet.dll
	File ..\Plugins\x86-unicode\nsis_semvercompare.dll
	File ..\Plugins\x86-unicode\NSIS_SkinCrafter_Plugin.dll
	File ..\Plugins\x86-unicode\NsJavaLocator.dll
	File ..\Plugins\x86-unicode\nsLAN.dll
	File ..\Plugins\x86-unicode\nsLogView.dll
	File ..\Plugins\x86-unicode\nsMessageBox.dll
	File ..\Plugins\x86-unicode\nsMySQL.dll
	File ..\Plugins\x86-unicode\nsNiuniuSkin.dll
	File ..\Plugins\x86-unicode\nsPluginInstall.dll
	File ..\Plugins\x86-unicode\nsProcessW.dll
	File ..\Plugins\x86-unicode\nsRandom.dll
	File ..\Plugins\x86-unicode\nsRestartExplorer.dll
	File ..\Plugins\x86-unicode\nsTBCIASkinEngine.dll
	File ..\Plugins\x86-unicode\PathEnvUtil.dll
	File ..\Plugins\x86-unicode\PluginInstallEx.dll
	File ..\Plugins\x86-unicode\PluginW.dll
	File ..\Plugins\x86-unicode\Printer.dll
	File ..\Plugins\x86-unicode\Processes.dll
	File ..\Plugins\x86-unicode\QKPlugin.dll
	File ..\Plugins\x86-unicode\section.dll
	File ..\Plugins\x86-unicode\SetCursor.dll
	File ..\Plugins\x86-unicode\ShellExecAsUser.dll
	File ..\Plugins\x86-unicode\SimpleBg.dll
	File ..\Plugins\x86-unicode\SkinEngine.dll
	File ..\Plugins\x86-unicode\SkinnedControls.dll
	File ..\Plugins\x86-unicode\smbios.dll
	File ..\Plugins\x86-unicode\SpiderBanner.dll
	File ..\Plugins\x86-unicode\SysCompImg.dll
	File ..\Plugins\x86-unicode\TCP_u.dll
	File ..\Plugins\x86-unicode\timer.dll
	File ..\Plugins\x86-unicode\Tongji_u.dll
	File ..\Plugins\x86-unicode\UACTool.dll
	File ..\Plugins\x86-unicode\unicode.dll
	File ..\Plugins\x86-unicode\UnicodePathTest.dll
	File ..\Plugins\x86-unicode\UserMgr.dll
	File ..\Plugins\x86-unicode\UsrMgr.dll
	File ..\Plugins\x86-unicode\version.dll
	File ..\Plugins\x86-unicode\w7tbp.dll
	File ..\Plugins\x86-unicode\WTSInfo.dll
	File ..\Plugins\x86-unicode\ZipDLL.dll
${MementoSectionEnd}
;-----------------增量添加的插件结尾--------------------

SectionGroupEnd


;----------------- 添加的编辑器开始 --------------------
SectionGroup "编辑器" Secedit

${MementoSection} "VNISEdit" Seceditvnisedit

  SetDetailsPrint textonly
  DetailPrint "安装编辑器 | VNISEdit..."
  SetDetailsPrint listonly

  SectionIn 1

  ;!insertmacro Secedit Vnisedit
  SetOutPath $INSTDIR\Bin\VNISEdit
  File /r ..\Bin\VNISEdit\*.*

  WriteRegStr HKCU "Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" "$INSTDIR\Bin\VNISEdit\VNISEdit.exe" "RUNASADMIN"
  WriteRegStr HKCR "NSIS.Script\shell\open\command" "" '$INSTDIR\Bin\VNISEdit\VNISEdit.exe "%1"'
  WriteRegStr HKCR "NSIS.Header\shell\open\command" "" '$INSTDIR\Bin\VNISEdit\VNISEdit.exe "%1"'
  WriteRegStr HKCR "NSIS.Script\shell\open\command" "" '"$INSTDIR\Bin\VNISEdit\VNISEdit.exe" "%1"'
  WriteRegStr HKCR "NSIS.Header\shell\open\command" "" '"$INSTDIR\Bin\VNISEdit\VNISEdit.exe" "%1"'
  WriteRegStr HKCR "NSIS.LangFile\shell\open\command" "" '"$INSTDIR\Bin\VNISEdit\VNISEdit.exe" "%1"'

  ReadRegStr $R0 HKLM "SOFTWARE\Microsoft\Windows NT\CurrentVersion" "CurrentVersion"
  strcmp "$R0" '6.2' 0 +2
  WriteRegStr HKCU "Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" "$INSTDIR\Bin\VNISEdit\VNISEdit.exe" `~ RUNASADMIN`
  strcmp "$R0" '6.3' 0 +2
  WriteRegStr HKCU "Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" "$INSTDIR\Bin\VNISEdit\VNISEdit.exe" `~ RUNASADMIN`

  WriteINIStr $INSTDIR\Bin\VNISEdit\VNISEdit.ini Profiles\Default Compiler $INSTDIR\makensis.exe
  WriteINIStr $INSTDIR\Bin\VNISEdit\VNISEdit.ini Profiles\Default HelpFile $INSTDIR\NSIS.chm
  DeleteINISec $INSTDIR\Bin\VNISEdit\VNISEdit.ini Recent
  CreateShortCut "$DESKTOP\VNISEdit 编译环境.lnk" "$INSTDIR\Bin\VNISEdit\VNISEdit.exe"
  SetOutPath $INSTDIR\Bin\ResourceHacker
  File ..\bin\ResourceHacker\ResourceHacker.exe
	CreateShortcut  "$DESKTOP\ResourceHacker.lnk" "$INSTDIR\Bin\ResourceHacker\ResourceHacker.exe"
  CreateShortCut "$DESKTOP\NSIS.lnk" "$INSTDIR\NSIS.exe"
${MementoSectionEnd}

${MementoSection} "Notepad4-mod" SeceditNotepad4

  SetDetailsPrint textonly
  DetailPrint "安装编辑器 | Notepad4-mod..."
  SetDetailsPrint listonly

  SectionIn 1

  ;!insertmacro Secedit Notepad4-mod
  SetOutPath $INSTDIR\Bin\Notepad4
  File ..\Bin\Notepad4\*.*

  WriteRegStr HKCR "NSIS.Script\shell\play" "" "使用Notepad4-mod编辑"
  WriteRegStr HKCR "NSIS.Script\shell\play\command" "" '$INSTDIR\Bin\Notepad4\Notepad4.exe "%1"'

  WriteRegStr HKCR "NSIS.Header\shell\play" "" "使用Notepad2-mod编辑"
  WriteRegStr HKCR "NSIS.Header\shell\play\command" "" '$INSTDIR\Bin\Notepad4\Notepad4.exe "%1"'

${MementoSectionEnd}

${MementoSectionDone}

SectionGroupEnd
;----------------- 添加的编辑器结尾 --------------------



Section -post

  ; When Modern UI is installed:
  ; * Always install the English language file
  ; * Always install default icons / bitmaps

  ${If} ${SectionIsSelected} ${SecInterfacesModernUI}

    SetDetailsPrint textonly
    DetailPrint "正在配置 用户界面..."
    SetDetailsPrint listonly

    ${IfNot} ${SectionIsSelected} ${SecLangFiles}
      SetOutPath "$INSTDIR\Contrib\Language files"
      File "..\Contrib\Language files\English.nlf"
      File "..\Contrib\Language files\English.nsh"
    ${EndIf}

    ${IfNot} ${SectionIsSelected} ${SecGraphics}
      SetOutPath $INSTDIR\Contrib\Graphics\Checks
      File "..\Contrib\Graphics\Checks\modern.bmp"
      SetOutPath $INSTDIR\Contrib\Graphics\Icons
      File "..\Contrib\Graphics\Icons\modern-install.ico"
      File "..\Contrib\Graphics\Icons\modern-uninstall.ico"
      SetOutPath $INSTDIR\Contrib\Graphics\Header
      File "..\Contrib\Graphics\Header\nsis.bmp"
      SetOutPath $INSTDIR\Contrib\Graphics\Wizard
      File "..\Contrib\Graphics\Wizard\win.bmp"
    ${EndIf}

  ${EndIf}

  SetDetailsPrint textonly
  DetailPrint "正在创建注册表项..."
  SetDetailsPrint listonly

  SetOutPath $INSTDIR

  WriteRegStr HKLM "Software\NSIS" "" $INSTDIR
!ifdef VER_MAJOR & VER_MINOR & VER_REVISION & VER_BUILD
  WriteRegDword HKLM "Software\NSIS" "VersionMajor" "${VER_MAJOR}"
  WriteRegDword HKLM "Software\NSIS" "VersionMinor" "${VER_MINOR}"
  WriteRegDword HKLM "Software\NSIS" "VersionRevision" "${VER_REVISION}"
  WriteRegDword HKLM "Software\NSIS" "VersionBuild" "${VER_BUILD}"
!endif

  WriteRegStr HKLM "${REG_UNINST_KEY}" "UninstallString" '"$INSTDIR\uninst-nsis.exe"'
  WriteRegStr HKLM "${REG_UNINST_KEY}" "QuietUninstallString" '"$INSTDIR\uninst-nsis.exe" /S'
  WriteRegStr HKLM "${REG_UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${REG_UNINST_KEY}" "DisplayName" "Nullsoft Install System${NAMESUFFIX}"
  WriteRegStr HKLM "${REG_UNINST_KEY}" "DisplayIcon" "$INSTDIR\uninst-nsis.exe,0"
  WriteRegStr HKLM "${REG_UNINST_KEY}" "DisplayVersion" "${VERSION}"
!ifdef VER_MAJOR & VER_MINOR & VER_REVISION & VER_BUILD
  WriteRegDWORD HKLM "${REG_UNINST_KEY}" "VersionMajor" "${VER_MAJOR}" ; Required by WACK
  WriteRegDWORD HKLM "${REG_UNINST_KEY}" "VersionMinor" "${VER_MINOR}" ; Required by WACK
!endif
  WriteRegStr HKLM "${REG_UNINST_KEY}" "Publisher" "Nullsoft and Contributors" ; Required by WACK
  WriteRegStr HKLM "${REG_UNINST_KEY}" "URLInfoAbout" "https://nsis.sourceforge.io/"
  WriteRegStr HKLM "${REG_UNINST_KEY}" "HelpLink" "https://nsis.sourceforge.io/Support"
  WriteRegDWORD HKLM "${REG_UNINST_KEY}" "NoModify" "1"
  WriteRegDWORD HKLM "${REG_UNINST_KEY}" "NoRepair" "1"
  ${MakeARPInstallDate} $1
  WriteRegStr HKLM "${REG_UNINST_KEY}" "InstallDate" $1

  WriteUninstaller $INSTDIR\uninst-nsis.exe

  ${MementoSectionSave}

  SetDetailsPrint both

SectionEnd

;--------------------------------
;Descriptions

!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecCore} "用于使用NSIS（编译器等）所需的核心文件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecExample} "示例安装脚本，向您展示如何使用NSIS"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecShortcuts} "添加图标到开始菜单，便于快速访问"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecInterfaces} "可用于更改安装程序外观和感觉的用户界面设计"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecInterfacesModernUI} "类似于最新Windows版本向导的现代用户界面"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecInterfacesDefaultUI} "默认的NSIS用户界面，您可以自定义以创建自己的UI"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecInterfacesTinyUI} "默认用户界面的迷你版本"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecTools} "帮助您进行NSIS开发的工具"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecToolsZ2E} "将ZIP文件转换为NSIS安装程序的实用工具"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecGraphics} "图标、复选框图像和其他图形"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecLangFiles} "用于支持安装程序中多种语言的语言文件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsPlugins} "扩展NSIS功能的有用插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsBanner} "允许您在安装开始前显示横幅的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsLangDLL} "允许您向安装程序添加语言选择对话框的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsnsExec} "执行控制台程序并在NSIS日志窗口中打印其输出或隐藏它的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsSplash} "允许您向安装程序添加启动画面的启动画面附加组件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsSplashT} "带有透明度支持的启动画面附加组件，允许您向安装程序添加启动画面"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsSystem} "允许您调用 Win32 API 或外部DLL的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsMath} "允许您评估复杂数学表达式的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsDialer} "提供互联网连接功能的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsIO} "允许您向安装程序添加自定义页面的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsDialogs} "允许您向安装程序添加自定义页面的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsStartMenu} "允许用户选择开始菜单文件夹的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsBgImage} "允许您显示持久背景图像插件并播放声音的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsUserInfo} "提供用户名和用户帐户类型的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsNSISDL} "允许您创建基于网络的安装程序的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsVPatch} "允许您创建补丁以升级旧文件的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsAccessControl} "提供了一组与 Windows NT 访问控制列表(ACL)管理相关的功能"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsBgWorker} "创建低优先级后台线程，主线程将在等待工作线程时处理窗口消息"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsnsis7z} "用于 NSIS 的 7z 文件提取插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsNxs} "显示带有进度条和取消按钮的横幅"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsInetc} "用于文件下载和上传的互联网客户端插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsnsisFirewall} "用于 Windows 内置防火墙简单任务的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsProcess} "用于查找和结束程序进程的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsServices} "用于控制和管理系统服务的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsnsisXML} "允许您通过 MSXML 操作 XML 数据的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsnsJSON} "JSON 解析器、操作器和生成器插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsRegistry} "允许您对注册表进行一系列操作的插件"
  !insertmacro MUI_DESCRIPTION_TEXT ${SecPluginsStdUtils} "此插件提供了许多来自C标准库的标准函数"
  !insertmacro MUI_DESCRIPTION_TEXT ${Secedit} "脚本编辑器"
  !insertmacro MUI_DESCRIPTION_TEXT ${Seceditvnisedit} "VNISEdit 编辑器(中文增强版)"
  !insertmacro MUI_DESCRIPTION_TEXT ${SeceditNotepad4} "文本编辑器 Notepad4-mod(支持NSIS代码高亮并带行数显示)"
!insertmacro MUI_FUNCTION_DESCRIPTION_END

;--------------------------------
;Installer Functions

Function .onInit

  ${MementoSectionRestore}

FunctionEnd

!ifdef VER_MAJOR & VER_MINOR & VER_REVISION & VER_BUILD

Var ReinstallPageCheck

Function PageReinstall

  ReadRegStr $R0 HKLM "Software\NSIS" ""
  ReadRegStr $R1 HKLM "${REG_UNINST_KEY}" "UninstallString"
  ${IfThen} "$R0$R1" == "" ${|} Abort ${|}

  StrCpy $R4 "早期"
  ReadRegDWORD $R0 HKLM "Software\NSIS" "VersionMajor"
  ReadRegDWORD $R1 HKLM "Software\NSIS" "VersionMinor"
  ReadRegDWORD $R2 HKLM "Software\NSIS" "VersionRevision"
  ReadRegDWORD $R3 HKLM "Software\NSIS" "VersionBuild"
  ${IfThen} $R0 = 0 ${|} StrCpy $R4 "未知" ${|} ; Anonymous builds have no version number
  StrCpy $R0 $R0.$R1.$R2.$R3

${VersionCompare} ${VER_MAJOR}.${VER_MINOR}.${VER_REVISION}.${VER_BUILD} $R0 $R0
  ${If} $R0 == 0
    StrCpy $R1 "NSIS ${VERSION} 已经安装。选择您想要执行的操作，然后点击下一步继续。"
    StrCpy $R2 "添加/重新安装组件"
    StrCpy $R3 "卸载 NSIS"
    !insertmacro MUI_HEADER_TEXT "已安装" "选择要执行的维护选项。"
    StrCpy $R0 "2"
  ${ElseIf} $R0 == 1
    StrCpy $R1 "系统上安装了一个 $R4版本的 NSIS。建议您在安装前卸载当前版本。选择您想要执行的操作，然后点击下一步继续。"
    StrCpy $R2 "安装前卸载"
    StrCpy $R3 "不卸载"
    !insertmacro MUI_HEADER_TEXT "已安装" "选择您想要的NSIS安装方式。"
    StrCpy $R0 "1"
  ${ElseIf} $R0 == 2
    StrCpy $R1 "已经安装了更新版本的 NSIS！不建议您安装较旧的版本。如果您真的想安装这个较旧的版本，最好先卸载当前版本。选择您想要执行的操作，然后点击下一步继续。"
    StrCpy $R2 "安装前卸载"
    StrCpy $R3 "不卸载"
    !insertmacro MUI_HEADER_TEXT "已安装" "选择您想要的NSIS安装方式。"
    StrCpy $R0 "1"
  ${Else}
    Abort
  ${EndIf}

  nsDialogs::Create 1018
  Pop $R4

  ${NSD_CreateLabel} 0 0 100% 24u $R1
  Pop $R1

  ${NSD_CreateRadioButton} 30u 50u -30u 8u $R2
  Pop $R2
  ${NSD_OnClick} $R2 PageReinstallUpdateSelection

  ${NSD_CreateRadioButton} 30u 70u -30u 8u $R3
  Pop $R3
  ${NSD_OnClick} $R3 PageReinstallUpdateSelection

  ${If} $ReinstallPageCheck != 2
    SendMessage $R2 ${BM_SETCHECK} ${BST_CHECKED} 0
  ${Else}
    SendMessage $R3 ${BM_SETCHECK} ${BST_CHECKED} 0
  ${EndIf}

  ${NSD_SetFocus} $R2

  nsDialogs::Show

FunctionEnd

Function PageReinstallUpdateSelection

  Pop $R1

  ${NSD_GetState} $R2 $R1

  ${If} $R1 == ${BST_CHECKED}
    StrCpy $ReinstallPageCheck 1
  ${Else}
    StrCpy $ReinstallPageCheck 2
  ${EndIf}

FunctionEnd

Function PageLeaveReinstall

  ${NSD_GetState} $R2 $R1

  StrCmp $R0 "1" 0 +2 ; 现有安装不是同一版本？
    StrCmp $R1 "1" reinst_uninstall reinst_done

  StrCmp $R1 "1" reinst_done ; 同一版本，跳过添加/重新安装组件？

  reinst_uninstall:
  ReadRegStr $R1 HKLM "${REG_UNINST_KEY}" "UninstallString"

  ;运行卸载程序
    HideWindow

    ClearErrors
    ExecWait '$R1 _?=$INSTDIR' $0

    BringToFront

    ${IfThen} ${Errors} ${|} StrCpy $0 2 ${|} ; ExecWait失败，设置退出代码

    ${If} $0 <> 0
    ${OrIf} ${FileExists} "$INSTDIR\Bin\makensis.exe"
      ${If} $0 = 1 ; 用户中止卸载程序？
        StrCmp $R0 "2" 0 +2 ; 现有安装是同一版本？
          Quit ; ...是的，已经安装，我们完成了
        Abort
      ${EndIf}
      MessageBox MB_ICONEXCLAMATION "无法卸载！"
      Abort
    ${Else}
      StrCpy $0 $R1 1
      ${IfThen} $0 == '"' ${|} StrCpy $R1 $R1 -1 1 ${|} ; 从UninstallString中去除引号
      Delete $R1
      RMDir $INSTDIR
    ${EndIf}

  reinst_done:

FunctionEnd

!endif # VER_MAJOR & VER_MINOR & VER_REVISION & VER_BUILD

;--------------------------------
;卸载部分

Section Uninstall

  SetDetailsPrint textonly
  DetailPrint "正在卸载NSI开发外壳扩展..."
  SetDetailsPrint listonly

  IfFileExists $INSTDIR\Bin\makensis.exe nsis_installed
    MessageBox MB_YESNO "似乎NSIS没有安装在目录'$INSTDIR'。$\r$\n是否仍要继续（不推荐）？" IDYES nsis_installed
    Abort "用户中止卸载"
  nsis_installed:

  SetDetailsPrint textonly
  DetailPrint "删除注册表键..."
  SetDetailsPrint listonly

  !macro AssocDeleteFileExtAndProgId _hkey _dotext _pid
  ReadRegStr $R0 ${_hkey} "Software\Classes\${_dotext}" ""
  StrCmp $R0 "${_pid}" 0 +2
    DeleteRegKey ${_hkey} "Software\Classes\${_dotext}"

  DeleteRegKey ${_hkey} "Software\Classes\${_pid}"
  !macroend

  !insertmacro AssocDeleteFileExtAndProgId HKLM ".nsi" "NSIS.Script"
  !insertmacro AssocDeleteFileExtAndProgId HKLM ".nsh" "NSIS.Header"

  ${NotifyShell_AssocChanged}

  DeleteRegKey HKLM "${REG_UNINST_KEY}"
  DeleteRegKey HKLM "Software\NSIS"

  SetDetailsPrint textonly
  DetailPrint "删除文件..."
  SetDetailsPrint listonly

  Delete "$SMPROGRAMS\NSIS${NAMESUFFIX}.lnk"
  Delete "$DESKTOP\NSIS${NAMESUFFIX}.lnk" ; 删除遗留快捷方式
  Delete "$DESKTOP\VNISEdit 编译环境.lnk"
  Delete "$DESKTOP\NSIS.lnk"
  Delete "$DESKTOP\ResourceHacker.lnk"
  Delete $INSTDIR\makensis.exe
  Delete $INSTDIR\makensisw.exe
  Delete $INSTDIR\NSIS.exe
  Delete $INSTDIR\NSIS.exe.manifest
  Delete $INSTDIR\license.txt
  Delete $INSTDIR\COPYING
  Delete $INSTDIR\uninst-nsis.exe
  Delete $INSTDIR\nsisconf.nsi
  Delete $INSTDIR\nsisconf.nsh
  Delete $INSTDIR\NSIS.chm
  Delete $INSTDIR\NSIS中文用户手册.chm
  Delete $INSTDIR\NSIS图文教程集锦.chm
  Delete $INSTDIR\NSIS插件教程合集.chm
  RMDir /r $INSTDIR\Bin
  RMDir /r $INSTDIR\Contrib
  RMDir /r $INSTDIR\Docs
  RMDir /r $INSTDIR\Examples
  RMDir /r $INSTDIR\Include
  RMDir /r $INSTDIR\Menu
  RMDir /r $INSTDIR\Plugins
  RMDir /r $INSTDIR\Stubs
  RMDir $INSTDIR

  SetDetailsPrint both
  
  SetAutoClose true

SectionEnd

