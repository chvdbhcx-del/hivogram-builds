; Hivogram Desktop installer (NSIS 3). Per-user, no admin rights, like Telegram Desktop's own setup:
; installs to %APPDATA%\Hivogram Desktop, accounts (tdata) live next to the exe and are kept on uninstall.
; Silent (/S) = in-app update: closes the running copy, installs, starts the new one.
; makensis -DVERSION=7.4.7 -DSRCDIR=<folder with HivogramDesktop.exe> -DOUTFILE=<setup.exe> installer.nsi
Unicode true
ManifestDPIAware true
SetCompressor /SOLID lzma
RequestExecutionLevel user

!include "MUI2.nsh"
!include "LogicLib.nsh"

!define APPNAME "Hivogram Desktop"
!define EXE "HivogramDesktop.exe"
!define UNINSTKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\HivogramDesktop"

Name "${APPNAME}"
OutFile "${OUTFILE}"
InstallDir "$APPDATA\${APPNAME}"
InstallDirRegKey HKCU "${UNINSTKEY}" "InstallLocation"
BrandingText "${APPNAME} ${VERSION}"

VIProductVersion "${VERSION}.0"
VIAddVersionKey /LANG=0 "ProductName" "${APPNAME}"
VIAddVersionKey /LANG=0 "CompanyName" "Hivogram"
VIAddVersionKey /LANG=0 "FileDescription" "${APPNAME} Setup"
VIAddVersionKey /LANG=0 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=0 "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=0 "LegalCopyright" "GPLv3"

!define MUI_ICON "hivogram.ico"
!define MUI_UNICON "hivogram.ico"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXE}"

!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "Russian"
!insertmacro MUI_LANGUAGE "English"


Var Tries
Var Log
Var Killed

; Notes for the next "update does not install" report: <install dir>\hivogram_update\install.log
Function LogLine
  Exch $0
  CreateDirectory "$INSTDIR\hivogram_update"
  FileOpen $Log "$INSTDIR\hivogram_update\install.log" a
  ${If} $Log != ""
    FileSeek $Log 0 END
    FileWrite $Log "${VERSION}: $0$\r$\n"
    FileClose $Log
  ${EndIf}
  Pop $0
FunctionEnd
!macro Log text
  Push "${text}"
  Call LogLine
!macroend

; Old setups gave a killed copy 0.5 s to go away and then wrote the exe. A copy with many accounts
; takes longer to exit, the exe was still locked, the silent update skipped the file without a word
; and started the old build again. Now: wait until the old exe can really be deleted (up to 60 s),
; else move it aside (Windows lets a running exe be renamed) and write the new one in its place.
Function RemoveOldExe
  Delete "$INSTDIR\${EXE}.old"
  StrCpy $Tries 0
  StrCpy $Killed 0
  ${DoWhile} ${FileExists} "$INSTDIR\${EXE}"
    nsExec::Exec 'taskkill /IM ${EXE} /F'
    Pop $0
    ; taskkill gives 0 when it found and killed a running copy.
    ${If} $0 == 0
      StrCpy $Killed 1
    ${EndIf}
    ClearErrors
    Delete "$INSTDIR\${EXE}"
    ${IfNot} ${FileExists} "$INSTDIR\${EXE}"
      ${Break}
    ${EndIf}
    IntOp $Tries $Tries + 1
    ${If} $Tries >= 120
      ${Break}
    ${EndIf}
    Sleep 500
  ${Loop}
  ${If} ${FileExists} "$INSTDIR\${EXE}"
    !insertmacro Log "old exe still locked after 60 s, moving it aside"
    Rename "$INSTDIR\${EXE}" "$INSTDIR\${EXE}.old"
  ${ElseIf} $Tries > 0
    !insertmacro Log "old exe went away after $Tries tries"
  ${EndIf}
  ; Telegram Desktop writes tdata\opengl_crash_check before it probes the GPU and removes it right
  ; after; a file left behind means "the app died inside the video driver", and the next start
  ; shows "There may be a problem with your graphics drivers and OpenGL... OpenGL has been
  ; disabled". The kill above can land in such a probe while the copy is shutting down, so after
  ; every update the person got that box although the driver is fine. The copy died because we
  ; killed it, not because of the driver: drop the file.
  ${If} $Killed == 1
  ${AndIf} ${FileExists} "$INSTDIR\tdata\opengl_crash_check"
    Delete "$INSTDIR\tdata\opengl_crash_check"
    !insertmacro Log "killed copy left an OpenGL check file, removed it"
  ${EndIf}
