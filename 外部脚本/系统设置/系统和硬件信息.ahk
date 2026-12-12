;|2.7|2026.11.05|1611
#Include <AutoXYWH>
; A_Variables - AutoHotkey Built-in Variables v1.1.2
#SingleInstance Force
#NoEnv
#NoTrayIcon
SetWorkingDir %A_ScriptDir%

Global A := Array()
     , G := Array()
     , hLV
     , NT6 := DllCall("GetVersion") & 0xFF > 5
     , Indent := (NT6) ? "    " : ""

userObj := {}
OSObj := {}
Computerobj := {}
YingJianObj := {}
YingJianObj["主板"] := {}
YingJianObj["CPU"] := {}
YingJianObj["BIOS"] := {}

B_index := 0
objWMIService := ComObjGet("winmgmts:{impersonationLevel=impersonate}!\\" . A_ComputerName . "\root\cimv2")
wmi := ComObjGet("winmgmts:{impersonationLevel=impersonate}!\\" . A_ComputerName . "\root\wmi") 
colSettings := objWMIService.ExecQuery("select * from Win32_OperatingSystem")._NewEnum
ComputerSystemProperties := objWMIService.ExecQuery("Select * from Win32_ComputerSystem")._NewEnum
UserAccountProperties := objWMIService.ExecQuery("Select * From Win32_UserAccount")._NewEnum
BaseBoardProperties := objWMIService.ExecQuery("Select * From Win32_BaseBoard")._NewEnum
PhysicalMemoryProperties := objWMIService.ExecQuery("Select * From Win32_PhysicalMemory")._NewEnum
CPUProperties := objWMIService.ExecQuery("Select * From Win32_Processor")._NewEnum
;DesktopMonitorProperties := objWMIService.ExecQuery("Select * From Win32_DesktopMonitor")._NewEnum
DesktopMonitorProperties := wmi.ExecQuery("Select * From WmiMonitorID WHERE Active=TRUE")._NewEnum
monitors := wmi.ExecQuery("SELECT * FROM WmiMonitorListedSupportedSourceModes WHERE Active=TRUE")
DiskDriveProperties := objWMIService.ExecQuery("Select * From Win32_DiskDrive")._NewEnum
DiskPartitionProperties := objWMIService.ExecQuery("Select * From Win32_LogicalDiskToPartition")._NewEnum
DiskPartitionProperties2 := objWMIService.ExecQuery("Select * From Win32_DiskPartition")._NewEnum
BIOSProperties := objWMIService.ExecQuery("Select * From Win32_BIOS")._NewEnum
DisplayProperties := objWMIService.ExecQuery("Select * From Win32_DisplayConfiguration")._NewEnum
VideoControlProperties := objWMIService.ExecQuery("Select * From win32_VideoController")._NewEnum
SoundDeviceProperties := objWMIService.ExecQuery("Select * From Win32_SoundDevice")._NewEnum
NetworkAdapterProperties := objWMIService.ExecQuery("Select * From Win32_NetworkAdapter")._NewEnum
NetworkAdapterConfigProperties := objWMIService.ExecQuery("Select * From Win32_NetworkAdapterConfiguration WHERE IPEnabled = True")._NewEnum
PrinterProperties := objWMIService.ExecQuery("Select * From Win32_Printer")._NewEnum
LocalShare := objWMIService.ExecQuery("Select * From Win32_Share")._NewEnum

While colSettings[strOSItem] 
{
	OSobj["操作系统"] := strOSItem.Caption
  OSobj["系统构架"] := strOSItem.OSArchitecture
  OSobj["系统版本"] := strOSItem.Version
  OSobj["系统厂商"] := strOSItem.Manufacturer
	OSobj["内存"] := Floor(strOSItem.TotalVisibleMemorySize / 1024 / 1000) "Gb"
	OSobj["安装时间"] := substr(strOSItem.InstallDate, 1, 14)
	OSobj["Windows序列号"] := strOSItem.SerialNumber
	OSobj["开机时间"] := substr(strOSItem.LastBootUpTime, 1, 14)
	OSobj["BootDevice"] := strOSItem.BootDevice
	OSobj["时区"] := Ceil(strOSItem.CurrentTimeZone / 60)
}

While ComputerSystemProperties[objProperty]
{
	Computerobj["工作组"] := objProperty.Domain
	Computerobj["系统类型"] := objProperty.SystemType
}

While UserAccountProperties[objProperty]
{
	if (objProperty["Name"] = "DefaultAccount") or (objProperty["Name"] = "Guest") or (objProperty["Name"] = "WDAGUtilityAccount")
		continue
	B_index ++
	userobj[B_index] := {}
	userobj[B_index]["Name"] := objProperty["Name"]
	userobj[B_index]["SID"] := objProperty["SID"]
}

While BaseBoardProperties[objProperty]
{
	YingJianObj["主板"]["制造商"] := objProperty["Manufacturer"]
	YingJianObj["主板"]["型号"] := objProperty["Product"]
	YingJianObj["主板"]["版本"] := objProperty["Version"]
}
B_Index := 0
While PhysicalMemoryProperties[objProperty]
{
	B_index ++
	YingJianObj["内存" B_Index] := {}
	YingJianObj["内存" B_Index]["大小"] := Floor(objProperty["Capacity"] / 1024 / 1024 / 1000) "Gb"
	YingJianObj["内存" B_Index]["制造商"] := objProperty["Manufacturer"]
	YingJianObj["内存" B_Index]["频率"] :=  objProperty["Speed"] "Mhz"
	YingJianObj["内存" B_Index]["插槽"] :=  objProperty["DeviceLocator"]
}

While CPUProperties[objProperty]
{
  YingJianObj["CPU"]["厂商"] := objProperty["Manufacturer"]
	YingJianObj["CPU"]["型号"] := objProperty["Name"]
	YingJianObj["CPU"]["核"] := objProperty["NumberOfCores"]
  YingJianObj["CPU"]["插槽"] := objProperty["SocketDesignation"]
  YingJianObj["CPU"]["频率"] := round(objProperty["MaxClockSpeed"] / 1000)
}

