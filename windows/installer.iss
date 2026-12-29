; The Windows setup file. Build the app into out\ first, then: ISCC.exe installer.iss
; It installs for the person running it, so Windows asks for no administrator, and Settings > Apps removes it.

#define Exe AddBackslash(SourcePath) + "out\Cat Cursor.exe"
#define Major 0
#define Minor 0
#define Rev 0
#define Build 0
#if GetVersionComponents(Exe, Major, Minor, Rev, Build) == ""
  #error Build the app into windows\out first: the setup takes its file and its version from there
#endif

[Setup]
AppId={{72020095-5B60-42AA-BDDA-BE2C603A58FC}
AppName=Cat Cursor
AppVersion={#Major}.{#Minor}.{#Rev}
VersionInfoVersion={#Major}.{#Minor}.{#Rev}
AppPublisher=brocketdesign
UninstallDisplayName=Cat Cursor
UninstallDisplayIcon={app}\Cat Cursor.exe
PrivilegesRequired=lowest
DefaultDirName={localappdata}\Programs\Cat Cursor
MinVersion=10.0
; One page with the desktop shortcut box, then Finished
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
ShowLanguageDialog=no
WizardStyle=modern dynamic
; The app closes itself, below, so Windows' own "close these apps" page never shows
CloseApplications=no
#if FileExists(AddBackslash(SourcePath) + "cat.ico")
SetupIconFile=cat.ico
#endif
OutputDir=out
OutputBaseFilename=Cat-Cursor-Setup

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "zh_Hans"; MessagesFile: "ChineseSimplified.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "ja"; MessagesFile: "compiler:Languages\Japanese.isl"
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Messages]
; The tasks page is the last one before installing, and its button says Install
en.SelectTasksLabel2=[name] will be installed for you, with a shortcut in the Start menu. Click Install to continue.
zh_Hans.SelectTasksLabel2=安装程序将为您安装 [name]，并在“开始”菜单中创建快捷方式。点击“安装”继续。
fr.SelectTasksLabel2=[name] va être installé pour vous, avec un raccourci dans le menu Démarrer. Cliquez sur Installer pour continuer.
ja.SelectTasksLabel2=[name] をインストールし、スタート メニューにショートカットを作成します。「インストール」をクリックして続行してください。
es.SelectTasksLabel2=Se instalará [name] para usted, con un acceso directo en el menú Inicio. Haga clic en Instalar para continuar.

[CustomMessages]
en.StillRunning=Cat Cursor is still running and couldn't be closed. Quit it from its icon next to the clock, then try again.
zh_Hans.StillRunning=Cat Cursor 仍在运行，无法关闭。请通过时钟旁的图标退出它，然后重试。
fr.StillRunning=Cat Cursor est toujours ouvert et n'a pas pu être fermé. Quittez-le depuis son icône près de l'horloge, puis réessayez.
ja.StillRunning=Cat Cursor が実行中のため、終了できませんでした。時計の横にあるアイコンから終了して、もう一度お試しください。
es.StillRunning=Cat Cursor sigue abierto y no se ha podido cerrar. Ciérrelo desde su icono junto al reloj y vuelva a intentarlo.
en.Purge=Also delete your own characters, pictures, added languages and settings?%n%nChoose No to keep them for next time.
zh_Hans.Purge=是否同时删除您自己的角色、图片、添加的语言和设置？%n%n选择“否”可将它们保留到下次使用。
fr.Purge=Supprimer aussi vos propres personnages, images, langues ajoutées et réglages ?%n%nChoisissez Non pour les garder pour la prochaine fois.
ja.Purge=自分で作ったキャラクター、画像、追加した言語、設定も削除しますか？%n%n次回も使う場合は「いいえ」を選んでください。
es.Purge=¿Eliminar también sus propios personajes, imágenes, idiomas añadidos y ajustes?%n%nElija No para conservarlos para la próxima vez.

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

[Files]
Source: "out\Cat Cursor.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\Cat Cursor"; Filename: "{app}\Cat Cursor.exe"
Name: "{userdesktop}\Cat Cursor"; Filename: "{app}\Cat Cursor.exe"; Tasks: desktopicon

[Registry]
; The app writes this value when "Open when I sign in" is on. Someone moving over from the zip keeps it, pointed here.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "Cat Cursor"; ValueData: """{app}\Cat Cursor.exe"" --background"; Check: OpensAtSignIn
; Nothing written now, but both values go at uninstall, even if the app made them later
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueName: "Cat Cursor"; Flags: dontcreatekey uninsdeletevalue
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run"; ValueName: "Cat Cursor"; Flags: dontcreatekey uninsdeletevalue

[Run]
Filename: "{app}\Cat Cursor.exe"; Description: "{cm:LaunchProgram,Cat Cursor}"; Flags: postinstall nowait skipifsilent

[UninstallRun]
Filename: "{app}\Cat Cursor.exe"; Parameters: "--quit"; RunOnceId: "Quit"; Flags: runhidden skipifdoesntexist

[Code]
function OpensAtSignIn: Boolean;
begin
  Result := RegValueExists(HKCU, 'Software\Microsoft\Windows\CurrentVersion\Run', 'Cat Cursor');
end;

{ Every running copy closes before its file is replaced, the zip's too. The new app knows how, so it does it. }
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  ExtractTemporaryFile('Cat Cursor.exe');
  if not Exec(ExpandConstant('{tmp}\Cat Cursor.exe'), '--quit', '', SW_HIDE, ewWaitUntilTerminated, ResultCode) or (ResultCode <> 0) then
    Result := ExpandConstant('{cm:StillRunning}');
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  if CurPageID = wpSelectTasks then
    WizardForm.NextButton.Caption := SetupMessage(msgButtonInstall);
end;

{ The person's own things stay unless they say otherwise. A silent uninstall keeps them, unless given /PURGE=yes. }
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Purge: Boolean;
begin
  if CurUninstallStep <> usPostUninstall then
    Exit;
  if UninstallSilent then
    Purge := CompareText(ExpandConstant('{param:PURGE|no}'), 'yes') = 0
  else
    Purge := MsgBox(ExpandConstant('{cm:Purge}'), mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES;
  if Purge then
    DelTree(ExpandConstant('{userappdata}\Cat Cursor'), True, True, True);
end;
