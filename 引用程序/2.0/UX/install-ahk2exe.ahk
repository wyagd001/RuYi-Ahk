; Run this script to launch or download and install Ahk2Exe into A_ScriptDir '\..\Compiler'.
#requires AutoHotkey v2.0

#include install.ahk
#include inc\GetGitHubReleaseAssetURL.ahk
#include inc\ZipExtract.ahk

#SingleInstance Force
InstallAhk2Exe

InstallAhk2Exe() {
    inst := Installation()
    inst.ResolveInstallDir()  ; This sets inst.InstallDir and inst.UserInstall
    
    finalPath := inst.InstallDir '\Compiler\Ahk2Exe.exe'
    if FileExist(finalPath) {
        ShellRun finalPath
        ExitApp
    }
    
    if !A_Args.Length {
        (inst.UserInstall) || SetTimer(() => (
            WinExist('ahk_class #32770 ahk_pid ' ProcessExist()) &&
            SendMessage(0x160C,, true, 'Button1') ; BCM_SETSHIELD := 0x160C
        ), -25)
        if MsgBox("Ahk2Exe is not installed, but we can download and install it for you.", "AutoHotkey", 'OkCancel') = 'Cancel'
            ExitApp
        if !A_IsAdmin && !inst.UserInstall {
            Run Format('*RunAs "{1}" /restart /script "{2}" /Y', A_AhkPath, A_ScriptFullPath)
            ExitApp
        }
    }
    
    tempDir := A_ScriptDir '\.staging' ; Avoid A_Temp for security reasons
    DirCreate tempDir
    SetWorkingDir tempDir
    deleteTempDir() {
        SetWorkingDir A_ScriptDir
        try FileDelete tempDir '\Ahk2Exe.zip'
        try DirDelete tempDir '\Compiler', true
        try DirDelete tempDir
    }
    abort(message) {
        deleteTempDir()
        MsgBox message,, "Iconx"
        ExitApp
    }
    
    TrayTip "Downloading Ahk2Exe", "AutoHotkey"
    try
        Download GetGitHubReleaseAssetURL('AutoHotkey/Ahk2Exe'), 'Ahk2Exe.zip'
    catch as e
        abort "Failed to download latest Ahk2Exe release from GitHub.`n`nError: " e.Message
    
    TrayTip "Installing Ahk2Exe", "AutoHotkey"
    try
        ZipExtract 'Ahk2Exe.zip', 'Compiler'
    catch {
        MsgBox FileExist('Ahk2Exe.zip') ? "
        (
        Automatic installation of Ahk2Exe requires one of the following:
            - Windows compressed folder support enabled.
            - PowerShell 5.0 or later installed and enabled.
        
        We tried both and both failed.
        )" : "Ahk2Exe.zip went missing before it could be extracted.",, "Iconx"
    } else {
        inst.AddCompiler(tempDir '\Compiler')
        inst.Apply()        
    }
    
    deleteTempDir()
    
    if FileExist(finalPath)
        ShellRun finalPath
}