VarSetCapacity(DD,840,0)
NumPut(840,DD,0,"UInt")
tmpobj:={}
loop 10
{
  DllCall("EnumDisplayDevicesW", "wStr", "\\.\DISPLAY" . A_Index, "UInt", 0, "Ptr", &DD, "UInt",1)
  devName := StrGet(&DD+4, "UTF-16")
  devid := StrGet(&DD+328, "UTF-16")
  if !devName
    continue
  ;msgbox % devName "☆" devid
  devid := Strreplace(devid, "\\?\")
  devid := Strreplace(devid, "#", "\")
  devid := SubStr(devid, 1, InStr(devid, "\", , 0)-1)
  ;msgbox % devid
  tmpobj["\\.\DISPLAY" . A_Index] := devid
}

m:={}
for monitor in monitors {
    m[monitor.InstanceName] := {}
    ;msgbox % monitor.InstanceName
    m[monitor.InstanceName]["名称"] := monitor.InstanceName
    for mode in monitor.MonitorSourceModes {
        totalPixels := mode.HorizontalActivePixels * mode.VerticalActivePixels
        if (mode.HorizontalImageSize > 100) {
            if (totalPixels > maxPixels) {
                maxPixels := totalPixels
                monitorWidth := mode.HorizontalImageSize
                monitorHeight := mode.VerticalImageSize
            }
        }
        currentRefresh := Round(mode.VerticalRefreshRateNumerator / mode.VerticalRefreshRateDenominator, 1)
        if (totalPixels > (nativeWidth * nativeHeight) || (totalPixels = (nativeWidth * nativeHeight) && currentRefresh > nativeRefresh)) {
            nativeWidth := mode.HorizontalActivePixels
            nativeHeight := mode.VerticalActivePixels
            nativeRefresh := currentRefresh
        }
    }
    if (monitorWidth > 0 && monitorHeight > 0) {
        diagonalInches := Round(Sqrt(monitorWidth**2 + monitorHeight**2) / 25.4, 1)
        output := monitorWidth . "x" . monitorHeight . "mm(" . diagonalInches . "inch)"
    }
    m[monitor.InstanceName]["物理尺寸"] := output
    if (nativeWidth > 0 && nativeHeight > 0) {
        output := nativeWidth . "x" . nativeHeight . "@" . nativeRefresh . "Hz"
    }
    m[monitor.InstanceName]["原生尺寸"] := output
}

B_Index := 0
While DesktopMonitorProperties[objProperty]
{
  output:=""
	B_index ++
	YingJianObj["显示器" B_Index] := {}
	;YingJianObj["显示器" B_Index]["型号"] := substr(objProperty["PNPDeviceID"], 9, instr(objProperty["PNPDeviceID"], "\", , 10)-9)
  YingJianObj["显示器" B_Index]["型号"] := objProperty["InstanceName"]
  ;msgbox % objProperty["InstanceName"]
	YingJianObj["显示器" B_Index]["制造商"] := GetManufacturerName(objProperty["ManufacturerName"])
  loop 10
  {
    SysGet, monitorName, MonitorName, % A_index
    if Instr(objProperty["InstanceName"], tmpobj[monitorName])
    {
      YingJianObj["显示器" B_Index]["系统名称"] := monitorName
      break
    }
  }
  VarSetCapacity(devMode, 156, 0)
  NumPut(156, devMode, 36, "UShort")    ;;∙----∙dmSize.
  output := ScreenResolution_Get(monitorName)
/*
  if (DllCall("EnumDisplaySettingsA", "AStr", monitorName, "UInt", -1, "Ptr", &devMode)) {    ;;∙----∙ENUM_CURRENT_SETTINGS = -1
    currentRefresh := NumGet(devMode, 120, "UInt")
    currentBPP := NumGet(devMode, 104, "UInt")
    currentWidth := NumGet(devMode, 108, "UInt")
    currentHeight := NumGet(devMode, 112, "UInt")
    output .= currentWidth . "x" . currentHeight 
                   . " @ " . currentRefresh . "Hz (" . currentBPP . "-bit)`n"
  }
*/
  ;msgbox % monitorName "-" output
  YingJianObj["显示器" B_Index]["当前分辨率"] := output
  ;output := ScreenResolution_List(monitorName)
  ;Arr:=strsplit(output, ",")
  YingJianObj["显示器" B_Index]["原生分辨率"] := m[objProperty["InstanceName"]]["原生尺寸"]
  YingJianObj["显示器" B_Index]["物理尺寸"] := m[objProperty["InstanceName"]]["物理尺寸"]
}
B_Index := 0
DskObj := MSFT_PhysicalDisk()   ; WIn8+
While DiskDriveProperties[objProperty]
{
	B_index ++
	YingJianObj["硬盘" B_Index] := {}
	YingJianObj["硬盘" B_Index]["型号"] := objProperty["Model"]
  ;msgbox % objProperty["Model"]
	for k, v in DskObj
	{
    ;msgbox % objProperty["Model"] "|" v.FriendlyName
		if instr(objProperty["Model"], v.FriendlyName)
			YingJianObj["硬盘" B_Index]["类型"] := v.MediaType
	}
	YingJianObj["硬盘" B_Index]["大小"] := objProperty["Size"] / 1024 / 1024 / 1024
	YingJianObj["硬盘" B_Index]["序列号"] := objProperty["SerialNumber"]
	YingJianObj["硬盘" B_Index]["分区数"] := objProperty["Partitions"]
	YingJianObj["硬盘" B_Index]["DeviceID"] := objProperty["DeviceID"]
}
B_Index := 0
While DiskPartitionProperties[objProperty]
{
  ; Antecedent \\Win11\root\cimv2:Win32_DiskPartition.DeviceID="Disk #0, Partition #2"
  ; Dependent  \\Win11\root\cimv2:Win32_LogicalDisk.DeviceID="D:"
  ;msgbox % objProperty["Antecedent"]
	if instr(objProperty["Antecedent"], "Disk #0")
		YingJianObj["硬盘1"]["分区"] .= substr(objProperty["Dependent"], instr(objProperty["Dependent"], "=")+2, 2) " "   ; 提取盘符
	else if instr(objProperty["Antecedent"], "Disk #1")
		YingJianObj["硬盘2"]["分区"] .= substr(objProperty["Dependent"], instr(objProperty["Dependent"], "=")+2, 2) " "
	else if instr(objProperty["Antecedent"], "Disk #2")
		YingJianObj["硬盘3"]["分区"] .= substr(objProperty["Dependent"], instr(objProperty["Dependent"], "=")+2, 2) " "
	else if instr(objProperty["Antecedent"], "Disk #3")
		YingJianObj["硬盘4"]["分区"] .= substr(objProperty["Dependent"], instr(objProperty["Dependent"], "=")+2, 2) " "
  ; C: D: E:
  ;msgbox % YingJianObj["硬盘1"]["分区"]
}

While DiskPartitionProperties2[objProperty]
{
  ; 
  ;msgbox % objProperty["Description"] "|" objProperty["Name"] "|" instr(objProperty["Name"], "Disk #0, Partition ")
  if instr(objProperty["Name"], "磁盘 #0，分区 ") or instr(objProperty["Name"], "Disk #0, Partition ")
  {
    if instr(objProperty["Name"], "磁盘 #0，分区 ")
      YingJianObj["硬盘1"]["分区信息二"] .= StrReplace(objProperty["Name"], "磁盘 #0，分区 ") " " Round(objProperty["Size"] / 1024 / 1024 / 1024, 2) "Gb " objProperty["Description"] "☆"
    else if instr(objProperty["Name"], "Disk #0, Partition ")
      YingJianObj["硬盘1"]["分区信息二"] .= StrReplace(objProperty["Name"], "Disk #0, Partition ") " " Round(objProperty["Size"] / 1024 / 1024 / 1024, 2) "Gb " objProperty["Description"] "☆"
    ;msgbox % YingJianObj["硬盘1"]["分区二"]
  }
  if instr(objProperty["Name"], "磁盘 #1，分区 ") or instr(objProperty["Name"], "Disk #1, Partition ")
  {
    if instr(objProperty["Name"], "磁盘 #1，分区 ")
      YingJianObj["硬盘2"]["分区信息二"] .= StrReplace(objProperty["Name"], "磁盘 #1，分区 ")  " " Round(objProperty["Size"] / 1024 / 1024 / 1024, 2) "Gb " objProperty["Description"] "☆"
    else if instr(objProperty["Name"], "Disk #1, Partition ")
      YingJianObj["硬盘2"]["分区信息二"] .= StrReplace(objProperty["Name"], "Disk #1, Partition ")  " " Round(objProperty["Size"] / 1024 / 1024 / 1024, 2) "Gb " objProperty["Description"] "☆"
  }
  if instr(objProperty["Name"], "磁盘 #2，分区 ") or instr(objProperty["Name"], "Disk #2, Partition ")
  {
		YingJianObj["硬盘3"]["分区信息二"] .= StrReplace(objProperty["Name"], "磁盘 #2，分区 ")  " " Round(objProperty["Size"] / 1024 / 1024 / 1024, 2) "Gb " objProperty["Description"] "☆"
  }
  if instr(objProperty["Name"], "磁盘 #3，分区 ") or instr(objProperty["Name"], "Disk #3, Partition ")
  {
		YingJianObj["硬盘4"]["分区信息二"] .= StrReplace(objProperty["Name"], "磁盘 #3，分区 ")  " " Round(objProperty["Size"] / 1024 / 1024 / 1024, 2) "Gb " objProperty["Description"] "☆"
  }
}

B_Index := 0
While NetworkAdapterProperties[objProperty]
{
	;if !objProperty["NetEnabled"]
		;continue
  if !objProperty["PhysicalAdapter"]  ;只列举 PhysicalAdapterx 值为真的网卡
		continue
	B_index ++
	YingJianObj["网络适配器" B_Index] := {}
	YingJianObj["网络适配器" B_Index]["MAC"] := objProperty["MACAddress"]
	YingJianObj["网络适配器" B_Index]["制造商"] := objProperty["Manufacturer"]
	YingJianObj["网络适配器" B_Index]["名称"] := objProperty["Name"]
	YingJianObj["网络适配器" B_Index]["显示名称"] := objProperty["NetConnectionID"]
	YingJianObj["网络适配器" B_Index]["Speed"] := Ceil(objProperty["Speed"] / 1000 / 1000)
  YingJianObj["网络适配器" B_Index]["激活状态"] := objProperty["NetEnabled"] ? "已连接" : "未连接"
}
B_Index := 0
While NetworkAdapterConfigProperties[objProperty]
{
	;msgbox % objProperty.IPAddress[0]
	;if !instr(objProperty.IPAddress[0], A_IPAddress1)
		;continue
  B_index ++
	YingJianObj["网络适配器配置" B_Index] := {}
	YingJianObj["网络适配器配置" B_Index]["描述"] := objProperty["Description"]
	YingJianObj["网络适配器配置" B_Index]["Ip"] := objProperty["IPAddress"][0]
	YingJianObj["网络适配器配置" B_Index]["子网掩码"] := objProperty["IPSubnet"][0]
	YingJianObj["网络适配器配置" B_Index]["默认网关"] := objProperty.DefaultIPGateway[0]
	YingJianObj["网络适配器配置" B_Index]["DNS"] := objProperty.DNSServerSearchOrder[0]
	YingJianObj["网络适配器配置" B_Index]["MAC"] := objProperty["MACAddress"]
}
B_Index := 0
While SoundDeviceProperties[objProperty]
{
	B_index ++
	YingJianObj["声卡" B_Index] := {}
	YingJianObj["声卡" B_Index]["名称"] := objProperty["Caption"]
}
While BIOSProperties[objProperty]
{
	YingJianObj["BIOS"]["制造商"] := objProperty["Manufacturer"]
  YingJianObj["BIOS"]["名称"] := objProperty["Name"]
	YingJianObj["BIOS"]["版本号"] := objProperty["SMBIOSBIOSVersion"]
}
B_Index := 0
While DisplayProperties[objProperty]
{
	B_index ++
	YingJianObj["显卡" B_Index] := {}
	YingJianObj["显卡" B_Index]["名称"] := objProperty["DeviceName"]
	YingJianObj["显卡" B_Index]["版本号"] := objProperty["DriverVersion"]
}
B_Index := 0
While VideoControlProperties[objProperty]
{
  B_index ++
	YingJianObj["GPU" B_Index] := {}
	YingJianObj["GPU" B_Index]["名称"] := objProperty["Caption"]
	YingJianObj["GPU" B_Index]["宽"] := objProperty["CurrentHorizontalResolution"]
	YingJianObj["GPU" B_Index]["高"] := objProperty["CurrentVerticalResolution"]
	YingJianObj["GPU" B_Index]["版本"] := objProperty["DriverVersion"]
  YingJianObj["GPU" B_Index]["版本时间"] := SubStr(objProperty["driverDate"], 1, 8)
}
B_Index := 0
While PrinterProperties[objProperty]
{
	B_index ++
	YingJianObj["打印机" B_Index] := {}
	YingJianObj["打印机" B_Index]["名称"] := objProperty["DriverName"]
	YingJianObj["打印机" B_Index]["默认打印机"] := objProperty["Default"]
	YingJianObj["打印机" B_Index]["端口"] := objProperty["PortName"]
}
B_Index := 0
While LocalShare[objProperty]
{
  if (SubStr(objProperty["Name"], 0) = "$")
    continue
	B_index ++
	YingJianObj["共享目录" B_Index] := {}
	YingJianObj["共享目录" B_Index]["名称"] := objProperty["Name"]
	YingJianObj["共享目录" B_Index]["路径"] := objProperty["Path"]
}

; Operating System and User Information
G.Push([20, "操作系统"])
A.Push(["A_ComputerName(主机名)", A_ComputerName, 20, "systeminfo"])
A.Push(["工作组", Computerobj["工作组"], 20, "systeminfo"])
A.Push(["A_OSType", A_OSType, 20, "systeminfo"])
A.Push(["SystemType", Computerobj["系统类型"], 20, "systeminfo"])
A.Push(["A_Is64bitOS", A_Is64bitOS, 20, "systeminfo"])
A.Push(["A_OSVersion(OS 版本)", A_OSVersion, 20, "systeminfo"])
A.Push(["A_Language", A_Language, 20, "systeminfo"])
for k, v in OSobj
{
	A.Push([k, v, 20, "msinfo32"])
}

G.Push([30, "用户信息"])
A.Push(["A_UserName(当前用户名)", A_UserName, 30])
A.Push(["A_IsAdmin(管理员权限)", A_IsAdmin, 30])
for k, v in userobj
{
	A.Push([k "_用户名", v["Name"], 30])
	A.Push([k "_SID", v["SID"], 30])
}
; Screen Resolution
G.Push([40, "屏幕分辨率"])
A.Push(["A_ScreenWidth", A_ScreenWidth, 40])
A.Push(["A_ScreenHeight", A_ScreenHeight, 40])
A.Push(["A_ScreenDPI", A_ScreenDPI, 40])

; AutoHotkey Information
G.Push([10, "AutoHotkey信息"])
A.Push(["A_AhkPath", A_AhkPath, 10])
A.Push(["A_AhkVersion", A_AhkVersion, 10])
A.Push(["A_IsUnicode", A_IsUnicode, 10])
A.Push(["A_PtrSize", A_PtrSize, 10])

; Script Properties
G.Push([50, "脚本属性"])
A.Push(["A_WorkingDir", A_WorkingDir, 50, "打开路径"])
A.Push(["A_ScriptDir", A_ScriptDir, 50, "打开路径"])
A.Push(["A_ScriptName", A_ScriptName, 50])
A.Push(["A_ScriptFullPath", A_ScriptFullPath, 50, "打开路径"])
A.Push(["A_ScriptHwnd", A_ScriptHwnd, 50])
A.Push(["A_IsCompiled", A_IsCompiled, 50])
A.Push(["A_IsSuspended", A_IsSuspended, 50])
A.Push(["A_IsPaused", A_IsPaused, 50])

; Date and Time
G.Push([60, "日期及时间"])
A.Push(["A_DDDD", A_DDDD, 60])
A.Push(["A_DDD", A_DDD, 60])
A.Push(["A_MDAY", A_MDAY, 60])
A.Push(["A_WDay", A_WDay, 60])
A.Push(["A_YDay", A_YDay, 60])
A.Push(["A_YWeek", A_YWeek, 60])
A.Push(["A_Now", A_Now, 60])
A.Push(["A_NowUTC", A_NowUTC, 60])
A.Push(["A_TickCount", A_TickCount, 60])

; Special Paths
G.Push([140, "特殊路径"])
A.Push(["A_Temp", A_Temp, 140, "打开路径"])
A.Push(["A_WinDir", A_WinDir, 140, "打开路径"])
A.Push(["ProgramFiles", ProgramFiles, 140, "打开路径"])
A.Push(["A_ProgramFiles", A_ProgramFiles, 140, "打开路径"])
A.Push(["A_AppData", A_AppData, 140, "打开路径"])
A.Push(["A_AppDataCommon", A_AppDataCommon, 140, "打开路径"])
A.Push(["A_Desktop", A_Desktop, 140, "打开路径"])
A.Push(["A_DesktopCommon", A_DesktopCommon, 140, "打开路径"])
A.Push(["A_StartMenu", A_StartMenu, 140, "打开路径"])
A.Push(["A_StartMenuCommon", A_StartMenuCommon, 140, "打开路径"])
A.Push(["A_Programs", A_Programs, 140, "打开路径"])
A.Push(["A_ProgramsCommon", A_ProgramsCommon, 140, "打开路径"])
A.Push(["A_Startup", A_Startup, 140, "打开路径"])
A.Push(["A_StartupCommon", A_StartupCommon, 140, "打开路径"])
A.Push(["A_MyDocuments", A_MyDocuments, 140, "打开路径"])
A.Push(["A_ComSpec", A_ComSpec, 140, "打开路径"])
A.Push(["ComSpec", ComSpec, 140, "打开路径"])

; IP Address
G.Push([150, "IP 地址"])
A.Push(["A_IPAddress1", A_IPAddress1, 150, "设置IP"])
A.Push(["A_IPAddress2", A_IPAddress2, 150, "设置IP"])
A.Push(["A_IPAddress3", A_IPAddress3, 150, "设置IP"])
A.Push(["A_IPAddress4", A_IPAddress4, 150, "设置IP"])
B_Index := 1
while IsObject(YingJianObj["网络适配器配置" B_Index])
{
  A.Push(["网络适配器" B_Index, YingJianObj["网络适配器配置" B_Index]["描述"], 150, "ipconfig"])
  A.Push(["MAC" B_Index, YingJianObj["网络适配器配置" B_Index]["MAC"], 150, "ipconfig"])
  A.Push(["Ip地址" B_Index, YingJianObj["网络适配器配置" B_Index]["Ip"], 150, "ipconfig"])
  A.Push(["子网掩码" B_Index, YingJianObj["网络适配器配置" B_Index]["子网掩码"], 150, "ipconfig"])
  A.Push(["默认网关" B_Index, YingJianObj["网络适配器配置" B_Index]["默认网关"], 150, "ipconfig"])
  A.Push(["DNS" B_Index, YingJianObj["网络适配器配置" B_Index]["DNS"], 150, "ipconfig"])
  B_Index ++
}
G.Push([180, "硬件"])
A.Push(["主板", YingJianObj["主板"]["制造商"] "☆" YingJianObj["主板"]["型号"] "☆" YingJianObj["主板"]["版本"], 180])
; 定义 FIRMWARE_TYPE 枚举值
; 0 = Unknown, 1 = Bios, 2 = Uefi, 3 = Max
FirmwareType := 0
result := DllCall("Kernel32.dll\GetFirmwareType", "UInt*", FirmwareType, "UInt")
FirmwareType := (FirmwareType = 0) ? "未知" : ((FirmwareType = 1) ? "Bios" : ((FirmwareType = 2) ? "Uefi" : ""))
A.Push(["BIOS", YingJianObj["BIOS"]["制造商"] "☆" YingJianObj["BIOS"]["名称"] "☆" YingJianObj["BIOS"]["版本号"] "☆类型 " FirmwareType, 180]) 
B_Index := 1
while IsObject(YingJianObj["内存" B_Index])
{
	A.Push(["内存" B_Index, YingJianObj["内存" B_Index]["制造商"] "☆" YingJianObj["内存" B_Index]["大小"] "☆" YingJianObj["内存" B_Index]["频率"] "☆" YingJianObj["内存" B_Index]["插槽"], 180])
	B_Index ++
}
A.Push(["CPU", YingJianObj["CPU"]["厂商"] "☆" YingJianObj["CPU"]["型号"] " (" YingJianObj["CPU"]["核"] " 核)", 180])
A.Push(["CPU",  YingJianObj["CPU"]["插槽"] "☆" YingJianObj["CPU"]["频率"] " MHz", 180])
B_Index := 1
while IsObject(YingJianObj["显示器" B_Index])
{
	A.Push(["显示器" B_Index, YingJianObj["显示器" B_Index]["型号"] "☆" YingJianObj["显示器" B_Index]["制造商"] "☆" YingJianObj["显示器" B_Index]["系统名称"], 180])
  A.Push(["显示器" B_Index, YingJianObj["显示器" B_Index]["当前分辨率"] "☆" YingJianObj["显示器" B_Index]["原生分辨率"] "☆" YingJianObj["显示器" B_Index]["物理尺寸"], 180])
	B_Index ++
}
B_Index := 1
while IsObject(YingJianObj["硬盘" B_Index])
{
  Array := StrSplit(Trim(YingJianObj["硬盘" B_Index]["分区"], " `r`n`t"), " ", " `r`n`t")
  loop % Array.Length()
  {
    ;msgbox % Array[A_index] " - " A_index
    tmps .= Array[A_index] " " CF_DriveGetFileSystem(Array[A_index]) " " CF_DriveGetCapacity(Array[A_index]) " Gb☆"
  }
	A.Push(["硬盘" B_Index, YingJianObj["硬盘" B_Index]["型号"] " (" Ceil(YingJianObj["硬盘" B_Index]["大小"]) " GB)☆" YingJianObj["硬盘" B_Index]["类型"] "☆" tmps, 180])
  A.Push(["", YingJianObj["硬盘" B_Index]["分区信息二"], 180])
	B_Index ++
}

B_Index := 1
while IsObject(YingJianObj["声卡" B_Index])
{
	A.Push(["声卡" B_Index, YingJianObj["声卡" B_Index]["名称"], 180])
	B_Index ++
}
B_Index := 1
while IsObject(YingJianObj["显卡" B_Index])
{
	A.Push(["显卡" B_Index, YingJianObj["显卡" B_Index]["名称"] "☆" YingJianObj["显卡"]["版本号"], 180])
	B_Index ++
}
B_Index := 1
while IsObject(YingJianObj["GPU" B_Index])
{
  A.Push(["GPU" B_Index, YingJianObj["GPU" B_Index]["名称"] "☆" YingJianObj["GPU" B_Index]["宽"] "×" YingJianObj["GPU" B_Index]["高"] "☆" YingJianObj["GPU" B_Index]["版本"] "☆" YingJianObj["GPU" B_Index]["版本时间"], 180])
	B_Index ++
}
B_Index := 1
while IsObject(YingJianObj["网络适配器" B_Index])
{
  A.Push(["网络适配器" B_Index, YingJianObj["网络适配器" B_Index]["名称"] " (" Ceil(YingJianObj["网络适配器" B_Index]["speed"]) " MB)☆" YingJianObj["网络适配器" B_Index]["激活状态"] "☆" YingJianObj["网络适配器" B_Index]["显示名称"], 180, "网络连接"])
	B_Index ++
}
B_Index := 1
while IsObject(YingJianObj["打印机" B_Index])
{
	A.Push(["打印机" B_Index, YingJianObj["打印机" B_Index]["名称"] " - " YingJianObj["打印机" B_Index]["端口"] (YingJianObj["打印机" B_Index]["默认打印机"]?" - 默认打印机":""), 180, "打印机"])
	B_Index ++
}
B_Index := 1
while IsObject(YingJianObj["共享目录" B_Index])
{
	A.Push(["共享目录" B_Index, YingJianObj["共享目录" B_Index]["名称"] " - " YingJianObj["共享目录" B_Index]["路径"], 150, "打开共享"])
	B_Index ++
}

; Cursor
G.Push([160, "光标"])
A.Push(["A_Cursor", A_Cursor, 160])
A.Push(["A_CaretX", A_CaretX, 160])
A.Push(["A_CaretY", A_CaretY, 160])

; Clipboard
G.Push([170, "剪贴板"])
A.Push(["Clipboard", Clipboard, 170])
A.Push(["ClipboardAll", ClipboardAll, 170])

Gui +Resize
Gui Color, 0xFEFEFE

Gui Font, c0x003399, MS Shell Dlg 2
;Gui Font, c0x003399 s9, Segoe UI
Gui Add, Text, x15 y11 w630 h30, 下面显示系统和硬件信息. 

If (NT6) {
    Gui Font, s9 cBlack, Segoe UI
} Else {
    Gui Font, s10 cBlack, Lucida Console
}

Gui Add, ListView, hWndhLV vLV x-1 y48 w810 h339 LV0x4000, 名称|信息|预设动作
If (!NT6) {
    ; Increase row height on Windows XP
    LV_SetImageList(DllCall("ImageList_Create", "Int", 2, "Int", 20, "UInt", 0x18, "Int", 1, "Int", 1, "Ptr"), 1)
    GuiControl +Grid, SysListView321
}
Gui Font

; Footer area
Gui Add, TreeView, hWndhTV x-1 y386 w810 h48 BackgroundF1F5FB Disabled 
Gui Font, s9, Segoe UI
Gui Add, Edit, hWndhEdtSearch vSearch gSearch x10 y398 w186 h23 +0x2000000 ; WS_CLIPCHILDREN
DllCall("SendMessage", "Ptr", hEdtSearch, "UInt", 0x1501, "Ptr", 1, "WStr", "查找", "Ptr") ; Hint text
DllCall("SetParent", "Ptr", hPicSearch, "Ptr", hEdtSearch)
WinSet Style, -0x40000000, ahk_id %hPicSearch% ; -WS_CHILD
ControlFocus,, ahk_id %hEdtSearch%

Gui Show, w820 h432, 系统和硬件信息

Menu ContextMenu, Add, 复制`tCtrl+C, MenuHandler
Menu ContextMenu, Icon, 1&, shell32.dll, 135
Menu ContextMenu, Add, 复制名称, MenuHandler
Menu ContextMenu, Add, 复制信息, MenuHandler
Menu ContextMenu, Add
Menu ContextMenu, Add, 全选`tCtrl+A, SelectAll
Menu ContextMenu, Add
Menu ContextMenu, Add, 打开预设动作, RunP

If (NT6) {
    Loop % G.Length() {
        LV_InsertGroup(hLV, G[A_Index][1], G[A_Index][2]) ; Define LV Groups
    }

    SendMessage 0x109D, 1, 0,, ahk_id %hLV% ; LVM_ENABLEGROUPVIEW

    DllCall("UxTheme.dll\SetWindowTheme", "Ptr", hLV, "WStr", "Explorer", "Ptr", 0)
}

ShowVariables()

OnMessage(0x100, "OnWM_KEYDOWN")
Return

Search:
    Gui Submit, NoHide
    ShowVariables(Search)
Return

ShowVariables(Filter:= "") {
    LV_Delete()
    GuiControl -Redraw, SysListView321

    For Index, Value in A {
        If (InStr(A[Index][1], Filter) || InStr(A[Index][2], Filter)) {
            Row := LV_Add("", Indent . A[Index][1], A[Index][2], A[Index][4])
            If (NT6 && A[Index][3] != "") {
                LV_SetGroup(hLV, Row, A[Index][3])
            }
        }
    }
    GuiControl +Redraw, SysListView321
    LV_ModifyCol(1, 170)
    LV_ModifyCol(2, 470)
    LV_ModifyCol(3, 140)
}

GuiContextMenu:
    If (A_GuiControl == "LV" && LV_GetNext()) {
        Menu ContextMenu, Show    
    }
Return

MenuHandler:
    Copy(A_ThisMenuItemPos)
Return

Copy(Param) {
    Global

    Gui +LastFound
    ControlGetFocus Focus
    If (Focus == "Edit1") {
        Send ^C
        Return
    }

    Output := ""

    If (Param != 1) {
        Row := 0
        Col := (Param == 2) ? 1 : 2

        While(Row := LV_GetNext(Row)) {
            LV_GetText(Text, Row, Col)
            Output .= Text . "`r`n"
        }
    } Else {
        ControlGet Output, List, Selected, SysListView321
    }

    If (Output != "") {
        Output := RegExReplace(Output, "m`n)^\s+")
        Clipboard := RTrim(Output, " `t`r`n")
    }
}

SelectAll:
    Gui +LastFound
    ControlGetFocus Focus
    If (Focus == "Edit1") {
        Send ^A
        Return
    }

    ControlFocus, SysListView321
    LV_Modify(0, "Select")
Return

RunP:
Row := LV_GetNext("F")
LV_GetText(Text, Row, 3)
if (Text = "打开路径")
{
	LV_GetText(LPath, Row, 2)
	Run % LPath
}
else if (Text = "设置IP")
{
	Run "%A_AhkPath%" "%A_ScriptDir%\网络连接IP设置.ahk"
}
else if (Text = "网络连接")
{
	Run ::{21EC2020-3AEA-1069-A2DD-08002B30309D}\::{7007ACC7-3202-11D1-AAD2-00805FC1270E}
}
else if (Text = "systeminfo")
	run cmd /k systeminfo && pause
else if (Text = "msinfo32")
	run msinfo32.exe
else if (Text = "ipconfig")
	run cmd /k ipconfig /all
else if (Text = "打开共享")
  run, % "\\" A_ComputerName
else if (Text = "打印机")
  run, control printers
return

LV_InsertGroup(hLV, GroupID, Header, Index := -1) {
    Static iGroupId := (A_PtrSize == 8) ? 36 : 24
    NumPut(VarSetCapacity(LVGROUP, 56, 0), LVGROUP, 0)
    NumPut(0x15, LVGROUP, 4, "UInt") ; mask: LVGF_HEADER|LVGF_STATE|LVGF_GROUPID
    NumPut((A_IsUnicode) ? &Header : UTF16(Header, _), LVGROUP, 8, "Ptr") ; pszHeader
    NumPut(GroupID, LVGROUP, iGroupId, "Int") ; iGroupId
    NumPut(0x8, LVGROUP, iGroupId + 8, "Int") ; state: LVGS_COLLAPSIBLE
    SendMessage 0x1091, %Index%, % &LVGROUP,, ahk_id %hLV% ; LVM_INSERTGROUP
    Return ErrorLevel
}

LV_SetGroup(hLV, Row, GroupID) {
    Static iGroupId := (A_PtrSize == 8) ? 52 : 40
    VarSetCapacity(LVITEM, 58, 0)
    NumPut(0x100, LVITEM, 0, "UInt")  ; mask: LVIF_GROUPID
    NumPut(Row - 1, LVITEM, 4, "Int") ; iItem
    NumPut(GroupID, LVITEM, iGroupId, "Int")
    SendMessage 0x1006, 0, &LVITEM,, ahk_id %HLV% ; LVM_SETITEMA
    Return ErrorLevel
}

UTF16(String, ByRef Var) {
    VarSetCapacity(Var, StrPut(String, "UTF-16") * 2, 0)
    StrPut(String, &Var, "UTF-16")
    Return &Var
}

OnWM_KEYDOWN(wParam, lParam, msg, hWnd) {
    CtrlP := GetKeyState("Ctrl", "P")

    If (wParam == 65 && CtrlP) {
        GoSub SelectAll
        Return False
    }

    If (wParam == 67 && CtrlP) {
        Copy(1)
        Return False    
    }
}

GuiSize:
    ;AutoXYWH("w*", "Static2")
    AutoXYWH("wh", hLV)
    AutoXYWH("wy*", hTV)
    AutoXYWH("y" , hEdtSearch)
    AutoXYWH("y" , hPicSearch)
    WinSet Redraw,, ahk_id %hPicSearch%
Return

GuiEscape:
GuiClose:
    ExitApp

MSFT_PhysicalDisk()
{
	static DiskType := []
	static MediaType := { 0: "Unspecified", 3: "HDD", 4: "SDD", 5: "SCM" }
	try {
		for objItem in ComObjGet("winmgmts:\root\Microsoft\Windows\Storage").ExecQuery("SELECT * FROM MSFT_PhysicalDisk") {
			DiskType[A_Index, "FriendlyName"] := objItem.FriendlyName
			DiskType[A_Index, "MediaType"]    := MediaType[objItem.MediaType]
      ;msgbox % objItem.FriendlyName
		}
		return DiskType
	}
	return ""
}

networkConfig:
for objItem in ComObjGet("winmgmts:\\.\root\CIMV2").ExecQuery("SELECT * FROM Win32_NetworkAdapterConfiguration WHERE IPEnabled = True")
{
    if instr(objItem.IPAddress[0], A_IPAddress1)
    {
        MsgBox, % "Description:`t" objItem.Description[0] "`n"
                . "IPAddress:`t`t" objItem.IPAddress[0] "`n"
                . "IPSubnet:`t`t" objItem.IPSubnet[0] "`n"
                . "DefaultIPGateway:`t" objItem.DefaultIPGateway[0] "`n"
                . "DNS-Server:`t" objItem.DNSServerSearchOrder[0] ", " objItem.DNSServerSearchOrder[1] "`n"
                . "MACAddress:`t" objItem.MACAddress "`n"
                . "DHCPEnabled:`t" (objItem.DHCPEnabled[0] ? "No" : "Yes") "`n"

    }
}
return

class Computer
{
    ; ***** FUNCTIONS *****
    ;；1.获取CPU序列号函数
    ;方法一
    ;~ GetCpuID()
    ;~ {
    ;~ objSWbemObject:=ComObjGet("winmgmts:Win32_Processor.DeviceID='cpu0'")
    ;~ 序列号:=objSWbemObject.ProcessorId
    ;~ return,%序列号%
    ;~ }
    GetCpuID()
    {
        Version := computer.StdoutToVar_CreateProcess("wmic cpu get Processorid")
        if RegExMatch(Version, "iO)([\w `t]+)[`r`n `t]+([^`r`n]+)", match)
        {
            m_First := match.Value(1)
            m_Second := match.Value(2)
            return % m_Second
        }
    }
    ;;2.获取网卡硬件地址
    ;~ ;方法一
    ;~ GetMacAddress()
    ;~ {
    ;~ NetworkConfiguration:=ComObjGet("Winmgmts:").InstancesOf("Win32_NetworkAdapterConfiguration")
    ;~ for mo in NetworkConfiguration
    ;~ {
    ;~ if(mo.IPEnabled <> 0)
    ;~ return mo.MacAddress
    ;~ }
    ;~ }
    ;方法三
        GetMacAddress()
    {
        NetworkConfiguration := computer.StdoutToVar_CreateProcess("getmac")
        RegExMatch(NetworkConfiguration, ".*?([0-9A-Z].{16})(?!\w\\Device)", mac)
        return %mac1%
    }
    ;获取系统版本信息
    GetOSVersionInfo()
    {
        static Ver
        if !Ver
        {
            VarSetCapacity(OSVer, 284, 0)
            NumPut(284, OSVer, 0, "UInt")
            if !DllCall("GetVersionExW", "Ptr", &OSVer)
                return 0 ; GetSysErrorText(A_LastError)
            Ver := Object()
            Ver.MajorVersion      := NumGet(OSVer, 4, "UInt")
            Ver.MinorVersion      := NumGet(OSVer, 8, "UInt")
            Ver.BuildNumber       := NumGet(OSVer, 12, "UInt")
            Ver.PlatformId        := NumGet(OSVer, 16, "UInt")
            Ver.ServicePackString := StrGet(&OSVer+20, 128, "UTF-16")
            Ver.ServicePackMajor  := NumGet(OSVer, 276, "UShort")
            Ver.ServicePackMinor  := NumGet(OSVer, 278, "UShort")
            Ver.SuiteMask         := NumGet(OSVer, 280, "UShort")
            Ver.ProductType       := NumGet(OSVer, 282, "UChar")
            Ver.EasyVersion       := Ver.MajorVersion . "." . Ver.MinorVersion . "." . Ver.BuildNumber
        }
        return Ver
    }
    ;获取内存物理状态
    GlobalMemoryStatusEx()
    {
        static MEMORYSTATUSEX, init := VarSetCapacity(MEMORYSTATUSEX, 64, 0) && NumPut(64, MEMORYSTATUSEX, "UInt")
        if (DllCall("Kernel32.dll\GlobalMemoryStatusEx", "Ptr", &MEMORYSTATUSEX))
        {
            return { 2 : NumGet(MEMORYSTATUSEX, 8, "UInt64")
                , 3 : NumGet(MEMORYSTATUSEX, 16, "UInt64")
                , 4 : NumGet(MEMORYSTATUSEX, 24, "UInt64")
                , 5 : NumGet(MEMORYSTATUSEX, 32, "UInt64") }
        }
    }
    ; Im Original gilt "CP0"; zu CharSet CP850/CP858 vgl.: https://goo.gl/Y8xUYu , http://goo.gl/cMtc6i , https://goo.gl/ssCplI , https://goo.gl/s2P1jK
    StdoutToVar_CreateProcess(sCmd, sEncoding:="CP858", sDir:="", ByRef nExitCode:=0) 
    {
        DllCall( "CreatePipe",           PtrP,hStdOutRd, PtrP,hStdOutWr, Ptr,0, UInt,0 )
        DllCall( "SetHandleInformation", Ptr,hStdOutWr, UInt,1, UInt,1                 )
        VarSetCapacity( pi, (A_PtrSize == 4) ? 16 : 24,  0 )
        siSz := VarSetCapacity( si, (A_PtrSize == 4) ? 68 : 104, 0 )
        NumPut( siSz,      si,  0,                          "UInt" )
        NumPut( 0x100,     si,  (A_PtrSize == 4) ? 44 : 60, "UInt" )
        NumPut( hStdInRd,  si,  (A_PtrSize == 4) ? 56 : 80, "Ptr"  )
        NumPut( hStdOutWr, si,  (A_PtrSize == 4) ? 60 : 88, "Ptr"  )
        NumPut( hStdOutWr, si,  (A_PtrSize == 4) ? 64 : 96, "Ptr"  )
        if ( !DllCall( "CreateProcess", Ptr,0, Ptr,&sCmd, Ptr,0, Ptr,0, Int,True, UInt,0x08000000
            , Ptr,0, Ptr,sDir?&sDir:0, Ptr,&si, Ptr,&pi ) )
            return ""
            , DllCall( "CloseHandle", Ptr,hStdOutWr )
            , DllCall( "CloseHandle", Ptr,hStdOutRd )
        DllCall( "CloseHandle", Ptr,hStdOutWr ) ; The write pipe must be closed before Reading the stdout.
        VarSetCapacity(sTemp, 4095)
        while ( DllCall( "ReadFile", Ptr,hStdOutRd, Ptr,&sTemp, UInt,4095, PtrP,nSize, Ptr,0 ) )
        sOutput .= StrGet(&sTemp, nSize, sEncoding)
        DllCall( "GetExitCodeProcess", Ptr,NumGet(pi,0), UIntP,nExitCode )
        DllCall( "CloseHandle",        Ptr,NumGet(pi,0)                  )
        DllCall( "CloseHandle",        Ptr,NumGet(pi,A_PtrSize)          )
        DllCall( "CloseHandle",        Ptr,hStdOutRd                     )
        return sOutput
    }
}

CF_DriveGetCapacity(uPath)
{
  DriveGet, OutputVar, Capacity, % uPath "\"
  return Floor(OutputVar / 1024)
}

CF_DriveGetFileSystem(uPath)
{
  DriveGet, OutputVar, FileSystem, % uPath "\"
  return OutputVar
}

GetManufacturerName(manufacturerBytes) {
    if (manufacturerBytes.MaxIndex() < 2)
        return ""
    byte1 := manufacturerBytes[1]
    byte2 := manufacturerBytes[2]
    letter1 := Chr(((byte1 >> 2) & 0x1F) + 65)
    letter2 := Chr((((byte1 & 0x03) << 3) | ((byte2 >> 5) & 0x07)) + 65)
    letter3 := Chr((byte2 & 0x1F) + 65)
    return letter1 . letter2 . letter3
}

EDIDBytesToString(bytes) {
    str := ""
    for index, byte in bytes {
        if (byte = 0)
            break
        if (byte >= 32 && byte <= 126)
            str .= Chr(byte)
    }
    return str
}

ScreenResolution_Get(Disp:=0) {        ; v0.90 By SKAN on D36I/D36M @ tiny.cc/screenresolution
  Local DM, N:=VarSetCapacity(DM,220,0) 
  Return DllCall("EnumDisplaySettingsW", (Disp=0 ? "Ptr" : "WStr"),Disp, "Int",-1, "Ptr",&DM)=0 ? ""
     : Format("{:}x{:}@{:}Hz({:}-bit)", NumGet(DM,172,"UInt"),NumGet(DM,176,"UInt"),NumGet(DM,184,"UInt"), NumGet(DM,168,"UInt")) 
}

ScreenResolution_List(Disp:=0) {       ; v0.90 By SKAN on D36I/D36M @ tiny.cc/screenresolution
  Local DM, N:=VarSetCapacity(DM,220,0), L:="", DL:=","
  While DllCall("EnumDisplaySettingsW", (Disp=0 ? "Ptr" : "WStr"),Disp, "Int",A_Index-1, "Ptr",&DM)
    If ( NumGet(DM,168,"UInt")=32 && NumGet(DM,184,"UInt")>59)
      L.=Format("{:}x{:}@{:}" . DL, NumGet(DM,172,"UInt"),NumGet(DM,176,"UInt"),NumGet(DM,184,"UInt")) 
  Return RTrim(L,DL) 
}