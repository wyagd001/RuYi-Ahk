;|3.0|2026.11.07|1756
; 示例：热键 Win+P 固定D:\Work
; #p::PinFolderToHome("D:\Soft")
; #u::UnpinFolderFromHome("D:\Soft")
Mode := A_Args[1]
CandySel := A_Args[2]
if (Mode="pin")
  PinFolderToHome(CandySel)
else if (Mode="unpin")
  UnpinFolderFromHome(CandySel)
Return

; AHK v1 固定文件夹到主页/快速访问
PinFolderToHome(ppath) {
    shell := ComObjCreate("Shell.Application")
    folder := shell.NameSpace(ppath)
    if (folder)
        folder.Self.InvokeVerb("pintohome")
}

; 取消固定
UnpinFolderFromHome(ppath) {
    shell := ComObjCreate("Shell.Application")
    folder := shell.NameSpace(ppath)
    if (folder)
        folder.Self.InvokeVerb("unpinfromhome")
}
