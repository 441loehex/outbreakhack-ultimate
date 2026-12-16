Unicode true
RequestExecutionLevel user
Name "OUTBREAKHACK ULTIMATE 0.1.0-alpha.5"
OutFile "..\dist\OutbreakSetup.exe"
InstallDir "$LOCALAPPDATA\Programs\OutbreakhackUltimate"
SetCompressor zlib
!define AppKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\OutbreakhackUltimate"
Page components
Page instfiles
UninstPage uninstConfirm
UninstPage instfiles

!macro CheckRunning
  IfFileExists "$INSTDIR\Outbreak.exe" 0 ready
  ClearErrors
  FileOpen $0 "$INSTDIR\Outbreak.exe" a
  IfErrors locked
  FileClose $0
  Goto ready
  locked:
  MessageBox MB_OK "Close OUTBREAKHACK ULTIMATE before continuing." /SD IDOK
  Abort
  ready:
!macroend

Section "Game (offline)" SEC_GAME
  SectionIn RO
  !insertmacro CheckRunning
  SetOutPath "$INSTDIR"
  File "..\dist\Outbreak.exe"
  File "..\dist\Outbreak.pck"
  File "..\THIRD_PARTY_NOTICES.md"
  SetOutPath "$INSTDIR\dialogue"
  SetCompress off
  File "..\dist\dialogue\*"
  SetCompress auto
  SetOutPath "$INSTDIR"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\OUTBREAKHACK ULTIMATE.lnk" "$INSTDIR\Outbreak.exe"
  WriteRegStr HKCU "${AppKey}" "DisplayName" "OUTBREAKHACK ULTIMATE"
  WriteRegStr HKCU "${AppKey}" "DisplayVersion" "0.1.0-alpha.5"
  WriteRegStr HKCU "${AppKey}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
SectionEnd
Section /o "Desktop shortcut"
  CreateShortcut "$DESKTOP\OUTBREAKHACK ULTIMATE.lnk" "$INSTDIR\Outbreak.exe"
SectionEnd
Section "Uninstall"
  !insertmacro CheckRunning
  Delete "$INSTDIR\Outbreak.exe"
  Delete "$INSTDIR\Outbreak.pck"
  Delete "$INSTDIR\THIRD_PARTY_NOTICES.md"
  Delete "$INSTDIR\dialogue\model.gguf"
  Delete "$INSTDIR\dialogue\llama-server.exe"
  Delete "$INSTDIR\dialogue\*.dll"
  Delete "$INSTDIR\dialogue\*license*"
  RMDir "$INSTDIR\dialogue"
  Delete "$INSTDIR\Uninstall.exe"
  Delete "$SMPROGRAMS\OUTBREAKHACK ULTIMATE.lnk"
  Delete "$DESKTOP\OUTBREAKHACK ULTIMATE.lnk"
  DeleteRegKey HKCU "${AppKey}"
  RMDir "$INSTDIR"
SectionEnd
