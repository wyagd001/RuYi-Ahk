;|3.0|2026.10.20|1736
Windy_CurWin_id := A_Args[1]
if Windy_CurWin_id
  WinTitle := "ahk_id " Windy_CurWin_id
else
  WinTitle := "A"
;msgbox % WinTitle
;DllCall("SetThreadDpiAwarenessContext", "ptr", -3, "ptr")
dpi1 := GetMonitorDPI(1)
dpi2 := GetMonitorDPI(2)
;msgbox % dpi1 "-" dpi2
SysGet, MonitorNum, MonitorCount
if (MonitorNum = 2)
{
  SysGet, Monitor1, Monitor, 1
  Monitor1_Width := Monitor1Right - Monitor1Left
  Monitor1_Height := Monitor1Bottom - Monitor1Top
  SysGet, Monitor2, Monitor, 2
  Monitor2_Width := Monitor2Right - Monitor2Left
  Monitor2_Height := Monitor2Bottom - Monitor2Top
	if (Monitor1Left = 0 && Monitor1Top = 0)
	{
		主屏幕_宽 := Monitor1_Width
		主屏幕_高 := Monitor1_Height
    主屏幕_左 := Monitor1Left
    主屏幕_右 := Monitor1Right
    主屏幕_上 := Monitor1Top
    主屏幕_下 := Monitor1Bottom

		副屏幕_宽 := Monitor2_Width
		副屏幕_高 := Monitor2_Height
    副屏幕_左 := Monitor2Left
    副屏幕_右 := Monitor2Right
    副屏幕_上 := Monitor2Top
    副屏幕_下 := Monitor2Bottom
	}
	else if (Monitor2Left = 0 && Monitor2Top = 0)
	{
		主屏幕_宽 := Monitor2_Width
		主屏幕_高 := Monitor2_Height
    主屏幕_左 := Monitor2Left
    主屏幕_右 := Monitor2Right
    主屏幕_上 := Monitor2Top
    主屏幕_下 := Monitor2Bottom

		副屏幕_宽 := Monitor1_Width
		副屏幕_高 := Monitor1_Height
    副屏幕_左 := Monitor1Left
    副屏幕_右 := Monitor1Right
    副屏幕_上 := Monitor1Top
    副屏幕_下 := Monitor1Bottom
	}
}

;F1:: ; #代表Windows键，这里定义了Win+C的热键组合
CoordMode, Mouse, Screen
WinGetClass, Windy_CurWin_Class, % WinTitle                                ;  当前窗口的Class
if (Windy_CurWin_Class = "Progman")
  return
WinGetTitle, Windy_CurWin_Title, % WinTitle
if (Windy_CurWin_Title = "Program Manager") or (Windy_CurWin_Title = "AppBarWin")
  return
WinGet, mm, MinMax, % WinTitle
WinRestore, % WinTitle
WinGetPos, x, y, width, height, % WinTitle ; 获取当前活动窗口（A表示活动窗口）的位置和尺寸信息
if IsInArea(x,y,主屏幕_左,主屏幕_上,主屏幕_宽,主屏幕_高)   ; 窗口在主屏幕
{
  newX := 副屏幕_左 + (x - 主屏幕_左) * 副屏幕_宽 / 主屏幕_宽, newY :=  副屏幕_上 + (y - 主屏幕_上) * 副屏幕_高 / 主屏幕_高

  newW := width*副屏幕_宽/主屏幕_宽 * (dpi1 / dpi2)
  newW := newW > 副屏幕_宽 ? 副屏幕_宽 : newW

  newH := height*副屏幕_高/主屏幕_高 * (dpi1 / dpi2)
  newH := newH > 副屏幕_高 ? 副屏幕_高 : newH

;msgbox % "111x: " x " - y:" y " - width:" width " - height:" height "`nnewX: " newX " - newY: " newY " - " newW " - newH: " newH "`n" vx " - " 副屏幕_右 " - " 副屏幕_左 " - " 副屏幕_宽
  WinMove, % WinTitle,, newX, newY, newW, newH ; 将活动窗口（A）移动到计算好的新坐标位置，实现居中显示
  
  if mm=1
    WinMaximize, % WinTitle
}
else  ;移到主屏幕
{
  SysGet, MonitorWorkArea, MonitorWorkArea ; 获取主屏幕的工作区域（去除任务栏等占用的区域）信息

  newX := 主屏幕_左 + (X-副屏幕_左) * (MonitorWorkAreaRight - MonitorWorkAreaLeft) / 副屏幕_宽 ; 计算新的X坐标，让窗口在水平方向居中
  newY := 主屏幕_上 + (y-副屏幕_上) * (MonitorWorkAreaBottom - MonitorWorkAreatop) / 副屏幕_高 ; 计算新的Y坐标，让窗口在垂直方向居中

    newW := width*主屏幕_宽/副屏幕_宽 * (dpi2 / dpi1)
    newW := newW > 主屏幕_宽 * dpi2 ? 主屏幕_宽 * dpi2 : newW

    newH := height*主屏幕_高/副屏幕_高 * (dpi2 / dpi1)
    newH := newH > 主屏幕_高 * dpi2 ? 主屏幕_高 * dpi2 : newH


  WinMove, % WinTitle,, newX, newY, newW, newH   ; 将活动窗口（A）移动到计算好的新坐标位置，实现居中显示
  ;msgbox % "x: " x " - y:" y " - width:" width " - height:" height "`nnewX: " newX " - newY: " newY " - neww: " newW " - newH: " newH "`n" MonitorWorkAreaRight " - " MonitorWorkAreaBottom " - " 主屏幕_宽 " - " 副屏幕_宽
  if mm=1
    WinMaximize, % WinTitle
}
return

IsInArea(px,py,x,y,w,h)
{
	Return (px>=x&&py>=y&&px<=x+w&&py<=y+h)
}

GetMonitorDPI(Num) {
    DllCall("SetThreadDpiAwarenessContext", "ptr", -3, "ptr")
    SysGet, monitorCount, MonitorCount
    if (monitorCount < 2) {
        ;MsgBox, 只检测到 %monitorCount% 个显示器，无法获取第二个屏幕的 DPI。
        return ""
    }

    ; 获取第二个屏幕（索引为2）的句柄
    ;SysGet, monitorName, MonitorName, 2
    ;SysGet, monitor, Monitor, 2

    ; 通过 MonitorFromPoint 获取第二个屏幕的 HMONITOR
    ; 取第二块屏幕工作区域的中心点坐标
    SysGet, workArea, MonitorWorkArea, %Num%
    centerX := (workAreaLeft + workAreaRight) // 2
    centerY := (workAreaTop + workAreaBottom) // 2

    hMonitor := DllCall("User32.dll\MonitorFromPoint"
        , "Int64", (centerY << 32) | (centerX & 0xFFFFFFFF)
        , "UInt", 0  ; MONITOR_DEFAULTTONULL
        , "Ptr")

    if (hMonitor = 0) {
        MsgBox, 无法获取第二个屏幕的句柄。
        return ""
    }

    ; 调用 GetDpiForMonitor 查询 DPI
    dpiX := 0
    dpiY := 0
    hr := DllCall("Shcore.dll\GetDpiForMonitor"
        , "Ptr", hMonitor
        , "UInt", 0  ; MDT_EFFECTIVE_DPI = 0（有效DPI，含用户缩放）
        , "UIntP", dpiX
        , "UIntP", dpiY
        , "UInt")

    if (hr != 0) {
        MsgBox, GetDpiForMonitor 调用失败，错误码：%hr%
        return ""
    }

    return Round(dpiX / 96  * 100) / 100
}