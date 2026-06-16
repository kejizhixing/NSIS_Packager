; ============================================
; WindowPositionSaver
; 窗口位置大小记忆工具 v1.0
; 删除：底部提示、F1/F2/F3快捷键
; ============================================

#NoEnv
#SingleInstance Force
SetWorkingDir %A_ScriptDir%

; 配置文件路径
ConfigFile := A_ScriptDir "\WindowPositions.ini"

; ========== 监控状态变量 ==========
global MonitorActive := false
global MonitorInterval := 3

; ========== 创建主界面 ==========
Gui, Main:New, +Resize +MinSize650x560, 窗口位置大小记忆工具 v1.0
Gui, Font, s10, Microsoft YaHei

; ========== 上半部分：所有窗口 ==========
Gui, Add, Text, x10 y10 w630 h20, 窗口标题（双击或右键保存到下方 ↓）
Gui, Add, ListView, x10 y30 w630 h200 vAllWindowsListView gAllWindowsListView AltSubmit, 窗口标题|进程名|左|顶|宽|高
LV_ModifyCol(1, 200)
LV_ModifyCol(2, 100)
LV_ModifyCol(3, 50)
LV_ModifyCol(4, 50)
LV_ModifyCol(5, 50)
LV_ModifyCol(6, 50)

; 上半部分按钮
Gui, Add, Button, x10 y235 w100 h28 gRefreshAllWindows, 刷新列表
Gui, Add, Button, x120 y235 w100 h28 gSaveSelectedFromTop, 保存选中
Gui, Add, Button, x230 y235 w100 h28 gSaveAllWindows, 保存所有

; ========== 下半部分：已保存的窗口 ==========
Gui, Add, Text, x10 y275 w630 h20, 已保存的窗口（双击或右键恢复，右键删除 ↓）
Gui, Add, ListView, x10 y295 w630 h150 vSavedListView gSavedListView AltSubmit, 置顶|标题|左|顶|宽|高
LV_ModifyCol(1, 40)
LV_ModifyCol(2, 250)
LV_ModifyCol(3, 50)
LV_ModifyCol(4, 50)
LV_ModifyCol(5, 50)
LV_ModifyCol(6, 50)

; 下半部分按钮
Gui, Add, Button, x100 y455 w100 h30 gRestoreSelected, 恢复选中
Gui, Add, Button, x220 y455 w100 h30 gDeleteSelected, 删除选中
Gui, Add, Button, x340 y455 w100 h30 gRestoreAll, 全部恢复

; ========== 监控控制区 ==========
Gui, Add, GroupBox, x10 y495 w630 h60, 自动监控恢复（窗口变化后自动还原）
Gui, Add, Button, x20 y515 w100 h30 vBtnStartMonitor gStartMonitor, 开始监控
Gui, Add, Button, x130 y515 w100 h30 vBtnStopMonitor gStopMonitor, 停止监控
Gui, Add, Button, x240 y515 w100 h30 gRestoreAllNow, 立即恢复
Gui, Add, Text, x350 y520 w80 h20, 检测间隔：
Gui, Add, Edit, x430 y517 w50 h22 vMonitorIntervalEdit, 3
Gui, Add, Text, x485 y520 w40 h20, 秒
Gui, Add, Text, x530 y520 w50 h20 vMonitorStatus cRed, 已停止

; 加载已保存的数据
Gosub, LoadSavedWindows

; 扫描所有窗口
Gosub, RefreshAllWindows

; 显示界面
Gui, Show, w650 h560, 窗口位置大小记忆工具 v1.0

; 隐藏默认托盘菜单项
Menu, Tray, NoStandard

; 托盘菜单
Menu, Tray, Icon, shell32.dll, 44
Menu, Tray, Tip, 窗口位置大小记忆工具
Menu, Tray, Add, 显示主窗口, ShowMainWindow
Menu, Tray, Add, 保存所有窗口, QuickSaveAll
Menu, Tray, Add, 恢复所有窗口, QuickRestoreAll
Menu, Tray, Add, 开始监控, StartMonitor
Menu, Tray, Add, 停止监控, StopMonitor
Menu, Tray, Add
Menu, Tray, Add, 退出, ExitApp
Menu, Tray, Default, 显示主窗口

Return

; ============================================
; 扫描所有窗口（上半部分）
; ============================================

