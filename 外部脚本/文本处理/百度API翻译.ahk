;|3.0|2026.11.29|1398
#SingleInstance force
#Include <Ruyi>
A_RuYiDir := RuYi_GetRuYiDir()
IniFile := A_RuYiDir "\配置文件\外部脚本\文本处理\百度API翻译.ini"

CandySel := A_Args[1]
;CandySel:= "I don't know your name!"   ;这是应用举例
if !CandySel
{
	DetectHiddenWindows, On
	ControlGetText, CandySel, Edit1, 获取当前窗口信息_ 
	DetectHiddenWindows, Off
}

/*
取代失效的deepl免费翻译api
原作者地址：https://www.autohotkey.com/boards/viewtopic.php?f=28&t=105759
首先，您需要去百度翻译申请一个APPID，当然包含相应的SecretKey。
可以去这个页面进行申请
http://api.fanyi.baidu.com/api/trans/product/index
申请完后，填写到脚本的配置中。如果您没有appid，弹出来的窗口是没有结果的。
*/
if !FileExist(iniFile)
{
  Gui +LastFound
  Gui Font, s10
  Gui Add, Text,x10 y10, APPID：
  Gui Add, Edit, x+10 w200 vuserAPPID
  Gui Add, Text,x10 y40, 密匙：
  Gui Add, Edit, x+10 w200 vuserPwd

  Gui Add, Button, default gOkSet, 确定
  Gui Show,, 设置百度翻译 API
  return

OkSet:
  Gui, Submit
  if (userAPPID = "" || userPwd = "")
  {
      MsgBox, 用户Id、密匙不可为空！
      return
  }
  IniWrite, %userAPPID%, %iniFile%, 配置, BaiduFanyiAPPID
  IniWrite, %userAPPID%, %iniFile%, 配置, BaiduFanyiAPPSEC
  Gui Destroy
}
else
{
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; 务必去申请appid并正确填写到 \配置文件\外部脚本\文本处理\百度API翻译.ini 配置文件中
  ;[配置]
  ;BaiduFanyiAPPID:="20261234567890123"             ;填写自己的appid, 这是一个示例
  ;BaiduFanyiAPPSEC:="_2MM__oWbfA4MQDdlJoP"            ;填写自己的密匙
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
  IniRead, BaiduFanyiAPPID, %iniFile%, 配置, BaiduFanyiAPPID
  IniRead, BaiduFanyiAPPSEC, %iniFile%, 配置, BaiduFanyiAPPSEC
  if ((BaiduFanyiAPPID="ERROR") or (BaiduFanyiAPPID="") or (BaiduFanyiAPPSEC="ERROR") or (BaiduFanyiAPPSEC=""))
    msgbox 读取配置错误请检查 "\配置文件\外部脚本\文本处理\百度API翻译.ini" 文件.
}
;msgbox % BaiduFanyiAPPID " | " BaiduFanyiAPPSEC
result := Baidu_FanyiAPI(BaiduFanyiAPPID, BaiduFanyiAPPSEC,CandySel, "en", "zh")
Baidu_fanyiapi := Json.load(result)
BaiduFanYiResult:=Baidu_fanyiapi["trans_result"][1]["dst"]
GuiText2(BaiduFanYiResult, "百度翻译", CandySel, "bdfy")
/*
  Gui BaiduFanYiGui: Destroy
  Gui BaiduFanYiGui: Color, White
  Gui BaiduFanYiGui: Font,  s12 cBlue ,微软雅黑
  Gui BaiduFanYiGui: +AlwaysOnTop +resize  +MinSize600x400 +LastFound +hwndhBaiduFanYiGui
  Gui BaiduFanYiGui: Add,Edit,r10   -E0x200 -0x200000 vBaiduFanYiGuiEdit +hwndhBaiduFanYiGuiEdit,%BaiduFanYiResult%
    PostMessage, 0xB1, 0, 0, ,ahk_id %hBaiduFanYiGuiEdit%
  Gui BaiduFanYiGui: show, ,百度翻译
*/
return

GuiText2(Gtext2, Title:="", Gtext1:="", Label:="", w:=300, l:=20)
{
	global myedit1, myedit2, TextGuiHwnd
	Gui,GuiText2: Destroy
	Gui,GuiText2: Default
	Gui, +HwndTextGuiHwnd
	if Gtext1
	{
		Gui, Add, Edit, w%w% r%l% -WantReturn vmyedit1
		if Label
		{
			;MsgBox % "Default xp+" w+1 " w100 h1 g" Label
			Gui, Add, Button, % "Default xp+" w+1 " w1 h1 g" Label, 翻译
			Gui, Add, Edit, % "xp+10 w" w " r" l " Multi readonly vmyedit2"
		}
		else
			Gui, Add, Edit, % "xp+" w+10 " w" w " r" l " Multi readonly vmyedit2"
		;MsgBox % "xp+" w+10 " w" w " r" l " Multi readonly vmyedit2"
		GuiControl,, myedit1, %Gtext1%
	}
	else
	{
		Gui, Add, Edit, Multi readonly w%w% r%l% vmyedit2
	}
	GuiControl,, myedit2, %Gtext2%
	gui, Show, AutoSize, % Title
	return

	GuiText2GuiClose:
	GuiText2Guiescape:
	Gui, GuiText2: Destroy
	ExitApp
	Return
}

