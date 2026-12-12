;|3.0|2025.09.11|1738
CandySel := A_Args[1]
;CandySel := "C:\"
SplitPath, CandySel, , , , , OutDrive
DriveSpaceFree, OutputSpace, % CandySel
if (OutputSpace < 1024)
  PleasantNotify("磁盘剩余空间不足", "C 盘剩余空间不足 1 GB, 只有 " OutputSpace / 1024 " GB. 请及时清理磁盘!!!", 400, 120, "b r", "P")
else
  exitapp
  ;msgbox %OutDrive% 盘容量已小于 100 GB，请清理文件！！！
return

PleasantNotify(title, message, pnW=700, pnH=300, position="b r", time=10) {
  global pn_title, pn_msg, PN_hwnd, w, h
  Notify_Destroy()
  Gui, Notify: +AlwaysOnTop +ToolWindow -SysMenu -Caption +LastFound
  PN_hwnd := WinExist()
  ;WinSet, ExStyle, +0x20   ;  不可点击
  WinSet, Transparent, 0
  Gui, Notify: Color, 0xF2F2F0
  Gui, Notify: Font, c0x07D82F s18 wBold, Segoe UI
  Gui, Notify: Add, Text, % " x" 20 " y" 12 " w" pnW-20 " vpn_title gNotify_Destroy", % title
  Gui, Notify: Font, cBlack s15 wRegular
  Gui, Notify: Add, Text, % " x" 20 " y" 56 " w" pnW-20 " h" pnH-56 " vpn_msg gNotify_Destroy", % message
  RealW := pnW + 50
  RealH := pnH + 20
  Gui, Notify: Show, W%RealW% H%RealH% NoActivate
  WinMove(PN_hwnd, position)
  if A_ScreenDPI = 96
    WinSet, Region,0-0 w%pnW% h%pnH% R40-40,%A_ScriptName%
  /* For Screen text size 125%
  if A_ScreenDPI = 120
    WinSet, Region, 0-0 w800 h230 R40-40, %A_ScriptName%
  */
  winfade("ahk_id " PN_hwnd,210,5)
  if (time <> "P")
  {
    Closetick := time*1000
    SetTimer, ByeNotify, % Closetick
  }
}

Notify_Destroy:
winfade("ahk_id " PN_hwnd, 0, 5)
Gui, Notify: Destroy
exitapp
return

Notify_Destroy() {
  global PN_hwnd
  ByeNotify:
  SetTimer, ByeNotify, Off
  winfade("ahk_id " PN_hwnd, 0, 5)
  Gui, Notify: Destroy
  return
}

pn_mod_title(title) {
	global pn_title
	GuiControl, Notify: Text,pn_title, % title
}

pn_mod_msg(message) {
	global pn_msg
	GuiControl, Notify: Text,pn_msg, % message
}

WinMove(hwnd,position) {
   SysGet, Mon, MonitorWorkArea
   WinGetPos,ix,iy,w,h, ahk_id %hwnd%
   x := InStr(position,"l") ? MonLeft : InStr(position,"hc") ?  (MonRight-w)/2 : InStr(position,"r") ? MonRight - w : ix
   y := InStr(position,"t") ? MonTop : InStr(position,"vc") ?  (MonBottom-h)/2 : InStr(position,"b") ? MonBottom - h : iy
   WinMove, ahk_id %hwnd%,,x,y
}

winfade(w:="",t:=128,i:=1,d:=10) {
  w:=(w="")?("ahk_id " WinActive("A")):w
  t:=(t>255)?255:(t<0)?0:t
  WinGet,s,Transparent,%w%
  s:=(s="")?255:s ;prevent trans unset bug
  WinSet,Transparent,%s%,%w%
  i:=(s<t)?abs(i):-1*abs(i)
  while(k:=(i<0)?(s>t):(s<t)&&WinExist(w)) {
      WinGet,s,Transparent,%w%
      s+=i
      WinSet,Transparent,%s%,%w%
      sleep %d%
  }
}