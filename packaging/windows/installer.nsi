; Run makensis -NOCD from the project root after staging the portable payload.
Unicode true
RequestExecutionLevel user
ManifestDPIAware true
SetCompressor /SOLID zlib
!include MUI2.nsh
!include x64.nsh
!include FileFunc.nsh
!include WordFunc.nsh
!include Sections.nsh
!ifdef TEST_INSTANCE
  !define GAME "PC66 Verification"
  !define ARP "Software\Microsoft\Windows\CurrentVersion\Uninstall\PC66Verification"
  InstallDir "$EXEDIR\Lifecycle-test"
!else
  InstallDir "$LOCALAPPDATA\Programs\Punchcard66"
  !define GAME "PUNCHCARD '66"
!define ARP "Software\Microsoft\Windows\CurrentVersion\Uninstall\Punchcard66"
!endif
!define PROGRAM "punchcard66.exe"
!ifndef VERSION
  !define VERSION "1.2.0"
!endif
!ifndef OUTPUT
  !define OUTPUT "dist\PUNCHCARD-66-Setup-x86_64.exe"
!endif
!ifndef PAYLOAD
  !define PAYLOAD "build\win-stage\Punchcard66"
!endif
Name "${GAME}"
OutFile "${OUTPUT}"
BrandingText "${GAME}    /    ${VERSION}    /    x64"
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${GAME}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "FileDescription" "${GAME} Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "Copyright (c) 2026 Alex (aljoni), to the extent of rights held."
ShowInstDetails nevershow
ShowUninstDetails nevershow
!define MUI_ICON "build\Punchcard.ico"
!define MUI_UNICON "build\Punchcard.ico"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "build\header.bmp"
!define MUI_HEADERIMAGE_UNBITMAP "build\header.bmp"
!define MUI_WELCOMEFINISHPAGE_BITMAP "build\welcome.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "build\welcome.bmp"
!define MUI_BGCOLOR "FFF6D9"
!define MUI_TEXTCOLOR "102331"
!define MUI_INSTFILESPAGE_COLORS "B4FFE2 102331"
!define MUI_ABORTWARNING
!define MUI_UNABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Welcome to ${GAME} Setup"
!define MUI_WELCOMEPAGE_TEXT "Let's bring your mainframe online.$\r$\n$\r$\nThis wizard will install ${GAME} for your Windows account. Everything you need to play is included.$\r$\n$\r$\nClose the game before continuing. Your progress and best times will be kept."
!insertmacro MUI_PAGE_WELCOME
!define MUI_PAGE_HEADER_TEXT "Choose Shortcuts"
!define MUI_PAGE_HEADER_SUBTEXT "Setup adds a Start menu shortcut. You can also add one to your desktop."
!define MUI_COMPONENTSPAGE_TEXT_TOP "Select the items to install, then click Next."
!insertmacro MUI_PAGE_COMPONENTS
!define MUI_PAGE_HEADER_TEXT "Choose Install Location"
!define MUI_PAGE_HEADER_SUBTEXT "Select where ${GAME} will be installed."
!define MUI_DIRECTORYPAGE_TEXT_TOP "Use the suggested folder or click Browse to choose an empty folder you can write to. For updates, keep the current location."
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE DirectoryLeave
!insertmacro MUI_PAGE_DIRECTORY
!define MUI_PAGE_HEADER_TEXT "Installing ${GAME}"
!define MUI_PAGE_HEADER_SUBTEXT "Loading the card deck..."
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_TITLE "Installation Complete"
!define MUI_FINISHPAGE_TEXT "System online. Your mainframe is ready!$\r$\n$\r$\nOpen ${GAME} from the Start menu. Press Enter to begin, use the arrow keys to move and hold Space to jump."
!define MUI_FINISHPAGE_RUN "$INSTDIR\${PROGRAM}"
!define MUI_FINISHPAGE_RUN_TEXT "Launch ${GAME}"
!insertmacro MUI_PAGE_FINISH
!define MUI_UNCONFIRMPAGE_TEXT_TOP "Setup will remove ${GAME} and its shortcuts. Your saved progress and best times will stay on this computer."
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!define MUI_FINISHPAGE_TEXT "The game has been removed. Your progress and best times are still available if you reinstall it."
!insertmacro MUI_UNPAGE_FINISH
!insertmacro MUI_LANGUAGE "English"

Var Previous
Var HadDesktop
Var Problem

; Validate again at install time since silent installs skip all page callbacks.
Function Validate
  StrCpy $Problem ""
  ${If} $Previous != ""
    ${If} $Previous != $INSTDIR
      StrCpy $Problem "To update the game, choose $Previous. To move it, uninstall the current copy first. Your saves will be kept."
    ${EndIf}
    Return
  ${EndIf}
  FindFirst $0 $1 "$INSTDIR\*.*"
  loop:
  StrCmp $1 "" done
  StrCmp $1 "." next
  StrCmp $1 ".." next
  StrCpy $Problem "This folder already contains files. Click Browse and select an empty folder for the game."
  Goto done
  next:
  FindNext $0 $1
  Goto loop
  done:
  FindClose $0
FunctionEnd

Function DirectoryLeave
  Call Validate
  ${If} $Problem != ""
    MessageBox MB_ICONEXCLAMATION|MB_OK "$Problem"
    Abort
  ${EndIf}