bdfy:
Gui, GuiText2: Submit, NoHide
if myedit1
{
	result := Baidu_FanyiAPI(BaiduFanyiAPPID, BaiduFanyiAPPSEC, Trim(myedit1), "en", "zh")
  Baidu_fanyiapi := Json.load(result)
  BaiduFanYiResult:=Baidu_fanyiapi["trans_result"][1]["dst"]
	GuiControl,, myedit2, %BaiduFanYiResult%
}
return

Baidu_FanyiAPI(BaiduFanyiAPPID,BaiduFanyiAPPSEC,keyword,from:="en",to:="zh") {
  salt:=A_Now
  , MD5Sign:=MD5(BaiduFanyiAPPID  keyword  salt BaiduFanyiAPPSEC)
  , URL:=Format("http://api.fanyi.Baidu.com/api/trans/vip/translate?q={1}&from={2}&to={3}&appid={4}&salt={5}&sign={6}",keyword,from,to,BaiduFanyiAPPID,salt,MD5Sign )
  , WebRequest := ComObjCreate("WinHttp.WinHttpRequest.5.1")
  , WebRequest.Open("GET", url)
  , WebRequest.Send()
  ; result := WebRequest.ResponseText
  return WebRequest.ResponseText
}

;下面这几个函数可能已经被引用，为了避免冲突，增加上Baidu_前缀
MD5(string, encoding = "UTF-8") {
    return CalcStringHash(string, 0x8003, encoding)
}

; CalcAddrHash ============================================
CalcAddrHash(addr, length, algid, byref hash = 0, byref hashlength = 0)
{
    static h := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, "a", "b", "c", "d", "e", "f"]
           , b := h.minIndex()
    hProv := hHash := o := ""
    if (DllCall("advapi32\CryptAcquireContext", "Ptr*", hProv, "Ptr", 0, "Ptr", 0, "UInt", 24, "UInt", 0xf0000000))
    {
        if (DllCall("advapi32\CryptCreateHash", "Ptr", hProv, "UInt", algid, "UInt", 0, "UInt", 0, "Ptr*", hHash))
        {
            if (DllCall("advapi32\CryptHashData", "Ptr", hHash, "Ptr", addr, "UInt", length, "UInt", 0))
            {
                if (DllCall("advapi32\CryptGetHashParam", "Ptr", hHash, "UInt", 2, "Ptr", 0, "UInt*", hashlength, "UInt", 0))
                {
                    VarSetCapacity(hash, hashlength, 0)
                    if (DllCall("advapi32\CryptGetHashParam", "Ptr", hHash, "UInt", 2, "Ptr", &hash, "UInt*", hashlength, "UInt", 0))
                        loop %hashlength%
                            v := NumGet(hash, A_Index - 1, "UChar")
                            , o .= h[(v >> 4) + b] h[(v & 0xf) + b]
                }
            }
            DllCall("advapi32\CryptDestroyHash", "Ptr", hHash)
        }
        DllCall("advapi32\CryptReleaseContext", "Ptr", hProv, "UInt", 0)
    }
    return o
}

