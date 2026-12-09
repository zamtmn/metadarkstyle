unit DesignerForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, Controls, Graphics, StdCtrls, ComCtrls, ExtCtrls, Dialogs,
  Grids, UTF8Process, uDarkStyleParams, uControlBordersFrame;

type
  TThemeDesignerForm = class(TForm)
    FileBar, ColorBar: TPanel;
    PresetList, ControlBorderList, PopupBorderList, ExpandSignList, TabSurfaceList: TComboBox;
    BordersTab: TTabSheet;
    BorderScroll: TScrollBox;
    BorderDefaults: TPanel;
    BorderSettings: TControlBordersFrame;
    NewButton, OpenButton, SaveButton, CloneButton, PreviewButton: TButton;
    PickButton: TButton;
    Pages: TPageControl;
    ColorsTab, ControlsTab: TTabSheet;
    ColorsGrid: TStringGrid;
    HexEdit: TEdit;
    HexLabel, ControlBorderLabel, PopupBorderLabel, ExpandSignLabel: TLabel;
    TabSurfaceLabel: TLabel;
    ScrollbarsCheck, PushButtonsCheck, ComboBoxesCheck, TreeViewsCheck: TCheckBox;
    IndicatorsCheck, BoldCheck, TreeSelectionCheck, LegacyBordersCheck: TCheckBox;
    OpenDialog: TOpenDialog;
    SaveDialog: TSaveDialog;
    ColorDialog: TColorDialog;
    PreviewUpdateTimer: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure NewClick(Sender: TObject);
    procedure OpenClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    procedure CloneClick(Sender: TObject);
    procedure PreviewClick(Sender: TObject);
    procedure PickClick(Sender: TObject);
    procedure HexEditingDone(Sender: TObject);
    procedure HexChanged(Sender: TObject);
    procedure PreviewUpdate(Sender: TObject);
    procedure ColorsGridSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
    procedure ColorsGridDblClick(Sender: TObject);
    procedure ColorsGridDrawCell(Sender: TObject; ACol, ARow: Integer; ARect: TRect;
      AState: TGridDrawState);
    procedure OptionsChanged(Sender: TObject);
    procedure BordersChanged(Sender: TObject);
  private
    FScheme: TDSColors;
    FFileName, FPreviewFile: string;
    FUpdating, FModified: Boolean;
    FPreview: TProcessUTF8;
    procedure ShowScheme;
    function CommitHex: Boolean;
    procedure SetHexText(const Value: string);
    procedure UpdatePaletteColor(Index: Integer; AColor: TColor; UpdateEdit: Boolean = True);
    procedure SetModified(Value: Boolean);
    function CanReplace: Boolean;
    function Save(Cloning: Boolean): Boolean;
    procedure ClosePreview;
    procedure SchedulePreviewUpdate;
  public
    procedure OpenTheme(const FileName: string);
  end;

var
  ThemeDesignerForm: TThemeDesignerForm;

implementation

uses
  SysUtils, LCLType, LazUTF8, LazFileUtils, uDarkStyleSchemes,
  uDarkStyleSchemesAdditional, ThemeScheme;

{$R *.lfm}

procedure TThemeDesignerForm.FormCreate(Sender: TObject);
begin
  ColorsGrid.RowCount := Length(ThemeColorNames) + 1;
  ColorsGrid.Cells[0, 0] := 'Color';
  ColorsGrid.Cells[1, 0] := 'Palette entry';
  ColorsGrid.Cells[2, 0] := 'Value';
  ColorsGrid.Cells[3, 0] := 'Sample';
  FScheme := DefaultDark;
  ShowScheme;
  SetModified(False);
end;

procedure TThemeDesignerForm.FormDestroy(Sender: TObject);
begin
  ClosePreview;
end;

procedure TThemeDesignerForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := CanReplace;
end;

procedure TThemeDesignerForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Shift = [ssCtrl] then
    case Key of
      VK_N: NewClick(Sender);
      VK_O: OpenClick(Sender);
      VK_S: SaveClick(Sender);
      else Exit;
    end
  else if (Shift = [ssCtrl, ssShift]) and (Key = VK_S) then
    CloneClick(Sender)
  else if (Shift = []) and (Key = VK_F5) then
    PreviewClick(Sender)
  else
    Exit;
  Key := 0;
