unit MetaDarkStylePropertyEditors;

{$mode objfpc}{$H+}

interface

procedure Register;

implementation

uses
  Classes, SysUtils, Controls, Forms, Dialogs, ButtonPanel, PropEdits,
  LazIDEIntf, ProjectIntf, LazFileUtils, uControlBordersFrame, uDarkStyleParams,
  uDarkStyleSchemesLoader, uMetaDarkStyleComponent, MetaDarkStyleColorsDialog;

type
  TControlBordersDialog = class(TForm)
    BorderScroll: TScrollBox;
    BorderSettings: TControlBordersFrame;
    Buttons: TButtonPanel;
  end;

  TControlBordersPropertyEditor = class(TClassPropertyEditor)
  public
    function GetAttributes: TPropertyAttributes; override;
    function GetVisualValue: string; override;
    procedure Edit; override;
  end;

  TSchemeFilePropertyEditor = class(TFileNamePropertyEditor)
  public
    function GetFilter: string; override;
    function GetInitialDirectory: string; override;
    function GetDialogOptions: TOpenOptions; override;
    procedure SetFilename(const Filename: string); override;
    procedure SetValue(const NewValue: string); override;
  end;

  TColorsPropertyEditor = class(TClassPropertyEditor)
  public
    function GetAttributes: TPropertyAttributes; override;
    procedure Edit; override;
  end;

  TNativeStylePropertyEditor = class(TEnumPropertyEditor)
  private
    function NativeMode: Boolean;
  public
    function GetAttributes: TPropertyAttributes; override;
    function GetVisualValue: string; override;
  end;

  TAlwaysUseNativePropertyEditor = class(TBoolPropertyEditor)
  public
    procedure SetValue(const NewValue: string); override;
  end;

{$R *.lfm}

function ExecutableDirectory: string;
var
  Project: TLazProject;
  ProjectDirectory, Target: string;
begin
  Result := '';
  if LazarusIDE = nil then Exit;
  Project := LazarusIDE.ActiveProject;
  if Project = nil then Exit;
  ProjectDirectory := ExtractFilePath(Project.ProjectInfoFile);
  Target := Project.LazCompilerOptions.CreateTargetFilename;
  Result := ExtractFilePath(CreateAbsolutePath(Target, ProjectDirectory));
  if Result = '' then Result := ProjectDirectory;
end;

function TSchemeFilePropertyEditor.GetFilter: string;
begin
  Result := 'MetaDarkStyle themes|*.darkstylecolors';
end;

function TSchemeFilePropertyEditor.GetInitialDirectory: string;
begin
  Result := ExecutableDirectory;
end;

function TSchemeFilePropertyEditor.GetDialogOptions: TOpenOptions;
begin
  Result := inherited GetDialogOptions + [ofFileMustExist, ofPathMustExist];
end;

procedure TSchemeFilePropertyEditor.SetFilename(const Filename: string);
var
  Directory: string;
begin
  Directory := ExecutableDirectory;
  if (Directory <> '') and FileIsInPath(Filename, Directory) then
    SetValue(CreateRelativePath(Filename, Directory))
  else
    SetValue(Filename);
end;

procedure TSchemeFilePropertyEditor.SetValue(const NewValue: string);
var
  Filename, TargetDirectory, Error: string;
  Scheme: TDSColors;
begin
  if NewValue <> '' then
  begin
    TargetDirectory := ExecutableDirectory;
    if not FilenameIsAbsolute(NewValue) and (TargetDirectory = '') then
      raise EConvertError.Create('Open a project to validate a relative theme file path.');
    Filename := CreateAbsolutePath(NewValue, TargetDirectory);
    if not ParseColorsFile(Filename, Scheme, Error) then
      raise EConvertError.CreateFmt('Could not read "%s".%s%s', [Filename, LineEnding, Error]);
  end;
  inherited SetValue(NewValue);
end;

function TColorsPropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := inherited GetAttributes;
  if PropCount = 1 then Include(Result, paDialog);
end;

procedure TColorsPropertyEditor.Edit;
var
  Component: TMetaDarkStyle;
  Dialog: TColorsDialog;
  Scheme: TDSColors;
  Error: string;
