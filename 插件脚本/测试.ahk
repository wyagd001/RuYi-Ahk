OnMessage(0x4a, "Receive_WM_COPYDATA")

DriveGet, Tmp_Str, List
Loop % Strlen(Tmp_Str) ; Ctrl+Alt+C, D, E  打开盘符
	HotKey, % "#!" Chr(A_Index+66), ExploreDrive
return

/*
; 测试用
!q::
msgbox %A_ScriptDir%
msgbox % addd(2, 3)
return
*/

Receive_WM_COPYDATA(wParam, lParam)
{
	ID := NumGet(lParam + 0)
	StringAddress := NumGet(lParam + 2*A_PtrSize)
	global Windy_CurWin_id := wParam
	global CandySel := StrGet(StringAddress)
	;msgbox %wParam% - %id%
	if IsLabel(ID)
	{
		SetTimer, % ID, -200
		return true
	}
}

1209:
测试标签:
msgbox, 你好!
return

1394:
msgbox % CandySel
return

addd(x, y)
{
	return x + y
}

/*
q::
ListLines
return
*/

ExploreDrive:
StringRight Drv, A_THISHOTKEY, 1
ifExist %Drv%:\
	Run %Drv%:\
Return