RefreshAllWindows:
    Gui, Main:Default
    Gui, ListView, AllWindowsListView
    LV_Delete()

    WindowCount := 0
    WinGet, id, List,,, Program Manager
    Loop, %id%
    {
        hwnd := id%A_Index%

        If !DllCall("IsWindowVisible", "UInt", hwnd)
            Continue

        WinGetTitle, Title, ahk_id %hwnd%
        If (Title = "")
            Continue

        WinGet, ProcessName, ProcessName, ahk_id %hwnd%
        If (ProcessName = "" || ProcessName = "AutoHotkey.exe" || ProcessName = "AutoHotkeyU32.exe" || ProcessName = "AutoHotkeyU64.exe" || ProcessName = "explorer.exe" || ProcessName = "WindowPositionSaver.exe")
            Continue

        WinGetPos, X, Y, W, H, ahk_id %hwnd%

        LV_Add("", Title, ProcessName, X, Y, W, H)
        WindowCount++
    }

    TrayTip, 窗口位置大小记忆工具, 扫描完成，找到 %WindowCount% 个窗口, 2
Return

; ============================================
; 加载已保存的窗口（下半部分）
; ============================================

LoadSavedWindows:
    Gui, Main:Default
    Gui, ListView, SavedListView
    LV_Delete()

    IfNotExist, %ConfigFile%
        Return

    IniRead, SectionNames, %ConfigFile%
    Loop, Parse, SectionNames, `n
    {
        Section := A_LoopField
        If (Section = "" || Section = "LastSaved")
            Continue

        IniRead, Title, %ConfigFile%, %Section%, Title, 未知
        IniRead, X, %ConfigFile%, %Section%, X, 0
        IniRead, Y, %ConfigFile%, %Section%, Y, 0
        IniRead, W, %ConfigFile%, %Section%, W, 0
        IniRead, H, %ConfigFile%, %Section%, H, 0

        LV_Add("", "", Title, X, Y, W, H)
    }
Return

; ============================================
; 保存选中的上方窗口（按钮）
; ============================================

SaveSelectedFromTop:
    Gui, Main:Default
    Gui, ListView, AllWindowsListView

    Row := LV_GetNext()
    If (Row = 0)
    {
        TrayTip, 窗口位置大小记忆工具, 请先在上方列表中选择一个窗口, 2
        Return
    }

    LV_GetText(Title, Row, 1)
    LV_GetText(ProcessName, Row, 2)

    IfWinExist, %Title%
    {
        WinGetPos, X, Y, W, H, %Title%
    }
    Else
    {
        TrayTip, 窗口位置大小记忆工具, 未找到该窗口，可能已关闭, 2
        Return
    }

    SafeTitle := SubStr(Title, 1, 30)
    SafeTitle := RegExReplace(SafeTitle, "[\[\]=]", "_")
    SectionName := ProcessName "_" SafeTitle

    FormatTime, SaveTime,, yyyy-MM-dd HH:mm:ss
    IniWrite, %Title%, %ConfigFile%, %SectionName%, Title
    IniWrite, %X%, %ConfigFile%, %SectionName%, X
    IniWrite, %Y%, %ConfigFile%, %SectionName%, Y
    IniWrite, %W%, %ConfigFile%, %SectionName%, W
    IniWrite, %H%, %ConfigFile%, %SectionName%, H
    IniWrite, %SaveTime%, %ConfigFile%, %SectionName%, SaveTime

    IniWrite, %SectionName%, %ConfigFile%, LastSaved, Name

    Gosub, LoadSavedWindows

    TrayTip, 窗口位置大小记忆工具, 已保存 [%Title%], 2
Return

; ============================================
; 上方列表事件：双击保存 / 右键保存
; ============================================

AllWindowsListView:
    If (A_GuiEvent = "DoubleClick")
    {
        Row := A_EventInfo
        If (Row = 0)
            Return

        Gui, Main:Default
        Gui, ListView, AllWindowsListView
        LV_GetText(Title, Row, 1)
        LV_GetText(ProcessName, Row, 2)

        IfWinExist, %Title%
        {
            WinGetPos, X, Y, W, H, %Title%
        }
        Else
        {
            TrayTip, 窗口位置大小记忆工具, 未找到该窗口, 2
            Return
        }

        SafeTitle := SubStr(Title, 1, 30)
        SafeTitle := RegExReplace(SafeTitle, "[\[\]=]", "_")
        SectionName := ProcessName "_" SafeTitle

        FormatTime, SaveTime,, yyyy-MM-dd HH:mm:ss
        IniWrite, %Title%, %ConfigFile%, %SectionName%, Title
        IniWrite, %X%, %ConfigFile%, %SectionName%, X
        IniWrite, %Y%, %ConfigFile%, %SectionName%, Y
        IniWrite, %W%, %ConfigFile%, %SectionName%, W
        IniWrite, %H%, %ConfigFile%, %SectionName%, H
        IniWrite, %SaveTime%, %ConfigFile%, %SectionName%, SaveTime

        IniWrite, %SectionName%, %ConfigFile%, LastSaved, Name

        Gosub, LoadSavedWindows

        TrayTip, 窗口位置大小记忆工具, 已保存 [%Title%], 2
    }
    Else If (A_GuiEvent = "RightClick" || A_GuiEvent = "R")
    {
        If (A_EventInfo > 0)
        {
            LV_Modify(A_EventInfo, "Select Focus")
        }

        Row := LV_GetNext()
        If (Row = 0)
            Return

        LV_GetText(Title, Row, 1)
        LV_GetText(ProcessName, Row, 2)

        Menu, TopContextMenu, Add, 保存此窗口, ContextSaveFromTop
        Menu, TopContextMenu, Show
    }
Return

ContextSaveFromTop:
    Gosub, SaveSelectedFromTop
    Menu, TopContextMenu, DeleteAll
Return

; ============================================
; 保存所有窗口
; ============================================

SaveAllWindows:
QuickSaveAll:
    Gui, Main:Default
    Gui, ListView, AllWindowsListView

    SavedCount := 0
    TotalRows := LV_GetCount()

    If (TotalRows = 0)
    {
        Gosub, RefreshAllWindows
        TotalRows := LV_GetCount()
        If (TotalRows = 0)
        {
            TrayTip, 窗口位置大小记忆工具, 没有找到可保存的窗口, 2
            Return
        }
    }

    Loop, %TotalRows%
    {
        LV_GetText(Title, A_Index, 1)
        LV_GetText(ProcessName, A_Index, 2)

        IfWinExist, %Title%
        {
            WinGet, MinMax, MinMax, %Title%
            If (MinMax = -1)
                Continue

            WinGetPos, X, Y, W, H, %Title%

            SafeTitle := SubStr(Title, 1, 30)
            SafeTitle := RegExReplace(SafeTitle, "[\[\]=]", "_")
            SectionName := ProcessName "_" SafeTitle

            FormatTime, SaveTime,, yyyy-MM-dd HH:mm:ss
            IniWrite, %Title%, %ConfigFile%, %SectionName%, Title
            IniWrite, %X%, %ConfigFile%, %SectionName%, X
            IniWrite, %Y%, %ConfigFile%, %SectionName%, Y
            IniWrite, %W%, %ConfigFile%, %SectionName%, W
            IniWrite, %H%, %ConfigFile%, %SectionName%, H
            IniWrite, %SaveTime%, %ConfigFile%, %SectionName%, SaveTime

            SavedCount++
        }
    }

    If (SavedCount > 0)
    {
        IniWrite, %SectionName%, %ConfigFile%, LastSaved, Name
    }

    Gosub, LoadSavedWindows

    TrayTip, 窗口位置大小记忆工具, 一键保存完成：%SavedCount% 个窗口, 2
Return

; ============================================
; 下方列表事件：双击恢复 / 右键恢复或删除
; ============================================

SavedListView:
    If (A_GuiEvent = "DoubleClick")
    {
        Gosub, RestoreSelected
    }
    Else If (A_GuiEvent = "RightClick" || A_GuiEvent = "R")
    {
        If (A_EventInfo > 0)
        {
            LV_Modify(A_EventInfo, "Select Focus")
        }

        Row := LV_GetNext()
        If (Row = 0)
            Return

        LV_GetText(Title, Row, 2)

        Menu, BottomContextMenu, Add, 恢复此窗口, ContextRestoreFromBottom
        Menu, BottomContextMenu, Add, 删除此记录, ContextDeleteFromBottom
        Menu, BottomContextMenu, Show
    }
Return

ContextRestoreFromBottom:
    Gosub, RestoreSelected
    Menu, BottomContextMenu, DeleteAll
Return

ContextDeleteFromBottom:
    Gosub, DeleteSelected
    Menu, BottomContextMenu, DeleteAll
Return

; ============================================
; 恢复选中的窗口（按钮或右键）
; ============================================

RestoreSelected:
    Gui, Main:Default
    Gui, ListView, SavedListView
    Row := LV_GetNext()
    If (Row = 0)
    {
        TrayTip, 窗口位置大小记忆工具, 请先在下方列表中选择一个窗口, 2
        Return
    }

    LV_GetText(Title, Row, 2)

    IniRead, SectionNames, %ConfigFile%
    SectionName := ""
    Loop, Parse, SectionNames, `n
    {
        Section := A_LoopField
        If (Section = "" || Section = "LastSaved")
            Continue

        IniRead, CheckTitle, %ConfigFile%, %Section%, Title, 
        If (CheckTitle = Title)
        {
            SectionName := Section
            Break
        }
    }

    If (SectionName = "")
    {
        TrayTip, 窗口位置大小记忆工具, 未找到该窗口的配置, 2
        Return
    }

    IniRead, X, %ConfigFile%, %SectionName%, X, 0
    IniRead, Y, %ConfigFile%, %SectionName%, Y, 0
    IniRead, W, %ConfigFile%, %SectionName%, W, 0
    IniRead, H, %ConfigFile%, %SectionName%, H, 0

    IfWinExist, %Title%
    {
        WinGet, MinMax, MinMax, %Title%
        If (MinMax = -1)
        {
            WinRestore, %Title%
            Sleep, 100
        }

        hwnd := 0
        WinGet, hwnd, ID, %Title%
        If (hwnd != 0)
        {
            DllCall("SetWindowPos", "UInt", hwnd, "UInt", 0, "Int", X, "Int", Y, "Int", W, "Int", H, "UInt", 0x0040)
        }

        WinActivate, %Title%
        TrayTip, 窗口位置大小记忆工具, 已恢复 [%Title%], 2
    }
    Else
    {
        StringGetPos, Pos, SectionName, _
        ProcessName := SubStr(SectionName, 1, Pos)
        WinGet, hwndList, List, ahk_exe %ProcessName%
        If (hwndList > 0)
        {
            hwnd := hwndList1
            WinGet, MinMax, MinMax, ahk_id %hwnd%
            If (MinMax = -1)
            {
                WinRestore, ahk_id %hwnd%
                Sleep, 100
            }

            DllCall("SetWindowPos", "UInt", hwnd, "UInt", 0, "Int", X, "Int", Y, "Int", W, "Int", H, "UInt", 0x0040)
            WinActivate, ahk_id %hwnd%
            TrayTip, 窗口位置大小记忆工具, 已通过进程恢复 [%ProcessName%], 2
        }
        Else
        {
            TrayTip, 窗口位置大小记忆工具, 未找到 [%Title%]，请确保程序已打开, 2
        }
    }
