;===================== 安装包配置信息（可自定义）=====================
; 以下变量将由 NSISPackager 工具自动替换为实际值
!define APP_NAME        "窗口位置大小记忆工具 v1"
!define APP_VER         "1.1.37.02"
!define APP_PUBLISHER   "Journeyer Publisher"
!define APP_COPYRIGHT   "Copyright (C) Journeyer Publisher"
!define APP_DIR_NAME    "窗口位置大小记忆工具 v1.0"
!define SOURCE_ROOT     "C:/Users/Journeyer/Desktop/nsis/temp/Files"
!define MAIN_EXE        "窗口位置大小记忆工具 v1.0.exe"
!define OUT_EXE_NAME    "C:/Users/Journeyer/Desktop/nsis/output/窗口位置大小记忆工具 v1_1.1.37.02_Setup.exe"
!define ICON_FILE       ""
!define LICENSE_FILE    "C:/Users/Journeyer/Desktop/nsis/temp/license.txt"
!define APP_URL         "www.kejizhixing.com"
;=======================================================================

; 导入必要头文件
!include "MUI2.nsh"
!include "LogicLib.nsh"

; 全局安装程序设置
Name "${APP_NAME}"
OutFile "${OUT_EXE_NAME}"
BrandingText "${APP_NAME} v${APP_VER}"
InstallDir "$PROGRAMFILES\${APP_DIR_NAME}"
SetCompressor /SOLID lzma
SetCompressorDictSize 64
RequestExecutionLevel admin

; MUI界面样式
!define MUI_WINDOWTEXTCOLOR 0x000000
!define MUI_BGCOLOR 0xFFFFFF
!define MUI_HEADERIMAGE_RIGHT

; 图标设置
!if "${ICON_FILE}" != ""
    !define MUI_ICON        "${ICON_FILE}"
    !define MUI_UNICON      "${ICON_FILE}"
!endif

; 页面定义（去掉欢迎页和自定义安装选项页）
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

; 卸载页面
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

; 语言设置
!insertmacro MUI_LANGUAGE "SimpChinese"

;===================== 安装段 =====================
Section "安装 ${APP_NAME}" SEC01
    SetOutPath "$INSTDIR"
    ; 修正点：添加引号和 \*，并调整 /nonfatal 与 /r 的顺序
    File /nonfatal /r "${SOURCE_ROOT}\*"

    CreateDirectory "$SMPROGRAMS\${APP_NAME}"
    CreateShortcut "$SMPROGRAMS\${APP_NAME}\${APP_NAME}.lnk" "$INSTDIR\${MAIN_EXE}" "" "$INSTDIR\${MAIN_EXE}"
    CreateShortcut "$DESKTOP\${APP_NAME}.lnk" "$INSTDIR\${MAIN_EXE}" "" "$INSTDIR\${MAIN_EXE}"

    WriteRegStr HKLM "Software\${APP_PUBLISHER}\${APP_NAME}" "" "$INSTDIR"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}" "DisplayName" "${APP_NAME}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}" "UninstallString" "$INSTDIR\uninstall.exe"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}" "DisplayIcon" "$INSTDIR\${MAIN_EXE}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}" "DisplayVersion" "${APP_VER}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}" "Publisher" "${APP_PUBLISHER}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}" "URLInfoAbout" "${APP_URL}"
    WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}" "NoModify" 1
    WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}" "NoRepair" 1

    WriteUninstaller "$INSTDIR\uninstall.exe"
SectionEnd

;===================== 卸载段 =====================
Section Uninstall
    ; 删除开始菜单快捷方式和目录
    Delete "$SMPROGRAMS\${APP_NAME}\${APP_NAME}.lnk"
    RMDir "$SMPROGRAMS\${APP_NAME}"  ; 仅当目录为空时删除

    ; 删除桌面快捷方式
    Delete "$DESKTOP\${APP_NAME}.lnk"

    ; 删除注册表项
    DeleteRegKey HKLM "Software\${APP_PUBLISHER}\${APP_NAME}"
    DeleteRegKey HKCU "Software\${APP_PUBLISHER}\${APP_NAME}"
    DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}"
    DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_NAME}"

    ; 删除整个安装目录（包括所有子文件）
    RMDir /r "$INSTDIR"
SectionEnd

;===================== 版本信息 =====================
VIProductVersion "${APP_VER}"
VIAddVersionKey "ProductName" "${APP_NAME}"
VIAddVersionKey "CompanyName" "${APP_PUBLISHER}"
VIAddVersionKey "FileVersion" "${APP_VER}"
VIAddVersionKey "FileDescription" "${APP_NAME} 安装程序"
VIAddVersionKey "LegalCopyright" "${APP_COPYRIGHT}"
VIAddVersionKey "ProductVersion" "${APP_VER}"
VIAddVersionKey "LegalTrademarks" "${APP_NAME}"
