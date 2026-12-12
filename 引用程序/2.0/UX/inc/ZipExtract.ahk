; Extract Zip to Dir, overwriting if files exist.
ZipExtract(Zip, Dir) {
    ; DirCopy should work unless ZIP folder support has been disabled.
    ; Expand-Archive should work on Windows 10 and later (unless PowerShell is disabled?).
    try
        DirCopy Zip, Dir, true
    catch
        if RunWait('powershell -Command "Expand-Archive -Force -LiteralPath `'' Zip '`' -DestinationPath `'' Dir '`'"',, 'Hide') != 0
            throw
}
