#ifndef MyAppVersion
  #define MyAppVersion "0.2.1"
#endif

[Setup]
AppId={{8E9A3F2B-5C14-4D6A-B7E2-9F0C1D2E3A4B}
AppName=SkyModHub
AppVersion={#MyAppVersion}
AppPublisher=SkyModHub
AppPublisherURL=https://github.com/nikhilkansal4224-pixel/MINECRAFT-MOD-CONFIGURATOR
DefaultDirName={autopf}\SkyModHub
DefaultGroupName=SkyModHub
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\dist
OutputBaseFilename=SkyModHub-{#MyAppVersion}-windows-x86_64-Setup
SetupIconFile=icon.ico
UninstallDisplayIcon={app}\SkyModHub.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\dist\SkyModHub.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\SkyModHub"; Filename: "{app}\SkyModHub.exe"
Name: "{autodesktop}\SkyModHub"; Filename: "{app}\SkyModHub.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\SkyModHub.exe"; Description: "{cm:LaunchProgram,SkyModHub}"; Flags: nowait postinstall skipifsilent
