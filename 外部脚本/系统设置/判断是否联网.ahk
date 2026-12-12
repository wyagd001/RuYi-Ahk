;|3.0|2026.10.28|1750

Url := "https://www.baidu.com"
IsOnline := InternetCheckConnection(Url)
if IsOnline
  msgbox 网络已连接
InternetCheckConnection(lpszUrl)
{
        FLAG_ICC_FORCE_CONNECTION := 0x1
        dwReserved := 0x0
        return, DllCall("Wininet.dll\InternetCheckConnection", "Ptr", &lpszUrl, "UInt", FLAG_ICC_FORCE_CONNECTION, "UInt", dwReserved, "Int")
}
