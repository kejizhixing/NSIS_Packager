!ifndef FONTFUNC_INCLUDED
!define FONTFUNC_INCLUDED

!include Util.nsh

!macro _InstallFontFile_Call _szFontName
	!verbose push
	!verbose 3
	Push `${_szFontName}`
	${CallArtificialFunction} _InstallFontFile
	!verbose pop
!macroend

!macro _InstallFontFile
	Exch $R0
	Push $R1
	Push $R2
	System::Call `gdi32::AddFontResourceW(wR0)i.R2`
	StrCmp $R2 0 lb_install_font_end
	System::Call `gdi32::GetFontResourceInfoW(wR0,*i${NSIS_MAX_STRLEN},w.R1,i1)i.R2`
	StrCmp $R2 0 lb_install_font_end
	WriteRegStr HKLM "SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" "$R1 (TrueType)" "$R0"
	SendMessage ${HWND_BROADCAST} ${WM_FONTCHANGE} 0 0
	lb_install_font_end:
	Pop $R2
	Pop $R1
	Pop $R0
!macroend

!define InstallFontFile    `!insertmacro _InstallFontFile_Call`
!define un.InstallFontFile `!insertmacro _InstallFontFile_Call`

!macro _RemoveFontFile_Call _szFontName
	!verbose push
	!verbose 3
	Push `${_szFontName}`
	${CallArtificialFunction} _RemoveFontFile
	!verbose pop
!macroend

!macro _RemoveFontFile
	Exch $R0
	Push $R1
	Push $R2
	System::Call `gdi32::GetFontResourceInfoW(wR0,*i${NSIS_MAX_STRLEN},w.R1,i1)i.R2`
	StrCmp $R2 0 lb_remove_font_end
	System::Call `gdi32::RemoveFontResourceW(wR0)i.R2`
	StrCmp $R2 0 lb_remove_font_end
	DeleteRegValue HKLM "SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" "$R1 (TrueType)"
	SendMessage ${HWND_BROADCAST} ${WM_FONTCHANGE} 0 0
	lb_remove_font_end:
	Pop $R2
	Pop $R1
	Pop $R0
!macroend

!define RemoveFontFile    `!insertmacro _RemoveFontFile_Call`
!define un.RemoveFontFile `!insertmacro _RemoveFontFile_Call`

!endif