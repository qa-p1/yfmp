; YFMP Windows installer (spec 08 §6): per-user install, no admin rights,
; Start menu shortcut and yfmp:// link registration.
; Build: iscc /DAppVersion=1.2.3 /DSourceDir=..\..\build\windows\x64\runner\Release windows\installer\yfmp.iss

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\x64\runner\Release"
#endif

[Setup]
AppId={{6C4E2B7A-9F1D-4E8B-A3C5-2D7F0B9E1A64}
AppName=YFMP
AppVersion={#AppVersion}
AppVerName=YFMP {#AppVersion}
AppPublisher=YFMP contributors
AppPublisherURL=https://github.com/qa-p1/yfmp
AppSupportURL=https://github.com/qa-p1/yfmp/issues
DefaultDirName={localappdata}\Programs\YFMP
DefaultGroupName=YFMP
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\..\dist
OutputBaseFilename=YFMP-{#AppVersion}-windows-x64-setup
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\yfmp.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
LicenseFile=..\..\LICENSE
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\YFMP"; Filename: "{app}\yfmp.exe"
Name: "{autodesktop}\YFMP"; Filename: "{app}\yfmp.exe"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\Classes\yfmp"; ValueType: string; ValueName: ""; ValueData: "URL:YFMP link"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\yfmp"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKCU; Subkey: "Software\Classes\yfmp\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: """{app}\yfmp.exe"",0"
Root: HKCU; Subkey: "Software\Classes\yfmp\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\yfmp.exe"" ""%1"""

[Run]
Filename: "{app}\yfmp.exe"; Description: "{cm:LaunchProgram,YFMP}"; Flags: nowait postinstall skipifsilent
