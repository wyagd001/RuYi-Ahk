;|3.1|2026.09.01|1740
CandySel := A_Args[1]
if !CandySel
{
	DetectHiddenWindows, On
	ControlGetText, CandySel, Edit1, 获取当前窗口信息_ 
	DetectHiddenWindows, Off
	if !CandySel
		exitapp
}

;month := A_MM + 0
TargetFolder := A_Args[2]
;msgbox % TargetFolder

Loop Parse, CandySel, `n, `r
{
  SplitPath, A_LoopField, OutFileName, , OutExtension, OutNameNoExt
  if !FileExist(TargetFolder "\" OutFileName)
    TargetFile := TargetFolder "\" OutFileName
  else
  {
    Findex := 1
    loop 10
    {
      if FileExist(TargetFolder "\" OutNameNoExt Findex "." OutExtension)
      {
        Findex++
        continue
      }
      else
      {
        TargetFile := TargetFolder "\" OutNameNoExt Findex "." OutExtension
        break
      }
    }
  }
  FileMove, %A_LoopField%, %TargetFile%
}
return

