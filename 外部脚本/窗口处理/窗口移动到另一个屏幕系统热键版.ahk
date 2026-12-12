;|3.0|2026.10.20|1736
Windy_CurWin_id := A_Args[1]
if Windy_CurWin_id
  WinTitle := "ahk_id " Windy_CurWin_id
else
  WinTitle := "A"

CoordMode, Mouse, Screen
WinGetClass, Windy_CurWin_Class, % WinTitle                                ;  当前窗口的Class
if (Windy_CurWin_Class = "Progman")
  return
WinGetTitle, Windy_CurWin_Title, % WinTitle
if (Windy_CurWin_Title = "Program Manager") or (Windy_CurWin_Title = "AppBarWin")
  return

if IsInArea(x,y,主屏幕_左,主屏幕_上,主屏幕_宽,主屏幕_高)   ; 窗口在主屏幕
{
  send #+{Left}
}
else  ;移到主屏幕
{
  send #+{Right}
}
return

IsInArea(px,py,x,y,w,h)
{
	Return (px>=x&&py>=y&&px<=x+w&&py<=y+h)
}