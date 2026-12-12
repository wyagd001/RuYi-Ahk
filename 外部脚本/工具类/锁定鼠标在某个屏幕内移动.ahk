;|3.0|2026.11.02|1754
#SingleInstance Force
#Persistent
#NoEnv
LockArea := A_Args[1]
; ==========================================
; 全局变量定义
; ==========================================
global hHook := 0
global IsLocked := False
global LockLeft := 0, LockTop := 0, LockRight := 0, LockBottom := 0
DllCall("SetThreadDpiAwarenessContext", "Ptr", -3, "Ptr")
OnExit, ExitSub

if (LockArea = "主屏幕")
{
  LockRight := A_ScreenWidth, LockBottom := A_ScreenHeight
  gosub LockMouse
}
; ==========================================
; 锁定到当前鼠标所在的屏幕
; ==========================================
if (IsLocked) {
  UnlockMouse()
} else {
  ; 获取当前鼠标所在屏幕的边界
  CoordMode, Mouse, Screen
  MouseGetPos, mX, mY
  SysGet, MonitorCount, MonitorCount
  
  Loop, %MonitorCount% {
    SysGet, Mon, Monitor, %A_Index%
    if (mX >= MonLeft && mX < MonRight && mY >= MonTop && mY < MonBottom) {   ;判断鼠标现在在那个屏幕内
      LockLeft := MonLeft
      LockTop := MonTop
      LockRight := MonRight
      LockBottom := MonBottom
      Break
    }
  }
}

LockMouse:
InstallMouseHook()
IsLocked := True
ToolTip, 🔒 鼠标已硬锁定 (WH_MOUSE_LL)
SetTimer, RemoveToolTip, -2000
return

; 脚本退出时自动卸载钩子
ExitSub:
  UnlockMouse()
  ExitApp
return

; ==========================================
; F2: 解锁鼠标
; ==========================================
!q::
  UnlockMouse()
return

UnlockMouse() {
  if (hHook) {
    DllCall("UnhookWindowsHookEx", "Ptr", hHook)
    hHook := 0
  }
  IsLocked := False
  ToolTip, 🔓 鼠标已解锁
  SetTimer, RemoveToolTip, -2000
}

RemoveToolTip:
  ToolTip
return

; ==========================================
; 核心功能：安装低级鼠标钩子
; ==========================================
InstallMouseHook() {
  if (hHook)
    return
      
  ; 注册回调函数
  ; WH_MOUSE_LL = 14
  hHook := DllCall("SetWindowsHookEx", "Int", 14, "Ptr", RegisterCallback("LowLevelMouseProc", "Fast"), "Ptr", 0, "UInt", 0, "Ptr")
  
  if (!hHook) {
    MsgBox, 安装鼠标钩子失败！
  }
}

; ==========================================
; 低级鼠标钩子回调函数
; ==========================================
LowLevelMouseProc(nCode, wParam, lParam) {
  ; nCode < 0 时，必须调用 CallNextHookEx
  if (nCode < 0) {
    return DllCall("CallNextHookEx", "Ptr", 0, "Int", nCode, "UInt", wParam, "Ptr", lParam)
  }

  ; 只处理鼠标移动消息 (WM_MOUSEMOVE = 0x0200)
  ; 注意：低级钩子接收的是 MSLLHOOKSTRUCT 结构体
  if (wParam = 0x0200 || wParam = 0x0201 || wParam = 0x0202 || wParam = 0x0207 || wParam = 0x0208) {

    ; 解析 lParam 指向的 MSLLHOOKSTRUCT
    ; typedef struct { LONG x; LONG y; DWORD mouseData; DWORD flags; DWORD time; ULONG_PTR dwExtraInfo; } MSLLHOOKSTRUCT;
    mouseX := NumGet(lParam + 0, "Int")
    mouseY := NumGet(lParam + 4, "Int")
    
    ; 检查是否超出边界
    newX := mouseX
    newY := mouseY
    changed := False
    
    if (mouseX < LockLeft) {
        newX := LockLeft
        changed := True
    } else if (mouseX >= LockRight) {
      newX := LockRight - 1
      changed := True
    }
    
    if (mouseY < LockTop) {
      newY := LockTop
      changed := True
    } else if (mouseY >= LockBottom) {
      newY := LockBottom - 1
      changed := True
    }
    
    ; 如果坐标被修正，我们需要阻止原始移动事件，并强制设置新位置
    if (changed) {
      ; 1. 阻止原始消息传递（返回非零值通常用于屏蔽，但对于 LL 钩子，更好的做法是修改位置）
      ; 注意：在 WH_MOUSE_LL 中，直接返回 1 会屏蔽该消息，导致鼠标不动。
      ; 但为了平滑体验，我们通常允许消息传递，但随后立即用 SetCursorPos 修正位置。
      ; 或者，更激进的做法：屏蔽移动消息，手动设置位置。
      
      ; 这里采用“屏蔽+重设”策略，确保鼠标无法移出边界
      DllCall("SetCursorPos", "Int", newX, "Int", newY)
      
      ; 返回 1 表示我们处理了该消息，不再传递给其他钩子或窗口
      ; 注意：这可能会导致某些依赖精确鼠标移动的应用（如游戏）行为异常
      return 1 
    }
  }
  
  ; 对于其他消息或未越界的移动，传递给下一个钩子
  return DllCall("CallNextHookEx", "Ptr", 0, "Int", nCode, "UInt", wParam, "Ptr", lParam)
}