; Notorious — Inno Setup installer
; Build: iscc installer/notorious.iss
; Expects notorious.exe in repo root (dub build -c windowed) and
; osh-shim.exe in installer/ (built from dev-centr/ibex-install-builder: dub build -c osh-shim).
;
; Launch names (one binary, three shims + App Paths, zero per-app PATH pollution):
;   note (primary), noto (if note conflicts), notorious (full product)
; Win+R uses App Paths; terminals/scripts use OpenShellOrg CLI Shims (SH-1..SH-12)
; in %USERPROFILE%\.local\bin.

#define MyAppName "Notorious"
#ifndef MyAppVersion
  #define MyAppVersion "0.1.2"
#endif
#ifndef MyArch
  #define MyArch "windows-x64"
#endif
#ifndef MyArchAllowed
  #define MyArchAllowed "x64compatible"
#endif
#define MyAppPublisher "AMDphreak"
#define MyAppURL "https://github.com/AMDphreak/notorious"
#define MyAppExeName "notorious.exe"

[Setup]
AppId={{A7C3E9D1-4B2F-4E8A-9C11-NOTORIOUS0001}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
LicenseFile=..\LICENSE
OutputDir=..\dist
; Architecture in the filename so x64/arm64 do not collide on the release page.
OutputBaseFilename=Notorious-{#MyAppVersion}-{#MyArch}-setup
Compression=lzma
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed={#MyArchAllowed}
ArchitecturesInstallIn64BitMode={#MyArchAllowed}
UninstallDisplayIcon={app}\{#MyAppExeName}
; Needed so %USERPROFILE%\.local\bin on PATH is visible after first install.
ChangesEnvironment=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "apopaths"; Description: "Register Win+R aliases (note, noto, notorious)"; GroupDescription: "Launch shortcuts:"; Flags: checkedonce
Name: "addpath"; Description: "Register terminal CLI shims (note, noto, notorious) in %USERPROFILE%\.local\bin"; GroupDescription: "Launch shortcuts:"; Flags: checkedonce

[Files]
; Canonical binary (CLI shims and App Paths all target this single executable).
Source: "..\notorious.exe"; DestDir: "{app}"; DestName: "notorious.exe"; Flags: ignoreversion
; Present when the Windows build links the vello_bridge cdylib/import lib.
Source: "..\vello_bridge.dll"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "..\assets\*"; DestDir: "{app}\assets"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.adoc"; DestDir: "{app}"; Flags: ignoreversion
; OpenShellOrg CLI Shims (SH-n): immutable dispatcher + registrar (never appends {app} to PATH).
Source: "osh-shim.exe"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "register-osh-shim.ps1"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

; App Paths: Win+R / ShellExecute (does not help cmd/PowerShell by itself).
[Registry]
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\note.exe"; ValueType: string; ValueData: "{app}\{#MyAppExeName}"; Flags: uninsdeletekey; Tasks: apopaths
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\note.exe"; ValueType: string; ValueName: "Path"; ValueData: "{app}"; Tasks: apopaths
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\noto.exe"; ValueType: string; ValueData: "{app}\{#MyAppExeName}"; Flags: uninsdeletekey; Tasks: apopaths
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\noto.exe"; ValueType: string; ValueName: "Path"; ValueData: "{app}"; Tasks: apopaths
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\notorious.exe"; ValueType: string; ValueData: "{app}\{#MyAppExeName}"; Flags: uninsdeletekey; Tasks: apopaths
Root: HKLM; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\notorious.exe"; ValueType: string; ValueName: "Path"; ValueData: "{app}"; Tasks: apopaths

[Run]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\register-osh-shim.ps1"" -Action Register -Command ""notorious"" -TargetExe ""{app}\{#MyAppExeName}"" -StubExe ""{app}\osh-shim.exe"" -Owner ""notorious"" -Package ""AMDphreak.Notorious"" -PackageVersion ""{#MyAppVersion}"" -Scope User"; Flags: runhidden waituntilterminated; Tasks: addpath
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\register-osh-shim.ps1"" -Action Register -Command ""note"" -TargetExe ""{app}\{#MyAppExeName}"" -StubExe ""{app}\osh-shim.exe"" -Owner ""notorious"" -Package ""AMDphreak.Notorious"" -PackageVersion ""{#MyAppVersion}"" -Scope User"; Flags: runhidden waituntilterminated; Tasks: addpath
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\register-osh-shim.ps1"" -Action Register -Command ""noto"" -TargetExe ""{app}\{#MyAppExeName}"" -StubExe ""{app}\osh-shim.exe"" -Owner ""notorious"" -Package ""AMDphreak.Notorious"" -PackageVersion ""{#MyAppVersion}"" -Scope User"; Flags: runhidden waituntilterminated; Tasks: addpath
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent shellexec

[UninstallRun]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\register-osh-shim.ps1"" -Action Unregister -Command ""notorious"" -Owner ""notorious"" -Scope User"; Flags: runhidden waituntilterminated; RunOnceId: "UnregisterOshShim_notorious"
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\register-osh-shim.ps1"" -Action Unregister -Command ""note"" -Owner ""notorious"" -Scope User"; Flags: runhidden waituntilterminated; RunOnceId: "UnregisterOshShim_note"
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\register-osh-shim.ps1"" -Action Unregister -Command ""noto"" -Owner ""notorious"" -Scope User"; Flags: runhidden waituntilterminated; RunOnceId: "UnregisterOshShim_noto"

[Code]
procedure RemoveLegacyAppDirFromUserPath();
var
  Path, AppDir: string;
begin
  AppDir := ExpandConstant('{app}');
  if not RegQueryStringValue(HKEY_CURRENT_USER, 'Environment', 'Path', Path) then
    exit;
  if Pos(';' + Uppercase(AppDir) + ';', ';' + Uppercase(Path) + ';') = 0 then
    exit;
  Path := ';' + Path + ';';
  StringChangeEx(Path, ';' + AppDir + ';', ';', True);
  while (Length(Path) > 0) and (Path[1] = ';') do
    Delete(Path, 1, 1);
  while (Length(Path) > 0) and (Path[Length(Path)] = ';') do
    Delete(Path, Length(Path), 1);
  RegWriteExpandStringValue(HKEY_CURRENT_USER, 'Environment', 'Path', Path);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  { Clean up any legacy private-directory PATH entry left by pre-shim Notorious versions. }
  if CurStep = ssPostInstall then
    RemoveLegacyAppDirFromUserPath();
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
    RemoveLegacyAppDirFromUserPath();
end;