FunctionEnd

Section "Install"
  SetOutPath "$INSTDIR"
  ${Do}
    Call RemoveOldExe
    ${IfNot} ${FileExists} "$INSTDIR\${EXE}"
      ${Break}
    ${EndIf}
    !insertmacro Log "cannot replace $INSTDIR\${EXE}"
    ${If} ${Silent}
      ; Keep the person working on the old build; the in-app box offers the update again.
      ExecShell "open" "$INSTDIR\${EXE}"
      Abort
    ${EndIf}
    ${If} ${Cmd} `MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "Hivogram Desktop всё ещё запущен и не даёт заменить файл.$\r$\nЗакройте его (значок в трее → Выйти) и нажмите «Повтор».$\r$\n$\r$\nHivogram Desktop is still running. Quit it from the tray and press Retry." IDCANCEL`
      Abort
    ${EndIf}
  ${Loop}
  ClearErrors
  File "${SRCDIR}\${EXE}"
  ${If} ${Errors}
  ${OrIfNot} ${FileExists} "$INSTDIR\${EXE}"
    !insertmacro Log "writing the new exe failed"
    ${If} ${FileExists} "$INSTDIR\${EXE}.old"
      Rename "$INSTDIR\${EXE}.old" "$INSTDIR\${EXE}"
    ${EndIf}
    ${IfNot} ${Silent}
      MessageBox MB_OK|MB_ICONSTOP "Не удалось записать $INSTDIR\${EXE}.$\r$\nCould not write $INSTDIR\${EXE}." /SD IDOK
    ${EndIf}
    ExecShell "open" "$INSTDIR\${EXE}"
    Abort
  ${EndIf}
  !insertmacro Log "installed"
  ; WireGuard and the VPN pool (alltginone net/). A copy still in use is moved aside like the exe.
  Delete "$INSTDIR\hivogram_net.dll.old"
  Delete "$INSTDIR\hivogram_net.dll"
  ${If} ${FileExists} "$INSTDIR\hivogram_net.dll"
    Rename "$INSTDIR\hivogram_net.dll" "$INSTDIR\hivogram_net.dll.old"
  ${EndIf}
  SetOverwrite try
  File /nonfatal "${SRCDIR}\hivogram_net.dll"
  SetOverwrite on
  File /oname=LICENSE.txt "${SRCDIR}\LICENSE.txt"
  WriteUninstaller "$INSTDIR\Uninstall.exe"

  CreateShortcut "$SMPROGRAMS\${APPNAME}.lnk" "$INSTDIR\${EXE}"
  CreateShortcut "$DESKTOP\${APPNAME}.lnk" "$INSTDIR\${EXE}"

  WriteRegStr HKCU "${UNINSTKEY}" "DisplayName" "${APPNAME}"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTKEY}" "Publisher" "Hivogram"
  WriteRegStr HKCU "${UNINSTKEY}" "DisplayIcon" "$INSTDIR\${EXE}"
  WriteRegStr HKCU "${UNINSTKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTKEY}" "NoRepair" 1

  ; A silent run (/S) is the in-app update: open the new version when done.
  IfSilent 0 +2
    ExecShell "open" "$INSTDIR\${EXE}"
SectionEnd

Section "Uninstall"
  nsExec::Exec 'taskkill /IM ${EXE} /F'
  Sleep 500
  Delete "$INSTDIR\${EXE}"
  Delete "$INSTDIR\${EXE}.old"
  Delete "$INSTDIR\hivogram_net.dll"
  Delete "$INSTDIR\hivogram_net.dll.old"
  Delete "$INSTDIR\LICENSE.txt"
  Delete "$INSTDIR\Uninstall.exe"
  Delete "$SMPROGRAMS\${APPNAME}.lnk"
  Delete "$DESKTOP\${APPNAME}.lnk"
  ; Accounts (tdata) stay, so a reinstall keeps every login.
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${UNINSTKEY}"
SectionEnd
