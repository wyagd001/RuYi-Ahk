RuYi_GetRuYiDir()
{
  if FileExist(A_ScriptDir "\如一.exe")
    return A_ScriptDir
  if FileExist(A_ScriptDir "\..\如一.exe")
    return GetFullPathName(A_ScriptDir "\..")
  else if FileExist(A_ScriptDir "\..\..\如一.exe")
    return GetFullPathName(A_ScriptDir "\..\..")
  else if FileExist(A_ScriptDir "\..\..\..\如一.exe")
    return GetFullPathName(A_ScriptDir "\..\..\..")
  else if FileExist(A_ScriptDir "\..\..\..\..\如一.exe")
    return GetFullPathName(A_ScriptDir "\..\..\..\..")
  else if FileExist(A_ScriptDir "\..\..\..\..\..\如一.exe")
    return GetFullPathName(A_ScriptDir "\..\..\..\..\..")
}

GetFullPathName(fpath) {
    cc := DllCall("GetFullPathName", "str", fpath, "uint", 0, "ptr", 0, "ptr", 0, "uint")
    buf := Buffer(cc * 2)
    DllCall("GetFullPathName", "str", fpath, "uint", cc, "Ptr", buf, "ptr", 0, "uint")
    return StrGet(buf)
}