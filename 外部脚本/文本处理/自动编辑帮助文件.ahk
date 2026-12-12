;|2.8|2026.11.01|1646
; 复制路径后，自动打开本地文件(用于github 上帮助文件更新时自动打开本地文件同步更新)
git:
#Include <Ruyi>
A_RuYiDir := RuYi_GetRuYiDir()

;if !SelectedPath
;	SelectedPath := GetSelText()
SelectedPath := StrReplace(Clipboard, "::")
SelectedPath := StrReplace(SelectedPath, "/", "\")
SelectedPath := RegExReplace(SelectedPath, "docs\\(.*)=", "docs\")
SelectedPath := RegExReplace(SelectedPath, "(.*)\.htm(.*)", "$1.htm")
IniRead, Ahk_Help_Html_Path, %A_RuYiDir%\配置文件\外部脚本\文本处理\自动编辑帮助文件.ini, 配置, Ahk_Help_Html_Path
IniRead, Ahk_Help_Editor_Path, %A_RuYiDir%\配置文件\外部脚本\文本处理\自动编辑帮助文件.ini, 配置, Ahk_Help_Editor_Path

Switch  ; 需要主程序版本 1.1.31.00
{
	case InStr(SelectedPath, "zh-cn"), InStr(SelectedPath, "v1"):
	{
    if InStr(SelectedPath, "zh-cn")
      SelectedPath := SubStr(SelectedPath, InStr(SelectedPath, "docs")+5)
    else if InStr(SelectedPath, "v1\docs")
    {
      SelectedPath := SubStr(SelectedPath, InStr(SelectedPath, "docs")+4)
      ;msgbox % SelectedPath
    }
    else if InStr(SelectedPath, "docs\v1")
    {
      SelectedPath := SubStr(SelectedPath, InStr(SelectedPath, "docs")+8)
      ;msgbox % SelectedPath
    }
    htmlfile := Ahk_Help_Html_Path "\v1\docs\" SelectedPath
		if FileExist(htmlfile)
		{
			;if WinExist("ahk_class Notepad3U")
			;{
			;	WinActivate, ahk_class Notepad3U
			;	DropFiles(Ahk_Help_Html_Path "\v1\docs\" SelectedPath, "ahk_class Notepad3U")
			;}
			;else
				run "%Ahk_Help_Editor_Path%" "%htmlfile%"
			return
		}
	}

	case InStr(SelectedPath, "v2"):
	{
    if InStr(SelectedPath, "v2\docs")
      SelectedPath := SubStr(SelectedPath, InStr(SelectedPath, "docs")+5)
    else if InStr(SelectedPath, "docs\v2")
      SelectedPath := SubStr(SelectedPath, InStr(SelectedPath, "docs")+8)
    ;msgbox % SelectedPath
    htmlfile := Ahk_Help_Html_Path "\v2\docs\" SelectedPath
		if FileExist(htmlfile)
		{
			;if WinExist("ahk_class Notepad2U")
			;{
			;	WinActivate, ahk_class Notepad2U
			;	DropFiles(Ahk_Help_Html_Path "\v2\docs\" SelectedPath, "ahk_class Notepad2U")
			;}
			;else
			run "%Ahk_Help_Editor_Path%" "%htmlfile%"
		return
		}
	}

	Default:
	{
		SelectedPath := LTrim(SelectedPath,"\")
    htmlfile := Ahk_Help_Html_Path "\v2\" SelectedPath
		if FileExist(htmlfile) && !GetKeyState("ScrollLock" , "T")
		{
			;if WinExist("ahk_class Notepad2U")
			;{
			;	WinActivate, ahk_class Notepad2U
			;	DropFiles(Ahk_Help_Html_Path "\v2\" SelectedPath, "ahk_class Notepad2U")
			;}
			;else
			;{
				run "%Ahk_Help_Editor_Path%" "%htmlfile%"
			;	sleep, 200
			;	WinSet, AlwaysOnTop,, ahk_class Notepad2U
			;}
		return
		}
		if FileExist(Ahk_Help_Html_Path "\v1\" SelectedPath) && GetKeyState("ScrollLock" , "T")
		{
			;if WinExist("ahk_class Notepad3U")
			;{
			;	WinActivate, ahk_class Notepad3U
			;	DropFiles(Ahk_Help_Html_Path "\v1\" SelectedPath, "ahk_class Notepad3U")
			;}
			;else
			;{
				run "%Ahk_Help_Editor_Path%" "%Ahk_Help_Html_Path%\v1\%SelectedPath%"
			;	sleep, 200
			;	WinSet, AlwaysOnTop,, ahk_class Notepad3U
			;}
		return
		}
	}
}
return