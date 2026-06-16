NSISdl 1.3 - NSIS 的 HTTP 下载插件
-------------------------------------

版权所有 (C) 2001-2002 Yaroslav Faybishenko 和 Justin Frankel

此插件可用于从 NSIS 通过 HTTP 下载文件。
注意：不支持 HTTPS，仅支持纯 HTTP！

要连接到互联网，请使用 Dialer 插件。

用法
----

NSISdl::download http://www.domain.com/file localfile.exe

也可以传递 /TIMEOUT 设置超时（毫秒）：

NSISdl::download /TIMEOUT=30000 http://www.domain.com/file localfile.exe

返回值推入堆栈：

  "cancel" 如果取消
  "success" 如果成功
  否则，返回描述错误的错误字符串

如果不想显示进度窗口，请使用 NSISdl::download_quiet。

使用示例：

NSISdl::download http://www.domain.com/file localfile.exe
Pop $R0 ;获取返回值
  StrCmp $R0 "success" +3
    MessageBox MB_OK "下载失败: $R0"
    Quit

另一个示例请参见示例目录中的 waplugin.nsi。

代理
----

NSISdl 仅支持基本的代理配置。不支持需要身份验证、
自动配置脚本等的代理。
NSISdl 从 Internet Explorer 在
HKLM\Software\Microsoft\Windows\CurrentVersion\Internet Settings 下的注册表键读取代理配置。
它读取并解析 ProxyEnable 和 ProxyServer。

如果不想 NSISdl 使用 Internet Explorer 的设置，请使用
/NOIEPROXY 标志。/NOIEPROXY 应在 /TRANSLATE 和
/TIMEOUT 之后使用。例如：

如果要自行指定代理，请使用 /PROXY 标志。

NSISdl::download /NOIEPROXY http://www.domain.com/file localfile.exe
NSISdl::download /TIMEOUT=30000 /NOIEPROXY http://www.domain.com/file localfile.exe
NSISdl::download /PROXY proxy.whatever.com http://www.domain.com/file localfile.exe
NSISdl::download /PROXY proxy.whatever.com:8080 http://www.domain.com/file localfile.exe

翻译
----

要翻译 NSISdl，请在调用行中添加以下值：

/TRANSLATE2 正在下载 正在连接 秒 分钟 小时 秒复数 分钟复数 小时复数 进度

默认值为：

  正在下载 - "Downloading %s"
  正在连接 - "Connecting ..."
  秒 - " (1 second remaining)"
  分钟 - " (1 minute remaining)"
  小时 - " (1 hour remaining)"
  秒复数 - " (%u seconds remaining)"
  分钟复数 - " (%u minutes remaining)"
  小时复数 - " (%u hours remaining)"
  进度 - "%skB (%d%%) of %skB @ %u.%01ukB/s"

旧的 /TRANSLATE 方法仍然可用，以保持向后兼容。

/TRANSLATE 正在下载 正在连接 秒 分钟 小时 复数 进度 剩余

默认值为：

  正在下载 - "Downloading %s"
  正在连接 - "Connecting ..."
  秒 - "second"
  分钟 - "minute"
  小时 - "hour"
  复数 - "s"
  进度 - "%dkB (%d%%) of %ukB @ %d.%01dkB/s"
  剩余 -  " (%d %s%s remaining)"

/TRANSLATE 和 /TRANSLATE2 必须放在 /TIMEOUT 之前。
