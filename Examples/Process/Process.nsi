#
# NSIS 3.x 支持
#
; Unicode true

!ifdef NSIS_PACKEDVERSION
!define /math NSIS_VERSON_MAJOR ${NSIS_PACKEDVERSION} >> 24
!else
!define NSIS_VERSON_MAJOR 2
!endif

!if ${NSIS_VERSON_MAJOR} > 2

#
# NSIS 3.x 方式引用插件
#
!addplugindir "/x86-unicode" ".\ReleaseU"
!addplugindir "/x86-ansi" ".\ReleaseA"

!else

#
# NSIS 2.x 方式引用插件
#
!ifdef NSIS_UNICODE
!addplugindir ".\ReleaseU"
!else
!addplugindir ".\ReleaseA"
!endif

!endif

Name Process
OutFile Process.exe

XPStyle on
InstallColors /windows
ShowInstDetails show

#
# 注意：不使用管理员权限则某些进程无法终止
#
#RequestExecutionLevel admin

Page instfiles

Section -Dummy

process_find_loop:
	#
	# 查找进程：
	#   传入文件名或完整路径
	#
	Process::Find "D:\QQ\Bin\QQ.exe"
	Pop $0

	#
	# 查找结果：
	#   进程 id，0 表示未找到。
	#
	IntCmp $0 0 process_find_done
	DetailPrint "ProcessId => [$0]"

	#
	# 终止进程：
	#   传入 Find 函数返回的进程 id，返回错误代码。
	# 可选参数：
	#   自定义超时时间 (默认1024毫秒)
	#   Process::Kill /TIMEOUT=16 $0
	#
	Process::Kill $0
	Pop $1

	#
	# 错误代码：
	#   0     成功
	#   1460  等待超时
	#   其他 Windows 错误代码可以去这里查找：
	#   https://docs.microsoft.com/en-us/windows/desktop/debug/system-error-codes
	#
	DetailPrint "Error => [$1]"

	Goto process_find_loop

process_find_done:

SectionEnd