end;

procedure TThemeDesignerForm.ShowScheme;
var
  Index: Integer;
begin
  FUpdating := True;
  try
    for Index := Low(ThemeColorNames) to High(ThemeColorNames) do
    begin
      ColorsGrid.Cells[0, Index + 1] := ThemeColorLabels[Index];
      ColorsGrid.Cells[1, Index + 1] := ThemeColorNames[Index];
      ColorsGrid.Cells[2, Index + 1] := ColorHex(FScheme.SysColor[Index]);
    end;
    HexEdit.Text := ColorHex(FScheme.SysColor[ColorsGrid.Row - 1]);
    with FScheme.DrawControl do
    begin
      ScrollbarsCheck.Checked := CustomDrawScrollbars;
      PushButtonsCheck.Checked := CustomDrawPushButtons;
      ComboBoxesCheck.Checked := CustomDrawComboBoxs;
      TreeViewsCheck.Checked := CustomDrawTreeViews;
      IndicatorsCheck.Checked := CustomDrawCheckBoxRadioButtons;
      BoldCheck.Checked := BoldCheckBoxMark;
      BoldCheck.Enabled := not CustomDrawCheckBoxRadioButtons;
      TreeSelectionCheck.Checked := TreeViewDisableHideSelection;
      if ControlBorderStyle = cbrsOriginal then
        ControlBorderList.ItemIndex := Ord(cbrsDefault)
      else
        ControlBorderList.ItemIndex := Ord(ControlBorderStyle);
      PopupBorderList.ItemIndex := Ord(PopupMenuBorderStyle);
      TabSurfaceList.ItemIndex := Ord(TabSurfaceStyle);
      LegacyBordersCheck.Checked := BorderStyleOverride;
      if TreeViewExpandSignOverride then
        ExpandSignList.ItemIndex := Ord(TreeViewExpandSignValue) + 1
      else
        ExpandSignList.ItemIndex := 0;
    end;
    BorderSettings.Styles := FScheme.DrawControl.ControlBorders;
  finally
    FUpdating := False;
  end;
  ColorsGrid.Invalidate;
  SchedulePreviewUpdate;
end;

procedure TThemeDesignerForm.SetModified(Value: Boolean);
begin
  FModified := Value;
  if FFileName = '' then
    Caption := 'Untitled - MetaDarkStyle Theme Designer'
  else
    Caption := ExtractFileName(FFileName) + ' - MetaDarkStyle Theme Designer';
  if FModified then Caption := '*' + Caption;
end;

function TThemeDesignerForm.CanReplace: Boolean;
begin
  if not CommitHex then Exit(False);
  if not FModified then Exit(True);
  case MessageDlg('Save changes to this theme?', mtConfirmation, mbYesNoCancel, 0) of
    mrYes: Result := Save(False);
    mrNo: Result := True;
    else Result := False;
  end;
end;

procedure TThemeDesignerForm.NewClick(Sender: TObject);
begin
  if not CanReplace then Exit;
  if PresetList.ItemIndex = 1 then
  begin
    LoadLResources;
    FScheme := GetScheme('CustomDark');
  end
  else
    FScheme := DefaultDark;
  FFileName := '';
  ShowScheme;
  SetModified(False);
end;

procedure TThemeDesignerForm.OpenTheme(const FileName: string);
var
  Scheme: TDSColors;
begin
  try
    Scheme := LoadTheme(FileName);
    FScheme := Scheme;
    FFileName := FileName;
    ShowScheme;
    SetModified(False);
  except
    on E: Exception do MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TThemeDesignerForm.OpenClick(Sender: TObject);
begin
  if OpenDialog.Execute and CanReplace then
    OpenTheme(OpenDialog.FileName);
end;

function TThemeDesignerForm.Save(Cloning: Boolean): Boolean;
var
  FileName: string;
  OriginalOptions: TOpenOptions;
