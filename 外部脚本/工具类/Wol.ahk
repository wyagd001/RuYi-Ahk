;|3.0|2026.10.19|1665
;豆包所写脚本
#NoEnv
SendMode Input
SetWorkingDir %A_ScriptDir%
; ========= 配置 =========
CandySel := A_Args[1]
;MAC := "00-E0-4C-38-7B-49"  ;目标MAC，支持 AA:BB:CC:DD:EE:FF / AA-BB-CC-DD-EE-FF
BcastIP := "255.255.255.255"
PORT := 9
; ========================
 WoL_Send(CandySel, BcastIP, PORT)
return

WoL_Send(MacStr, IP, Port) {
    ;常量定义
    AF_INET := 2
    SOCK_DGRAM := 2
    IPPROTO_UDP := 17
    SOL_SOCKET := 0xFFFF
    SO_BROADCAST := 0x0020

    ;清理MAC分隔符
    MacStr := RegExReplace(MacStr, "[^0-9A-Fa-f]","")
    if (StrLen(MacStr) != 12) {
        MsgBox, MAC地址格式错误！
        return false
    }

    ;构造魔术包：6个0xFF + MAC重复16次
    VarSetCapacity(packet, 102, 0) ;魔术包固定102字节
    offset := 0
    ;6个FF
    Loop,6 {
        NumPut(0xFF, packet, offset, "UChar")
        offset +=1
    }
    ;MAC 16遍
    Loop,16 {
        Loop,6 {
            h := "0x" SubStr(MacStr, A_Index*2-1,2)
            NumPut(h, packet, offset, "UChar")
            offset +=1
        }
    }

    ;1. 初始化Winsock
    VarSetCapacity(wsaData, 400)
    DllCall("ws2_32\WSAStartup", "UShort",0x0202, "Ptr",&wsaData)

    ;2. 创建UDP socket
    hSocket := DllCall("ws2_32\socket", "Int",AF_INET, "Int",SOCK_DGRAM, "Int",IPPROTO_UDP)
    if (hSocket = -1) {
        MsgBox 创建socket失败
        DllCall("ws2_32\WSACleanup")
        return false
    }

    ;3. 开启广播选项 SO_BROADCAST
    VarSetCapacity(broadOpt,4,0)
    NumPut(1, broadOpt,0,"UInt")
    DllCall("ws2_32\setsockopt", "Ptr",hSocket, "Int",SOL_SOCKET, "Int",SO_BROADCAST, "Ptr",&broadOpt, "Int",4)

    ;4. 填充 sockaddr_in 目标地址结构
    VarSetCapacity(sockAddr,16,0)
    NumPut(AF_INET, sockAddr,0,"UShort")
    NumPut(DllCall("ws2_32\htons","UShort",Port), sockAddr,2,"UShort")
    NumPut(DllCall("ws2_32\inet_addr","AStr",IP), sockAddr,4,"UInt")

    ;5. sendto 发送UDP广播包
    sent := DllCall("ws2_32\sendto"
        , "Ptr",hSocket
        , "Ptr",&packet
        , "Int",102
        , "Int",0
        , "Ptr",&sockAddr
        , "Int",16)

    ;6. 关闭socket，清理
    DllCall("ws2_32\closesocket", "Ptr",hSocket)
    DllCall("ws2_32\WSACleanup")

    if (sent = 102) {
        ToolTip 魔术包发送成功
        SetTimer, ToolTip,-1500
        return true
    }else{
        MsgBox 发包失败，错误码%A_LastError%
        return false
    }
}

ToolTip:
    ToolTip
return
