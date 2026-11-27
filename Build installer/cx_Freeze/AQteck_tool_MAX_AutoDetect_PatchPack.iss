; SEE THE DOCUMENTATION FOR DETAILS ON CREATING INNO SETUP SCRIPT FILES!

[Setup]
; NOTE: The value of AppId uniquely identifies this application. Do not use the same AppId value in installers for other applications.
; (To generate a new GUID, click Tools | Generate GUID inside the IDE.)
AppId={{D168F49F-8732-43FA-84B2-74DA10D1237B}
AppName=AQteck tMAX PatchPack __VERSION__
AppVersion=__VERSION__
;AppVerName=AQteck tool MAX v0.01
AppPublisher=AQteck
;DefaultDirName={pf}\AQteck tool MAX\
DefaultDirName={code:GetAppDir}
DisableDirPage=yes
UsePreviousAppDir=no
Uninstallable=no
;ChangesAssociations=yes
;DefaultGroupName=AQteck tool MAX
DisableProgramGroupPage=yes
AllowNoIcons=yes
; LicenseFile=License.txt
; Uncomment the following line to run in non administrative install mode (install for current user only.)
;PrivilegesRequired=admin
OutputDir=Output
OutputBaseFilename=AQteck tMAX PatchPack __VERSION__
SetupIconFile=..\..\cx_Freeze_result\UI\icons\AQico_silver.ico
Compression=lzma
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "ukrainian"; MessagesFile: "compiler:Languages\Ukrainian.isl"

;[Tasks]
;Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
;Source: "..\..\cx_Freeze_result\AQteck tool MAX.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\cx_Freeze_result\auto_detect_conf\*"; DestDir: "{app}\auto_detect_conf"; Flags: ignoreversion recursesubdirs createallsubdirs
; NOTE: Don't use "Flags: ignoreversion" on any shared system files

;[Registry]
;Root: HKA; Subkey: "Software\Classes\\OpenWithProgids"; ValueType: string; ValueName: "AQteck tool MAXFile"; ValueData: ""; Flags: uninsdeletevalue
;Root: HKA; Subkey: "Software\Classes\AQteck tool MAXFile"; ValueType: string; ValueName: ""; ValueData: "AQteck tool MAX File"; Flags: uninsdeletekey
;Root: HKA; Subkey: "Software\Classes\AQteck tool MAXFile\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\AQteck tool MAX.exe,0"
;Root: HKA; Subkey: "Software\Classes\AQteck tool MAXFile\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\AQteck tool MAX.exe"" ""%1"""
;Root: HKA; Subkey: "Software\Classes\Applications\AQteck tool MAX.exe\SupportedTypes"; ValueType: string; ValueName: ".myp"; ValueData: ""

;[Icons]
;Name: "{group}\AQteck tool MAX"; Filename: "{app}\AQteck tool MAX.exe"
;Name: "{autodesktop}\AQteck tool MAX"; Filename: "{app}\AQteck tool MAX.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\AQteck tool MAX.exe"; Description: "{cm:LaunchProgram,AQteck tool MAX}"; Flags: nowait postinstall skipifsilent

;[Messages]
;english.AppNotFound=The application was not found. Please make sure it is installed before applying the patch.
;ukrainian.AppNotFound=РџСЂРѕРіСЂР°РјСѓ РЅРµ Р·РЅР°Р№РґРµРЅРѕ. РџРµСЂРµРєРѕРЅР°Р№С‚РµСЃСЊ, С‰Рѕ РІРѕРЅР° РІСЃС‚Р°РЅРѕРІР»РµРЅР°, РїРµСЂС€ РЅС–Р¶ Р·Р°СЃС‚РѕСЃРѕРІСѓРІР°С‚Рё РїР°С‚С‡.

[CustomMessages]
english.AppNotFound=The application was not found. Please make sure it is installed before applying the patch.
ukrainian.AppNotFound=Програму не знайдено. Переконайтеся, що вона встановлена, перш ніж застосовувати патч.

;[Code]
;
;function InitializeSetup(): Boolean;
;begin
;Result := False;
;  if DirExists(ExpandConstant('{pf}\AQteck tool MAX')) then
;  begin
;    Result := True;
;  end
;  else
;  begin
;    MsgBox(ExpandConstant('{cm:AppNotFound}'), mbError, MB_OK);
;  end;
;end;

[Code]

const
  AppUninstallKey =
    'Software\Microsoft\Windows\CurrentVersion\Uninstall\' +
    '{D168F49F-8732-43FA-84B2-74DA10D1237B}_is1';

var
  MainAppDir: string;

function TryFindAppDir(RootKey: Integer): Boolean;
var
  Path: string;
begin
  Result := False;
  Path := '';

  if RegQueryStringValue(
    RootKey,
    AppUninstallKey,
    'Inno Setup: App Path',
    Path
  ) then
  begin
    // Убедимся, что по найденному пути есть приложение.
    if FileExists(AddBackslash(Path) + 'AQteck tool MAX.exe') then
    begin
      MainAppDir := Path;
      Result := True;
    end;
  end;
end;

function InitializeSetup(): Boolean;
begin
  MainAppDir := '';

  // Ищем установку для текущего пользователя и для всего компьютера.
  Result := TryFindAppDir(HKCU32);

  if not Result then
    Result := TryFindAppDir(HKLM32);

  if IsWin64 and not Result then
    Result := TryFindAppDir(HKCU64);

  if IsWin64 and not Result then
    Result := TryFindAppDir(HKLM64);

  if not Result then
    MsgBox(ExpandConstant('{cm:AppNotFound}'), mbError, MB_OK);
end;

function GetAppDir(Param: string): string;
begin
  Result := MainAppDir;
end;

function PrepareToInstall(var NeedsRestart: Boolean): string;
begin
  Result := '';

  // Не устанавливаем патч в другую папку, например указанную через /DIR.
  if CompareText(
    RemoveBackslash(WizardDirValue),
    RemoveBackslash(MainAppDir)
  ) <> 0 then
    Result := 'The patch must be installed in the detected application folder.'
  else if not FileExists(
    AddBackslash(MainAppDir) + 'AQteck tool MAX.exe'
  ) then
    Result := ExpandConstant('{cm:AppNotFound}');
end;