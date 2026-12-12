B_Autohotkey := A_ScriptDir "\引用程序\" (A_PtrSize = 8 ? "AutoHotkeyU64.exe" : "AutoHotkeyU32.exe")
run "%B_Autohotkey%" "%A_ScriptDir%\外部脚本\工具类\下载如意最新版.ahk"