FunctionEnd

Section "Game (required)" SecGame
  SectionIn RO
  Call Validate
  ${If} $Problem != ""
    Goto failed
  ${EndIf}
  StrCpy $Problem "Setup could not write the game files. Close the game and choose a folder you can write to, then try again."
  ClearErrors
  SetOutPath "$INSTDIR"
  IfErrors failed
  SetOverwrite on
  File /r "${PAYLOAD}\*"
  IfErrors failed
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  IfErrors failed
  StrCpy $Problem "Setup could not create the Start menu shortcut. Check your Windows account permissions and try again."
  CreateShortcut "$SMPROGRAMS\${GAME}.lnk" "$INSTDIR\${PROGRAM}" "" "$INSTDIR\${PROGRAM}"
  IfErrors failed
  StrCpy $Problem "Setup could not register the game in Installed Apps. Check your Windows account permissions and try again."
  WriteRegStr HKCU "${ARP}" "DisplayName" "${GAME}"
  WriteRegStr HKCU "${ARP}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${ARP}" "DisplayIcon" "$INSTDIR\${PROGRAM},0"
  WriteRegStr HKCU "${ARP}" "Publisher" "PUNCHCARD '66 Project"
  WriteRegStr HKCU "${ARP}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${ARP}" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  WriteRegStr HKCU "${ARP}" "QuietUninstallString" '$\"$INSTDIR\Uninstall.exe$\" /S'
  WriteRegDWORD HKCU "${ARP}" "NoModify" 1
  WriteRegDWORD HKCU "${ARP}" "NoRepair" 1
  IfErrors failed
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  WriteRegDWORD HKCU "${ARP}" "EstimatedSize" $0
  ${If} $HadDesktop == 1
    Delete "$DESKTOP\${GAME}.lnk"
  ${EndIf}
  WriteRegDWORD HKCU "${ARP}" "DesktopShortcut" 0
  Goto complete
  failed:
  MessageBox MB_ICONSTOP|MB_OK "$Problem" /SD IDOK
  SetErrorLevel 2
  Abort
  complete:
SectionEnd

Section /o "Desktop shortcut" SecDesktop
  ClearErrors
  CreateShortcut "$DESKTOP\${GAME}.lnk" "$INSTDIR\${PROGRAM}" "" "$INSTDIR\${PROGRAM}"
  ${If} ${Errors}
    MessageBox MB_ICONSTOP|MB_OK "The game is installed, but Windows could not create the desktop shortcut. Open the game from the Start menu." /SD IDOK
    SetErrorLevel 3
    Abort
  ${EndIf}
  WriteRegDWORD HKCU "${ARP}" "DesktopShortcut" 1
SectionEnd
!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecGame} "Install the game, its required libraries, licence notices and a Start menu shortcut."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesktop} "Add a shortcut for opening the game from your desktop."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP|MB_OK "This edition needs 64-bit Windows. Please use a computer that supports x64 applications." /SD IDOK
    SetErrorLevel 4
    Abort
  ${EndIf}
  SetRegView 64
  SetShellVarContext current
  ReadRegStr $Previous HKCU "${ARP}" "InstallLocation"
  ReadRegDWORD $HadDesktop HKCU "${ARP}" "DesktopShortcut"
  ${If} $Previous != ""
    ReadRegStr $0 HKCU "${ARP}" "DisplayVersion"
    ${VersionCompare} "$0" "${VERSION}" $1
    ${If} $1 == 1
      MessageBox MB_ICONSTOP|MB_OK "A newer version is already installed. Use the current version or download a newer installer." /SD IDOK
      SetErrorLevel 5
      Abort
    ${EndIf}
    StrCpy $INSTDIR "$Previous"
  ${EndIf}
  ${GetParameters} $0
  ClearErrors
  ${GetOptions} "$0" "/DESKTOP=" $1
  ${If} ${Errors}
    StrCpy $1 $HadDesktop
  ${EndIf}
  ${If} $1 == 1
    !insertmacro SelectSection ${SecDesktop}
  ${EndIf}
FunctionEnd

Section "Uninstall"
  SetRegView 64
  SetShellVarContext current
  ReadRegStr $0 HKCU "${ARP}" "InstallLocation"
  ${If} $0 != $INSTDIR
    MessageBox MB_ICONSTOP|MB_OK "This copy does not match the installed game. Open Installed Apps to remove the current copy." /SD IDOK
    SetErrorLevel 6
    Abort
  ${EndIf}
  ClearErrors
  Delete "$INSTDIR\${PROGRAM}"
  IfErrors blocked
  ; Generated from the exact payload. Never recurse over a user's directory.
  !include "build\remove-files.nsh"
  IfErrors blocked
  ReadRegDWORD $0 HKCU "${ARP}" "DesktopShortcut"
  ${If} $0 == 1
    Delete "$DESKTOP\${GAME}.lnk"
  ${EndIf}
  Delete "$SMPROGRAMS\${GAME}.lnk"
  DeleteRegKey HKCU "${ARP}"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR\Licenses"
  RMDir "$INSTDIR"
  Goto removed
  blocked:
  MessageBox MB_ICONSTOP|MB_OK "Some files are still in use. Close the game, then run Uninstall again." /SD IDOK
  SetErrorLevel 7
  Abort
  removed:
SectionEnd