begin
  if PropCount <> 1 then Exit;
  Component := TMetaDarkStyle(GetComponent(0));
  Scheme := Component.BaseScheme(Error, ExecutableDirectory);
  if Error <> '' then
    MessageDlg(Error + LineEnding + 'Showing the built-in scheme.', mtWarning, [mbOK], 0);
  Dialog := TColorsDialog.Create(nil);
  try
    Dialog.LoadColors(Component.Colors, Scheme.SysColor);
    if Dialog.ShowModal = mrOK then
    begin
      Component.Colors.Assign(Dialog.Colors);
      Modified;
    end;
  finally
    Dialog.Free;
  end;
end;

function TNativeStylePropertyEditor.NativeMode: Boolean;
var
  Index: Integer;
begin
  for Index := 0 to PropCount - 1 do
    if TMetaDarkStyle(GetComponent(Index)).AlwaysUseNative then Exit(True);
  Result := False;
end;

function TNativeStylePropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := inherited GetAttributes;
  if NativeMode and (GetName <> 'ControlBorderStyle') then
    Result := (Result - [paValueList]) + [paReadOnly];
end;

function TNativeStylePropertyEditor.GetVisualValue: string;
begin
  Result := inherited GetVisualValue;
  if NativeMode then
    if GetName = 'ControlBorderStyle' then
      Result := Result + ' (native preferred)'
    else
      Result := Result + ' (native mode)';
end;

procedure TAlwaysUseNativePropertyEditor.SetValue(const NewValue: string);
begin
  inherited SetValue(NewValue);
  if PropertyHook <> nil then PropertyHook.RefreshPropertyValues;
end;

function TControlBordersPropertyEditor.GetAttributes: TPropertyAttributes;
begin
  Result := inherited GetAttributes;
  if PropCount = 1 then Include(Result, paDialog);
end;

function TControlBordersPropertyEditor.GetVisualValue: string;
begin
  Result := inherited GetVisualValue;
  if (PropCount = 1) and TMetaDarkStyle(GetComponent(0)).AlwaysUseNative then
    Result := Result + ' (native preferred)';
end;

procedure TControlBordersPropertyEditor.Edit;
var
  Borders: TMetaDarkStyleControlBorders;
  Dialog: TControlBordersDialog;
begin
  if PropCount <> 1 then Exit;
  Borders := TMetaDarkStyleControlBorders(GetObjectValue);
  if Borders = nil then Exit;
  Dialog := TControlBordersDialog.Create(nil);
  try
    Dialog.BorderSettings.Styles := Borders.Styles;
    if Dialog.ShowModal = mrOK then
    begin
      Borders.Styles := Dialog.BorderSettings.Styles;
      Modified;
    end;
  finally
    Dialog.Free;
  end;
end;

procedure Register;
begin
  RegisterPropertyEditor(TypeInfo(TMetaDarkStyleControlBorders), TMetaDarkStyle,
    'ControlBorders', TControlBordersPropertyEditor);
  RegisterPropertyEditor(TypeInfo(TMetaDarkStyleColors), TMetaDarkStyle, 'Colors',
    TColorsPropertyEditor);
  RegisterPropertyEditor(TypeInfo(TFileName), TMetaDarkStyle, 'SchemeFile',
    TSchemeFilePropertyEditor);
  RegisterPropertyEditor(TypeInfo(Boolean), TMetaDarkStyle, 'AlwaysUseNative',
    TAlwaysUseNativePropertyEditor);
  RegisterPropertyEditor(TypeInfo(TTabSurfaceStyle), TMetaDarkStyle, 'TabSurfaceStyle',
    TNativeStylePropertyEditor);
  RegisterPropertyEditor(TypeInfo(TMetaDarkStyleCheckMark), TMetaDarkStyle, 'CheckMark',
    TNativeStylePropertyEditor);
  RegisterPropertyEditor(TypeInfo(TButtonIndicatorStyle), TMetaDarkStyle, 'CheckBoxRadioButtonStyle',
    TNativeStylePropertyEditor);
  RegisterPropertyEditor(TypeInfo(TPopupMenuBorderSetting), TMetaDarkStyle, 'PopupMenuBorderStyle',
    TNativeStylePropertyEditor);
  RegisterPropertyEditor(TypeInfo(TDarkControlBorderStyle), TMetaDarkStyle, 'ControlBorderStyle',
    TNativeStylePropertyEditor);
end;

end.