begin
  Result := False;
  if not CommitHex then Exit;
  FileName := FFileName;
  if Cloning or (FileName = '') then
  begin
    OriginalOptions := SaveDialog.Options;
    if Cloning then
    begin
      SaveDialog.Title := 'Clone theme';
      if FileName = '' then FileName := 'Untitled';
      SaveDialog.FileName := ChangeFileExt(FileName, '') + ' copy.darkstylecolors';
      SaveDialog.Options := OriginalOptions - [ofOverwritePrompt];
    end
    else
    begin
      SaveDialog.Title := 'Save theme';
      SaveDialog.FileName := FileName;
    end;
    try
      if not SaveDialog.Execute then Exit;
    finally
      SaveDialog.Options := OriginalOptions;
    end;
    FileName := SaveDialog.FileName;
    if ExtractFileExt(FileName) = '' then FileName := FileName + '.darkstylecolors';
  end;
  if Cloning and FileExistsUTF8(FileName) then
  begin
    MessageDlg('Choose a new file name for the copy.', mtError, [mbOK], 0);
    Exit;
  end;
  try
    SaveTheme(FileName, FScheme, not Cloning);
    FFileName := FileName;
    SetModified(False);
    Result := True;
  except
    on E: Exception do MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TThemeDesignerForm.SaveClick(Sender: TObject);
begin
  Save(False);
end;

procedure TThemeDesignerForm.CloneClick(Sender: TObject);
begin
  Save(True);
end;

procedure TThemeDesignerForm.ClosePreview;
begin
  PreviewUpdateTimer.Enabled := False;
  if Assigned(FPreview) then
  begin
    if FPreview.Running then
    begin
      FPreview.Terminate(0);
      FPreview.WaitOnExit(500);
    end;
    FreeAndNil(FPreview);
  end;
  if FPreviewFile <> '' then
  begin
    DeleteFileUTF8(FPreviewFile);
    FPreviewFile := '';
  end;
end;

procedure TThemeDesignerForm.SchedulePreviewUpdate;
begin
  if not Assigned(FPreview) then Exit;
  PreviewUpdateTimer.Enabled := False;
  PreviewUpdateTimer.Enabled := True;
end;

