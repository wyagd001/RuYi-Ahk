;|2.1|2023.07.21|1416
; 如果没有指定坐标, 则在当前位置点击
CandySel := A_Args[1]
CoordMode Mouse, Screen
Click, % CandySel
return