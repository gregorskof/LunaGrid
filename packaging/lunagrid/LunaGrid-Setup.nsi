; Copyright (c) 2026 LunaGrid contributors. MIT OR Apache-2.0.
; Windows release installer. NSIS compiler/runtime has its own license; see INSTALLER-NOTICES.txt.
Unicode true
SetCompressor zlib
RequestExecutionLevel user
ManifestDPIAware true
!include "MUI2.nsh"
!include "x64.nsh"
!ifndef PAYLOAD
  !error "Supply /DPAYLOAD=<staged files>"
!endif
!ifndef OUTPUT
  !error "Supply /DOUTPUT=<installer path>"
!endif
Name "LunaGrid"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\Zovanion\LunaGrid"
InstallDirRegKey HKCU "Software\Zovanion\LunaGrid" "InstallDir"
BrandingText "LunaGrid | Zovanion"
VIProductVersion "0.20.0.0"
VIAddVersionKey /LANG=1033 "ProductName" "LunaGrid"
VIAddVersionKey /LANG=1033 "FileDescription" "LunaGrid Windows Setup"
VIAddVersionKey /LANG=1033 "CompanyName" "Zovanion"
VIAddVersionKey /LANG=1033 "FileVersion" "0.20.0"
VIAddVersionKey /LANG=1033 "LegalCopyright" "LunaGrid contributors; based on GridCraft by ArtCraft Team and contributors"
!define MUI_ICON "..\..\assets\app-icon\LunaGrid.ico"
!define MUI_UNICON "..\..\assets\app-icon\LunaGrid.ico"
!define MUI_ABORTWARNING
!define MUI_LANGDLL_REGISTRY_ROOT HKCU
!define MUI_LANGDLL_REGISTRY_KEY "Software\Zovanion\LunaGrid"
!define MUI_LANGDLL_REGISTRY_VALUENAME "SetupLanguage"
!define MUI_LANGDLL_ALLLANGUAGES
!define MUI_WELCOMEFINISHPAGE_BITMAP "wizard-blue.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "wizard-blue.bmp"
!define MUI_WELCOMEPAGE_TITLE "$(WelcomeTitle)"
!define MUI_WELCOMEPAGE_TEXT "$(WelcomeText)"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\LunaGrid.exe"
!define MUI_FINISHPAGE_RUN_TEXT "$(LaunchText)"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Slovenian"
LangString WelcomeTitle ${LANG_ENGLISH} "Welcome to LunaGrid Setup"
LangString WelcomeTitle ${LANG_SLOVENIAN} "Dobrodošli v namestitvi LunaGrid"
LangString WelcomeText ${LANG_ENGLISH} "Install LunaGrid for your Windows account. English and Slovenian are included together. No Rust or developer tools are needed. Based on GridCraft; see the installed license notices."
LangString WelcomeText ${LANG_SLOVENIAN} "Namesti LunaGrid za svoj uporabniški račun Windows. Angleščina in slovenščina sta vključeni skupaj. Rust in razvojna orodja niso potrebna. Temelji na GridCraft; obvestila o licencah so priložena."
LangString LaunchText ${LANG_ENGLISH} "Launch LunaGrid"
LangString LaunchText ${LANG_SLOVENIAN} "Zaženi LunaGrid"
LangString Unsupported ${LANG_ENGLISH} "LunaGrid requires 64-bit Windows."
LangString Unsupported ${LANG_SLOVENIAN} "LunaGrid zahteva 64-bitni Windows."
LangString CredentialCleanupFailed ${LANG_ENGLISH} "A saved AI connection could not be removed. Close all LunaGrid windows, then delete connection.dpapi and connection.tmp in %LOCALAPPDATA%\LunaGrid\assistant manually if present."
LangString CredentialCleanupFailed ${LANG_SLOVENIAN} "Shranjene povezave UI ni bilo mogoče odstraniti. Zapri vsa okna LunaGrid in ročno izbriši connection.dpapi in connection.tmp v %LOCALAPPDATA%\LunaGrid\assistant, če obstajata."
Function .onInit
  !insertmacro MUI_LANGDLL_DISPLAY
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "$(Unsupported)"
    Abort
  ${EndIf}
  SetShellVarContext current
FunctionEnd
Function un.onInit
  !insertmacro MUI_UNGETLANGUAGE
  SetShellVarContext current
FunctionEnd
Section "LunaGrid" SEC_MAIN
  SetShellVarContext current
  SetOutPath "$INSTDIR"
  File "${PAYLOAD}\LunaGrid.exe"
  File "${PAYLOAD}\LunaGrid.ico"
  SetOutPath "$INSTDIR\legal"
  File /r "${PAYLOAD}\legal\*.*"
  SetOutPath "$INSTDIR"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateDirectory "$SMPROGRAMS\LunaGrid"
  CreateShortcut "$SMPROGRAMS\LunaGrid\LunaGrid.lnk" "$INSTDIR\LunaGrid.exe" "" "$INSTDIR\LunaGrid.ico" 0
  CreateShortcut "$SMPROGRAMS\LunaGrid\Uninstall LunaGrid.lnk" "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "Software\Zovanion\LunaGrid" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zovanion.LunaGrid" "DisplayName" "LunaGrid"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zovanion.LunaGrid" "DisplayVersion" "0.20.0"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zovanion.LunaGrid" "Publisher" "Zovanion"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zovanion.LunaGrid" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zovanion.LunaGrid" "DisplayIcon" "$INSTDIR\LunaGrid.ico"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zovanion.LunaGrid" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zovanion.LunaGrid" "NoRepair" 1
SectionEnd
Section "Uninstall"
  SetShellVarContext current
  Delete "$SMPROGRAMS\LunaGrid\LunaGrid.lnk"
  Delete "$SMPROGRAMS\LunaGrid\Uninstall LunaGrid.lnk"
  RMDir "$SMPROGRAMS\LunaGrid"
  Delete "$INSTDIR\LunaGrid.exe"
  Delete "$INSTDIR\LunaGrid.ico"
  ; Credentials belong to this Windows account, not to the app install directory.
  ; Explicit uninstall removes only the connection and its atomic-write temporary file.
  ; In-place upgrades do not execute this section; saved chats are intentionally retained.
  Delete "$LOCALAPPDATA\LunaGrid\assistant\connection.dpapi"
  Delete "$LOCALAPPDATA\LunaGrid\assistant\connection.tmp"
  IfFileExists "$LOCALAPPDATA\LunaGrid\assistant\connection.dpapi" credential_cleanup_failed 0
  IfFileExists "$LOCALAPPDATA\LunaGrid\assistant\connection.tmp" credential_cleanup_failed credential_cleanup_done
  credential_cleanup_failed:
    MessageBox MB_OK|MB_ICONEXCLAMATION "$(CredentialCleanupFailed)" /SD IDOK
  credential_cleanup_done:
  RMDir "$LOCALAPPDATA\LunaGrid\assistant"
  ; Delete only the exact files staged by this build; never recursively delete a user-selected path.
  !include "${UNINSTALL_LEGAL}"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Zovanion.LunaGrid"
  DeleteRegKey HKCU "Software\Zovanion\LunaGrid"
SectionEnd
