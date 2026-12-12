ExitProcess("如一.exe ahk_class AutoHotkey")
sleep 400
ExitProcess("如一_x32.exe ahk_class AutoHotkey")
sleep 400
ExitProcess("AnyToAhk_x32.exe ahk_class AutoHotkey")
sleep 400
ExitProcess("AnyToAhk.exe ahk_class AutoHotkey")
sleep 1000

run "%A_ScriptDir%\引用程序\Compiler\Ahk2Exe.exe" /in "如一.ahk" /out "如一.exe" /icon "脚本图标\e1cb.ico" /base "引用程序\Compiler\Unicode 64-bit.bin" /compress 1, %A_ScriptDir%
sleep 500
run "%A_ScriptDir%\引用程序\Compiler\Ahk2Exe.exe" /in "如一.ahk" /out "如一_x32.exe" /icon "脚本图标\e1cb.ico" /base "引用程序\Compiler\Unicode 32-bit.bin" /compress 1, %A_ScriptDir%

sleep 3500
run "%A_ScriptDir%\如一.exe"

ExitProcess(Title)
{
	DetectHiddenWindows, On
	Settitlematchmode, 2
	loop 5
	{
		if (UniqueID := WinExist(Title))
		{
			WinClose, ahk_id %UniqueID%
			sleep 200
			if A_index = 5
			{
				WinGet, hPid, PID, ahk_id %UniqueID%
				Process, Close, %hPid%            ; 没有考虑进程卡住的特殊情况
			}
		}
		else
			break
	}
}