; The installer for Windows. build.sh gives VERSION, and OUT for the file to write; the sources are in build/windows.
; Programs go to "Program Files\synthin", and plugins to "Common Files\VST3", where every host looks for them.
Unicode true
ManifestDPIAware true
RequestExecutionLevel admin
SetCompressor /SOLID lzma
!include MUI2.nsh
!include x64.nsh
!include FileFunc.nsh

!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\synthin"
Name "synthin ${VERSION}"
OutFile "${OUT}"
BrandingText "synthin ${VERSION}"
InstallDir "$PROGRAMFILES64\synthin"
VIProductVersion "${VERSION}.0"
VIAddVersionKey ProductName "synthin"
VIAddVersionKey ProductVersion "${VERSION}"
VIAddVersionKey FileVersion "${VERSION}"
VIAddVersionKey FileDescription "Installer of the synthin synthesizers"
VIAddVersionKey LegalCopyright ""

!define MUI_ICON "icon.ico"
!define MUI_UNICON "icon.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Ten synthesizers"
!define MUI_WELCOMEPAGE_TEXT "This installs synth-80, Juniper, Dexter, Minnow, Sibyl and Junebug, each as a program and as a VST3 plugin.$\r$\n$\r$\nClose your music software first, if it is open."
!define MUI_COMPONENTSPAGE_NODESC
!define MUI_WELCOMEFINISHPAGE_BITMAP "side.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "side.bmp"
!define MUI_FINISHPAGE_TITLE "Ready to play"
!define MUI_FINISHPAGE_TEXT "The programs are in the start menu, in the folder synthin. Your music software finds the plugins when it looks for new ones the next time."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

!macro EACH WHAT
    !insertmacro ${WHAT} "synth-80"
    !insertmacro ${WHAT} "juniper"
    !insertmacro ${WHAT} "dexter"
    !insertmacro ${WHAT} "minnow"
    !insertmacro ${WHAT} "sibyl"
    !insertmacro ${WHAT} "junebug"
    !insertmacro ${WHAT} "weasel"
    !insertmacro ${WHAT} "syrinx"
    !insertmacro ${WHAT} "hecate"
    !insertmacro ${WHAT} "terrapin"
!macroend
!macro PROGRAM NAME
    Section "${NAME}"
        SetOutPath "$INSTDIR"
        File "..\build\windows\${NAME}.exe"
        CreateDirectory "$SMPROGRAMS\synthin"
        CreateShortcut "$SMPROGRAMS\synthin\${NAME}.lnk" "$INSTDIR\${NAME}.exe"
    SectionEnd
!macroend
!macro PLUGIN NAME
    Section "${NAME}"
        SetOutPath "$COMMONFILES64\VST3\${NAME}.vst3\Contents\x86_64-win"
        File "..\build\windows\${NAME}.vst3\Contents\x86_64-win\${NAME}.vst3"
    SectionEnd
!macroend
!macro REMOVE NAME
    Delete "$INSTDIR\${NAME}.exe"
    Delete "$SMPROGRAMS\synthin\${NAME}.lnk"
    Delete "$COMMONFILES64\VST3\${NAME}.vst3\Contents\x86_64-win\${NAME}.vst3"
    RMDir "$COMMONFILES64\VST3\${NAME}.vst3\Contents\x86_64-win"
    RMDir "$COMMONFILES64\VST3\${NAME}.vst3\Contents"
    RMDir "$COMMONFILES64\VST3\${NAME}.vst3"
!macroend

SectionGroup /e "Programs"
    !insertmacro EACH PROGRAM
SectionGroupEnd
SectionGroup /e "VST3 plugins"
    !insertmacro EACH PLUGIN
SectionGroupEnd
; What every choice needs.
Section "-common"
    SetOutPath "$INSTDIR"
    File "..\build\windows\SDL3.dll"
    File "THIRD-PARTY.txt"
    File "icon.ico"
    WriteUninstaller "$INSTDIR\uninstall.exe"
    WriteRegStr HKLM "${KEY}" DisplayName "synthin"
    WriteRegStr HKLM "${KEY}" DisplayVersion "${VERSION}"
    WriteRegStr HKLM "${KEY}" DisplayIcon "$INSTDIR\icon.ico"
    WriteRegStr HKLM "${KEY}" Publisher "binpas"
    WriteRegStr HKLM "${KEY}" InstallLocation "$INSTDIR"
    WriteRegStr HKLM "${KEY}" UninstallString '"$INSTDIR\uninstall.exe"'
    WriteRegStr HKLM "${KEY}" QuietUninstallString '"$INSTDIR\uninstall.exe" /S'
    WriteRegDWORD HKLM "${KEY}" NoModify 1
    WriteRegDWORD HKLM "${KEY}" NoRepair 1
    ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
    WriteRegDWORD HKLM "${KEY}" EstimatedSize $0
SectionEnd

; Your own sounds are in %APPDATA%, and they stay.
Section "Uninstall"
    !insertmacro EACH REMOVE
    Delete "$INSTDIR\SDL3.dll"
    Delete "$INSTDIR\THIRD-PARTY.txt"
    Delete "$INSTDIR\icon.ico"
    Delete "$INSTDIR\uninstall.exe"
    RMDir "$INSTDIR"
    RMDir "$SMPROGRAMS\synthin"
    DeleteRegKey HKLM "${KEY}"
SectionEnd

Function .onInit
    ${IfNot} ${RunningX64}
        MessageBox MB_ICONSTOP "synthin needs a 64-bit Windows."
        Abort
    ${EndIf}
    SetRegView 64
    SetShellVarContext all
FunctionEnd
Function un.onInit
    SetRegView 64
    SetShellVarContext all
FunctionEnd