procedure TThemeDesignerForm.PreviewUpdate(Sender: TObject);
begin
  PreviewUpdateTimer.Enabled := False;
  if not Assigned(FPreview) then Exit;
  if not FPreview.Running then
  begin
    ClosePreview;
    Exit;
  end;
  try
    SaveTheme(FPreviewFile, FScheme);
  except
    on E: Exception do MessageDlg(E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TThemeDesignerForm.PreviewClick(Sender: TObject);
var
  Id: TGUID;
begin
  if not CommitHex then Exit;
  if Assigned(FPreview) and FPreview.Running then
  begin
    PreviewUpdate(Sender);
    Exit;
  end;
  ClosePreview;
  try
    if CreateGUID(Id) <> 0 then
      raise Exception.Create('Could not create a preview file name.');
    FPreviewFile := IncludeTrailingPathDelimiter(GetTempDir) + 'mds-' +
      GUIDToString(Id) + '.darkstylecolors';
    SaveTheme(FPreviewFile, FScheme);
    FPreview := TProcessUTF8.Create(nil);
    FPreview.Executable := ParamStrUTF8(0);
    FPreview.Parameters.Add('--preview');
    FPreview.Parameters.Add(FPreviewFile);
    FPreview.Execute;
  except
    on E: Exception do
    begin
      ClosePreview;
      MessageDlg(E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TThemeDesignerForm.SetHexText(const Value: string);
var
  WasUpdating: Boolean;
begin
  WasUpdating := FUpdating;
  FUpdating := True;
  try
    HexEdit.Text := Value;
  finally
    FUpdating := WasUpdating;
  end;
end;

procedure TThemeDesignerForm.UpdatePaletteColor(Index: Integer; AColor: TColor;
  UpdateEdit: Boolean);
var
  Value: string;
begin
  if FScheme.SysColor[Index] <> AColor then
  begin
    FScheme.SysColor[Index] := AColor;
    SetModified(True);
    SchedulePreviewUpdate;
    ColorsGrid.Invalidate;
  end;
  Value := ColorHex(AColor);
  if UpdateEdit then SetHexText(Value);
  ColorsGrid.Cells[2, Index + 1] := Value;
end;

procedure TThemeDesignerForm.PickClick(Sender: TObject);
begin
  ColorDialog.Color := FScheme.SysColor[ColorsGrid.Row - 1];
  if ColorDialog.Execute then
    UpdatePaletteColor(ColorsGrid.Row - 1, ColorDialog.Color);
end;

function TThemeDesignerForm.CommitHex: Boolean;
var
  Value: TColor;
begin
  Result := TryHexColor(HexEdit.Text, Value);
  if Result then
    UpdatePaletteColor(ColorsGrid.Row - 1, Value)
  else
  begin
    SetHexText(ColorHex(FScheme.SysColor[ColorsGrid.Row - 1]));
    MessageDlg('Enter a color as six hexadecimal digits, such as #3080CC.',
      mtError, [mbOK], 0);
  end;
end;

procedure TThemeDesignerForm.HexEditingDone(Sender: TObject);
begin
  if not FUpdating then CommitHex;
end;

procedure TThemeDesignerForm.HexChanged(Sender: TObject);
var
  Value: TColor;
begin
  if not FUpdating and not (csLoading in ComponentState) and
     (ColorsGrid.Row > 0) and TryHexColor(HexEdit.Text, Value) then
    UpdatePaletteColor(ColorsGrid.Row - 1, Value, False);
end;

procedure TThemeDesignerForm.ColorsGridSelectCell(Sender: TObject; ACol, ARow: Integer;
  var CanSelect: Boolean);
begin
  CanSelect := ARow > 0;
  if CanSelect and not FUpdating then
    SetHexText(ColorHex(FScheme.SysColor[ARow - 1]));
end;

procedure TThemeDesignerForm.ColorsGridDblClick(Sender: TObject);
begin
  if ColorsGrid.MouseToCell(ColorsGrid.ScreenToClient(Mouse.CursorPos)).Y > 0 then
    PickClick(Sender);
end;

procedure TThemeDesignerForm.ColorsGridDrawCell(Sender: TObject; ACol, ARow: Integer;
  ARect: TRect; AState: TGridDrawState);
begin
  if (ACol <> 3) or (ARow = 0) then Exit;
  ARect.Inflate(-8, -4);
  ColorsGrid.Canvas.Brush.Color := FScheme.SysColor[ARow - 1];
  ColorsGrid.Canvas.FillRect(ARect);
  ColorsGrid.Canvas.Brush.Color := clActiveBorder;
  ColorsGrid.Canvas.FrameRect(ARect);
end;

procedure TThemeDesignerForm.OptionsChanged(Sender: TObject);
begin
  if FUpdating or (csLoading in ComponentState) then Exit;
  with FScheme.DrawControl do
  begin
    CustomDrawScrollbars := ScrollbarsCheck.Checked;
    CustomDrawPushButtons := PushButtonsCheck.Checked;
    CustomDrawComboBoxs := ComboBoxesCheck.Checked;
    CustomDrawTreeViews := TreeViewsCheck.Checked;
    CustomDrawCheckBoxRadioButtons := IndicatorsCheck.Checked;
    BoldCheckBoxMark := BoldCheck.Checked;
    BoldCheck.Enabled := not CustomDrawCheckBoxRadioButtons;
    TreeViewDisableHideSelection := TreeSelectionCheck.Checked;
    ControlBorderStyle := TDarkControlBorderStyle(ControlBorderList.ItemIndex);
    PopupMenuBorderStyle := TPopupMenuBorderStyle(PopupBorderList.ItemIndex);
    TabSurfaceStyle := TTabSurfaceStyle(TabSurfaceList.ItemIndex);
    BorderStyleOverride := LegacyBordersCheck.Checked;
    TreeViewExpandSignOverride := ExpandSignList.ItemIndex > 0;
    if TreeViewExpandSignOverride then
      TreeViewExpandSignValue := TTreeViewExpandSignType(ExpandSignList.ItemIndex - 1);
  end;
  SetModified(True);
  SchedulePreviewUpdate;
end;

procedure TThemeDesignerForm.BordersChanged(Sender: TObject);
begin
  if FUpdating or (csLoading in ComponentState) then Exit;
  FScheme.DrawControl.ControlBorders := BorderSettings.Styles;
  SetModified(True);
  SchedulePreviewUpdate;
end;

end.