Return

; ============================================
; 删除选中的记录（按钮或右键）
; ============================================

DeleteSelected:
    Gui, Main:Default
    Gui, ListView, SavedListView
    Row := LV_GetNext()
    If (Row = 0)
    {
        TrayTip, 窗口位置大小记忆工具, 请先在下方列表中选择一个窗口, 2
        Return
    }

    LV_GetText(Title, Row, 2)

    MsgBox, 4, 确认删除, 确定要删除 [%Title%] 的保存记录吗？
    IfMsgBox, No
        Return

    IniRead, SectionNames, %ConfigFile%
    Loop, Parse, SectionNames, `n
    {
        Section := A_LoopField
        If (Section = "" || Section = "LastSaved")
            Continue

        IniRead, CheckTitle, %ConfigFile%, %Section%, Title, 
        If (CheckTitle = Title)
        {
            IniDelete, %ConfigFile%, %Section%
            Break
        }
    }

    Gosub, LoadSavedWindows
    TrayTip, 窗口位置大小记忆工具, 已删除 [%Title%] 的记录, 2
Return

; ============================================
; 恢复所有窗口
; ============================================

RestoreAll:
QuickRestoreAll:
    IfNotExist, %ConfigFile%
    {
        TrayTip, 窗口位置大小记忆工具, 没有保存的配置文件, 2
        Return
    }

    RestoredCount := 0
    IniRead, SectionNames, %ConfigFile%
    Loop, Parse, SectionNames, `n
    {
        Section := A_LoopField
        If (Section = "" || Section = "LastSaved")
            Continue

        IniRead, Title, %ConfigFile%, %Section%, Title, 
        IniRead, X, %ConfigFile%, %Section%, X, 0
        IniRead, Y, %ConfigFile%, %Section%, Y, 0
        IniRead, W, %ConfigFile%, %Section%, W, 0
        IniRead, H, %ConfigFile%, %Section%, H, 0

        IfWinExist, %Title%
        {
            WinGet, MinMax, MinMax, %Title%
            If (MinMax = -1)
            {
                WinRestore, %Title%
                Sleep, 50
            }

            hwnd := 0
            WinGet, hwnd, ID, %Title%
            If (hwnd != 0)
            {
                DllCall("SetWindowPos", "UInt", hwnd, "UInt", 0, "Int", X, "Int", Y, "Int", W, "Int", H, "UInt", 0x0040)
                RestoredCount++
            }
        }
        Else
        {
            StringGetPos, Pos, Section, _
            ProcessName := SubStr(Section, 1, Pos)
            WinGet, hwndList, List, ahk_exe %ProcessName%
            If (hwndList > 0)
            {
                hwnd := hwndList1
                WinGet, MinMax, MinMax, ahk_id %hwnd%
                If (MinMax = -1)
                {
                    WinRestore, ahk_id %hwnd%
                    Sleep, 50
                }

                DllCall("SetWindowPos", "UInt", hwnd, "UInt", 0, "Int", X, "Int", Y, "Int", W, "Int", H, "UInt", 0x0040)
                RestoredCount++
            }
        }
    }

    TrayTip, 窗口位置大小记忆工具, 一键还原完成：成功 %RestoredCount% 个窗口, 2