; CalcStringHash ============================================
CalcStringHash(string, algid, encoding = "UTF-8", byref hash = 0, byref hashlength = 0) {
    chrlength := (encoding = "CP1200" || encoding = "UTF-16") ? 2 : 1
    , length := (StrPut(string, encoding) - 1) * chrlength
    , VarSetCapacity(data, length, 0)
    , StrPut(string, &data, floor(length / chrlength), encoding)
    return CalcAddrHash(&data, length, algid, hash, hashlength)
}
/*
    Class: JSON
        JSON lib for AutoHotkey
    Version:
        v1.2.00.00 [updated 03/28/2015 (MM/DD/YYYY)]
    License:
        WTFPL [http://wtfpl.net/]
    Requirements:
        AutoHotkey v1.1.21.00+ OR v2.0-a+
    Installation:
        Use #Include JSON.ahk or #Include <JSON>. Must be copied into a function
        library folder for the latter.
    Others:
        GitHub:     - https://github.com/cocobelgica/AutoHotkey-JSON
        Forum Topic - http://goo.gl/r0zI8t
        Email:      - cocobelgica@gmail.com
*/
class JSON
{
  /*
        Method: Load
          Deserialize a string containing a JSON document to an AHK object.
      Syntax:
          json_obj := JSON.Load( ByRef src [ , jsonize := false ] )
      Parameter(s):
          src  [in, ByRef] - String containing a JSON document
          jsonize     [in] - If true, objects {} and arrays [] are wrapped as
                           JSON.Object and JSON.Array instances respectively.
  */
  Load(ByRef src, jsonize:=false)
  {
    static q := Chr(34)
    args := jsonize ? [ JSON.Object, JSON.Array ] : []
    key := "", is_key := false
    stack := [ tree := [] ]
    is_arr := { (tree): 1 }
    next := q . "{[01234567890-tfn"
    pos := 0
    while ( (ch := SubStr(src, ++pos, 1)) != "" )
    {
      if InStr(" `t`n`r", ch)
        continue
      if !InStr(next, ch)
      {
        ln  := ObjLength(StrSplit(SubStr(src, 1, pos), "`n"))
        col := pos - InStr(src, "`n",, -(StrLen(src)-pos+1))
        msg := Format("{}: line {} col {} (char {})"
        ,   (next == "")      ? ["Extra data", ch := SubStr(src, pos)][1]
          : (next == "'")     ? "Unterminated string starting at"
          : (next == "\")     ? "Invalid \escape"
          : (next == ":")     ? "Expecting ':' delimiter"
          : (next == q)       ? "Expecting object key enclosed in double quotes"
          : (next == q . "}") ? "Expecting object key enclosed in double quotes or object closing '}'"
          : (next == ",}")    ? "Expecting ',' delimiter or object closing '}'"
          : (next == ",]")    ? "Expecting ',' delimiter or array closing ']'"
          : [ "Expecting JSON value(string, number, [true, false, null], object or array)"
            , ch := SubStr(src, pos, (SubStr(src, pos)~="[\]\},\s]|$")-1) ][1]
        , ln, col, pos)
        throw Exception(msg, -1, ch)
      }
      is_array := is_arr[obj := stack[1]]
      if i := InStr("{[", ch)
      {
        val := (proto := args[i]) ? new proto : {}
        is_array? ObjPush(obj, val) : obj[key] := val
        ObjInsertAt(stack, 1, val)
        is_arr[val] := !(is_key := ch == "{")
        next := q . (is_key ? "}" : "{[]0123456789-tfn")
      }
      else if InStr("}]", ch)
      {
        ObjRemoveAt(stack, 1)
        next := stack[1]==tree ? "" : is_arr[stack[1]] ? ",]" : ",}"
      }
      else if InStr(",:", ch)
      {
        is_key := (!is_array && ch == ",")
        next := is_key ? q : q . "{[0123456789-tfn"
      }
      else
      {
        if (ch == q)
        {
          i := pos
          while i := InStr(src, q,, i+1)
          {
            val := StrReplace(SubStr(src, pos+1, i-pos-1), "\\", "\u005C")
            static end := A_AhkVersion<"2" ? 0 : -1
            if (SubStr(val, end) != "\")
              break
          }
          if !i ? (pos--, next := "'") : 0
            continue
          pos := i ; update pos
            val := StrReplace(val,    "\/",  "/")
          , val := StrReplace(val, "\" . q,    q)
          , val := StrReplace(val,    "\b", "`b")
          , val := StrReplace(val,    "\f", "`f")
          , val := StrReplace(val,    "\n", "`n")
          , val := StrReplace(val,    "\r", "`r")
          , val := StrReplace(val,    "\t", "`t")
          i := 0
          while (i := InStr(val, "\",, i+1))
          {
            if (SubStr(val, i+1, 1) != "u") ? (pos -= StrLen(SubStr(val, i)), next := "\") : 0
              continue 2
            ; \uXXXX - JSON unicode escape sequence
            xxxx := Abs("0x" . SubStr(val, i+2, 4))
            if (A_IsUnicode || xxxx < 0x100)
              val := SubStr(val, 1, i-1) . Chr(xxxx) . SubStr(val, i+6)
          }
          if is_key
          {
            key := val, next := ":"
            continue
          }
        }
        else
        {
          val := SubStr(src, pos, i := RegExMatch(src, "[\]\},\s]|$",, pos)-pos)
          static null := "" ; for #Warn
          if InStr(",true,false,null,", "," . val . ",", true) ; if var in
            val := %val%
          else if (Abs(val) == "") ? (pos--, next := "#") : 0
            continue
          val := val + 0, pos += i-1
        }
        is_array? ObjPush(obj, val) : obj[key] := val
        next := obj==tree ? "" : is_array ? ",]" : ",}"
      }
    }
    return tree[1]
  }
  /*
        Method: Dump
          Serialize an object to a JSON formatted string.
      Syntax:
          json_str := JSON.Dump( obj [ , indent := "" ] )
      Parameter(s):
          obj      [in] - The object to stringify.
          indent   [in] - Specify string(s) to use as indentation per level.
    */
  Dump(obj:="", indent:="", lvl:=1)
  {
    static q := Chr(34)
    if IsObject(obj)
    {
      static Type := Func("Type")
      if Type ? (Type.Call(obj) != "Object") : (ObjGetCapacity(obj) == "") ; COM,Func,RegExMatch,File,Property object
        throw Exception("Object type not supported.", -1, Format("<Object at 0x{:p}>", &obj))
      is_array := 0
      for k in obj
        is_array := (k == A_Index)
      until !is_array
      static integer := "integer"
      if indent is %integer%
      {
        if (indent < 0)
          throw Exception("Indent parameter must be a postive integer.", -1, indent)
        spaces := indent, indent := ""
        Loop % spaces
          indent .= " "
      }
      indt := ""
      Loop, % indent ? lvl : 0
        indt .= indent
      lvl += 1, out := "" ; make #Warn happy
      for k, v in obj
      {
        if IsObject(k) || (k == "")
          throw Exception("Invalid object key.", -1, k ? Format("<Object at 0x{:p}>", &obj) : "<blank>")
        if !is_array
          out .= ( ObjGetCapacity([k], 1) ? JSON.Dump(k) : q . k . q ) ; key
              .  ( indent ? ": " : ":" ) ; token + padding
        out .= JSON.Dump(v, indent, lvl) ; value
            .  ( indent ? ",`n" . indt : "," ) ; token + indent
      }
      if (out != "")
      {
        out := Trim(out, ",`n" indent)
        if (indent != "")
          out := "`n" . indt . out . "`n" . SubStr(indt, StrLen(indent)+1)
      }
      return is_array ? "[" . out . "]" : "{" . out . "}"
    }
    ; Number
    if (ObjGetCapacity([obj], 1) == "") ; returns an integer if 'obj' is string
      return obj
    ; String (null -> not supported by AHK)
    if (obj != "")
    {
        obj := StrReplace(obj,  "\",    "\\")
      , obj := StrReplace(obj,  "/",    "\/")
      , obj := StrReplace(obj,    q, "\" . q)
      , obj := StrReplace(obj, "`b",    "\b")
      , obj := StrReplace(obj, "`f",    "\f")
      , obj := StrReplace(obj, "`n",    "\n")
      , obj := StrReplace(obj, "`r",    "\r")
      , obj := StrReplace(obj, "`t",    "\t")
      static needle := (A_AhkVersion<"2" ? "O)" : "") . "[^\x20-\x7e]"
      while RegExMatch(obj, needle, m)
        obj := StrReplace(obj, m[0], Format("\u{:04X}", Ord(m[0])))
    }
    return q . obj . q
  }
  class Object
  {
    __New(args*)
    {
      if ((len := ObjLength(args)) & 1)
        throw Exception("Too few parameters passed to function.", -1, len)
      ObjRawSet(this, "_", []) ; bypass __Set
      Loop % len//2
        this[args[A_Index*2-1]] := args[A_Index*2] ; invoke __Set
    }
    __Set(key, args*)
    {
      ObjPush(this._, key) ; add key to key list and allow __Set to continue normally
    }
    Delete(FirstKey, LastKey*)
    {
      IsRange := ObjLength(LastKey)
      i := 0
      for index, key in ObjClone(this._)
        if IsRange ? (key >= FirstKey && key <= LastKey[1]) : (key = FirstKey)
        {
          ObjRemoveAt(this._, index - (i++))
          if !IsRange ; single key only
            break
        }
      return ObjDelete(this, FirstKey, LastKey*)
    }
    Dump(indent:="")
    {
      return JSON.Dump(this, indent)
    }
    static Stringify := JSON.Object.Dump
    _NewEnum()
    {
      static enum := { "Next": JSON.Object._EnumNext }
      return { base: enum, enum: ObjNewEnum(this._), obj: this }
    }
    _EnumNext(ByRef key, ByRef val:="")
    {
      if r := this.enum.Next(, key)
        val := this.obj[key]
      return r
    }
    ; Do not implement array methods??
    static InsertAt := "", RemoveAt := "", Push := "", Pop := ""
  }
  class Array
  {
    __New(args*)
    {
      args.base := this.base
      return args
    }
    Dump(indent:="")
    {
      return JSON.Dump(this, indent)
    }
    static Stringify := JSON.Array.Dump
  }
  ; Deprecated but maintained for existing scripts using the lib
  static Parse := JSON.Load ; cast to .Load
  static Stringify := JSON.Dump ; cast to .Dump
}
