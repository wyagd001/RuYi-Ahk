;|3.0|2026.09.28|1745
CF_RegWrite("00000000","REG_BINARY", "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer", "Link")
RefreshExplorer()
return

RefreshExplorer()
{ ; by teadrinker on D437 @ tiny.cc/refreshexplorer
	local Windows := ComObjCreate("Shell.Application").Windows
	Windows.Item(ComObject(0x13, 8)).Refresh()
	for Window in Windows
		if (Window.Name != "Internet Explorer")
			Window.Refresh()
}
return