Return

; ============================================
; 清空已保存列表
; ============================================

ClearSavedList:
    MsgBox, 4, 确认清空, 确定要删除所有保存的窗口配置吗？此操作不可恢复！
    IfMsgBox, No
        Return

    IfExist, %ConfigFile%
    {
        FileDelete, %ConfigFile%
        Gosub, LoadSavedWindows
        TrayTip, 窗口位置大小记忆工具, 已清空所有保存的配置, 2
    }
Return

; ============================================
; 自动监控功能
; ============================================

StartMonitor:
    Gui, Main:Default

    GuiControlGet, IntervalText,, MonitorIntervalEdit
    MonitorInterval := IntervalText + 0
    If (MonitorInterval < 1)
        MonitorInterval := 3
    If (MonitorInterval > 60)
        MonitorInterval := 60

    MonitorActive := true
    GuiControl,, MonitorStatus, 监控中
    GuiControl, +cGreen, MonitorStatus

    SetTimer, MonitorWindows, % MonitorInterval * 1000

    TrayTip, 窗口位置大小记忆工具, 监控已启动（%MonitorInterval%秒）, 2
Return

StopMonitor:
    Gui, Main:Default

    MonitorActive := false
    GuiControl,, MonitorStatus, 已停止
    GuiControl, +cRed, MonitorStatus

    SetTimer, MonitorWindows, Off

    TrayTip, 窗口位置大小记忆工具, 监控已停止, 2
