;|3.0|2025.09.14|1739
CandySel := A_Args[1]

if (MsgBox("是否打开刚插入的 U 盘, " CandySel, "U 盘检测", 4, A_ScreenWidth-300, A_ScreenHeight-200) = "yes")
  run %CandySel%
;else
  ;exitapp
return

MsgBox(Params*) ; (Text, Title, Options, X, Y)
{ ;based on: jeeswg AHK v2 functions for AHK v1
  local Match, Options, Result, Temp, Text, Timeout, Title, Type
  static TypeArray := {"OK":0, "O":0, "OKCancel":1, "O/C":1, "OC":1, "AbortRetryIgnore":2, "A/R/I":2, "ARI":2
      , "YesNoCancel":3, "Y/N/C":3, "YNC":3, "YesNo":4, "Y/N":4, "YN":4, "RetryCancel":5, "R/C":5, "RC":5
      , "CancelTryAgainContinue":6, "C/T/C":6, "CTC":6, "Iconx":16, "Icon?":32, "Icon!":48, "Iconi":64
      , "Default2":256, "Default3":512, "Default4":768}
  Text := !Params.Length() ? "Press OK to continue." : Params.HasKey(1) ? Params.1 : ""
  Title := !Params.HasKey(2) ? A_ScriptName : (Params.2 = "") ? " " : Params.2
  Options := Params.3, Timeout := "", Type := 0
  if (Options)
  {
      Loop, Parse, Options, % " `t"
          (Temp := Abs(A_LoopField)) || (Temp := TypeArray[A_LoopField]) ? (Type |= Temp)
              : RegExMatch(A_LoopField, "Oi)^T(\d+\.?\d*)$", Match) ? Timeout := Match.1
              : 0
  }
  SetTimer, MoveMsgBox,% (Params.HasKey(4) And Params.HasKey(5))?-1:"Off"
  MsgBox % Type, % Title, % Text, % Timeout
  Loop Parse, % "Timeout,OK,Cancel,Yes,No,Abort,Ignore,Retry,Continue,TryAgain", % ","
      IfMsgBox % Result := A_LoopField
          break
  Return Result

  MoveMsgBox:
  WinHide,% MsgBox := Title " ahk_class #32770 ahk_pid " DllCall("GetCurrentProcessId")
  DetectHiddenWindows, On
  WinMove,% MsgBox,,% Params.4,% Params.5
  WinShow,% MsgBox
  Return
}