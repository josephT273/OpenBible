; Inno Setup script for Open Bible
; Override defines via iscc: iscc /dAppVersion=1.0.2 /dAppSourceDir="C:\path" openbible.iss

#define AppVersion "1.0.0"
#define AppSourceDir "build\windows\x64\runner\Release"
#define AppOutputDir "."
#define AppIconFile "windows\runner\resources\app_icon.ico"

[Setup]
AppId={{E9A5451B-4F23-4051-BDBE-C23021C54151}
AppName=Open Bible
AppVersion={#AppVersion}
AppPublisher=T273 Tech
AppPublisherURL=https://open-bible-mu.vercel.app/
AppSupportURL=https://open-bible-mu.vercel.app/
AppUpdatesURL=https://open-bible-mu.vercel.app/
DefaultDirName={autopf}\Open Bible
DisableDirPage=yes
UninstallDisplayIcon={app}\openbible.exe
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
ChangesAssociations=yes
DisableProgramGroupPage=yes
PrivilegesRequiredOverridesAllowed=dialog
OutputDir={#AppOutputDir}
OutputBaseFilename=OpenBible-{#AppVersion}
SetupIconFile={#AppIconFile}
SolidCompression=yes
WizardStyle=modern dynamic

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#AppSourceDir}\openbible.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#AppSourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Registry]
Root: HKA; Subkey: "Software\Classes\.myp\OpenWithProgids"; ValueType: string; ValueName: "OpenBibleFile.myp"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\OpenBibleFile.myp"; ValueType: string; ValueName: ""; ValueData: "Open Bible File"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\OpenBibleFile.myp\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\openbible.exe,0"
Root: HKA; Subkey: "Software\Classes\OpenBibleFile.myp\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\openbible.exe"" ""%1"""

[Icons]
Name: "{autoprograms}\Open Bible"; Filename: "{app}\openbible.exe"
Name: "{autodesktop}\Open Bible"; Filename: "{app}\openbible.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\openbible.exe"; Description: "{cm:LaunchProgram,Open Bible}"; Flags: nowait postinstall skipifsilent