Return

RestoreAllNow:
    Gosub, RestoreAll
Return

MonitorWindows:
    If (!MonitorActive)
        Return

    IfNotExist, %ConfigFile%
        Return

    ChangedCount := 0
    IniRead, SectionNames, %ConfigFile%
    Loop, Parse, SectionNames, `n
    {
        Section := A_LoopField
        If (Section = "" || Section = "LastSaved")
            Continue

        IniRead, SavedTitle, %ConfigFile%, %Section%, Title, 
        IniRead, SavedX, %ConfigFile%, %Section%, X, 0
        IniRead, SavedY, %ConfigFile%, %Section%, Y, 0
        IniRead, SavedW, %ConfigFile%, %Section%, W, 0
        IniRead, SavedH, %ConfigFile%, %Section%, H, 0

        hwnd := 0
        IfWinExist, %SavedTitle%
        {
            WinGet, hwnd, ID, %SavedTitle%
        }
        Else
        {
            StringGetPos, Pos, Section, _
            ProcessName := SubStr(Section, 1, Pos)
            WinGet, hwndList, List, ahk_exe %ProcessName%
            If (hwndList > 0)
                hwnd := hwndList1
        }

        If (hwnd = 0)
            Continue

        WinGetPos, CurX, CurY, CurW, CurH, ahk_id %hwnd%

        If (Abs(CurX - SavedX) > 5 || Abs(CurY - SavedY) > 5 || Abs(CurW - SavedW) > 5 || Abs(CurH - SavedH) > 5)
        {
            WinGet, MinMax, MinMax, ahk_id %hwnd%
            If (MinMax = -1)
            {
                WinRestore, ahk_id %hwnd%
                Sleep, 50
            }

            DllCall("SetWindowPos", "UInt", hwnd, "UInt", 0, "Int", SavedX, "Int", SavedY, "Int", SavedW, "Int", SavedH, "UInt", 0x0040)
            ChangedCount++
        }
    }

    If (ChangedCount > 0)
    {
        TrayTip, 窗口位置大小记忆工具, 自动恢复 %ChangedCount% 个窗口, 1
    }
Return

; ============================================
; 窗口事件
; ============================================

ShowMainWindow:
    Gui, Main:Show
    Gosub, RefreshAllWindows
Return

MainGuiClose:
    Gui, Main:Hide
Return

MainGuiSize:
    If (A_EventInfo = 1)
        Gui, Main:Hide
Return

ExitApp:
    MonitorActive := false
    SetTimer, MonitorWindows, Off
    ExitApp
Return
