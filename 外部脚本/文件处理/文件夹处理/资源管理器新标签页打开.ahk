;|3.0|2026.11.02|1757
#SingleInstance force
#NoEnv
CandySel := A_Args[1]
Windy_CurWin_id := A_Args[2]
Explorer_Navigate_New_Tab(CandySel, Windy_CurWin_id)
return

Explorer_Navigate_New_Tab(FullPath, hwnd="") {

	if (hwnd) { ; make sure this Explorer window is active
		WinActivate, ahk_id %hwnd%
		WinWaitActive, ahk_id %hwnd%
	}
	else
		hwnd := WinExist("A") ; if omitted, use active window
  WinGet, ProcessName, ProcessName, % "ahk_id " hwnd
  if (ProcessName != "explorer.exe")  ; not Windows explorer
    return
	
	; Windows Explorer is the active window
	Send, ^t ; add a new tab
	; Note 1: This hotkey works in English and French, don't know for other localizations
	; Note 2: AFAIK, this hotkey does nothing in earlier versions of Windows Explorer but
	; it would be safer to check the version before sending it
	Sleep, 100 ; for safety
	
	; the new tab is the active tab
    Explorer_Navigate_Tab(FullPath, hwnd)
}

Explorer_Navigate_Tab(FullPath, hwnd="") {
; see https://www.autohotkey.com/boards/viewtopic.php?p=489575#p489575
    hwnd := (hwnd="") ? WinExist("A") : hwnd ; if omitted, use active window
    WinGet, ProcessName, ProcessName, % "ahk_id " hwnd
    if (ProcessName != "explorer.exe")  ; not Windows explorer
        return
    For pExp in ComObjCreate("Shell.Application").Windows
    {
        if (pExp.hwnd = hwnd) { ; matching window found
			activeTab := 0
			try ControlGet, activeTab, Hwnd,, % "ShellTabWindowClass1", % "ahk_id" hwnd
			if activeTab {
				static IID_IShellBrowser := "{000214E2-0000-0000-C000-000000000046}"
				shellBrowser := ComObjQuery(pExp, IID_IShellBrowser, IID_IShellBrowser)
				DllCall(NumGet(numGet(shellBrowser+0)+3*A_PtrSize), "Ptr", shellBrowser, "UInt*", thisTab)
				if (thisTab != activeTab) ; matching active tab
					continue
				ObjRelease(shellBrowser)
			}
			pExp.Navigate("file:///" FullPath)
			return
		}
    }
}
