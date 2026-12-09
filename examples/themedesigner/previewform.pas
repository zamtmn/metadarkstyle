unit PreviewForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, Forms, StdCtrls, ComCtrls, ExtCtrls, Menus, Grids, Spin,
  Graphics, uDarkStyleParams;

type
  TThemePreviewForm = class(TForm)
    ToolBar: TToolBar;
    PreviewTool, DisabledTool: TToolButton;
    Status: TStatusBar;
    Pages: TPageControl;
    InputsTab, ListsTab, ContainersTab: TTabSheet;
    Inputs: TGroupBox;
    Indicators: TGroupBox;
    SearchEdit: TEdit;
    DisabledEdit: TEdit;
    ReadOnlyCombo, EditableCombo: TComboBox;
    Notes: TMemo;
    AlertButton: TButton;
    NumberEdit: TSpinEdit;
    CheckedBox, MixedBox, DisabledBox: TCheckBox;
    SelectedRadio, UnselectedRadio: TRadioButton;
    Slider: TTrackBar;
    FileList: TListView;
    FolderTree: TTreeView;
    OptionsList: TListBox;
    SampleGrid: TStringGrid;
    SampleScrollBox: TScrollBox;
    ScrollBoxLabel: TLabel;
    SamplePanel: TPanel;
    MenuBar: TMainMenu;
    ViewMenu, ToolsMenu, SettingsMenu, LayoutItem, DisabledItem: TMenuItem;
    ContextMenu: TPopupMenu;
    PreviewItem, DisabledContextItem: TMenuItem;
    ThemeWatchTimer: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure AlertClick(Sender: TObject);
    procedure RefreshTheme(Sender: TObject);
  private
    FThemeFile, FThemeSource: string;
    FScheme: TDSColors;
    FGridBorder: TBorderStyle;
    FGridBorderColor: TColor;
    FExpandSign: TTreeViewExpandSignType;
    procedure ApplyTheme(const Scheme: TDSColors);
  public
    procedure WatchTheme(const FileName, Source: string; const Scheme: TDSColors);
  end;

var
  ThemePreviewForm: TThemePreviewForm;

implementation

uses
  SysUtils, Dialogs, LCLType, Windows, JwaWinUser, CommCtrl,
  ThemeScheme, uMetaDarkStyle, uWin32WidgetSetDark;

{$R *.lfm}

procedure TThemePreviewForm.FormCreate(Sender: TObject);
var
  Folder: TTreeNode;
  Item: TListItem;
begin
  FGridBorder := SampleGrid.BorderStyle;
  FGridBorderColor := SampleGrid.BorderColor;
  FExpandSign := FolderTree.ExpandSignType;
  Folder := FolderTree.Items.Add(nil, 'Projects');
  FolderTree.Selected := FolderTree.Items.AddChild(Folder, 'Examples');
  FolderTree.Items.AddChild(Folder, 'Themes');
  Folder.Expand(False);

  Item := FileList.Items.Add;
  Item.Caption := 'notes.txt';
  Item.SubItems.Add('Text document');
  Item.Selected := True;
  Item := FileList.Items.Add;
  Item.Caption := 'custom.darkstylecolors';
  Item.SubItems.Add('Theme');

  SampleGrid.Cells[0, 0] := 'Name';
  SampleGrid.Cells[1, 0] := 'Type';
  SampleGrid.Cells[0, 1] := 'notes.txt';
  SampleGrid.Cells[1, 1] := 'Text document';
end;

procedure TThemePreviewForm.WatchTheme(const FileName, Source: string; const Scheme: TDSColors);
begin
  FThemeFile := FileName;
  FThemeSource := Source;
  FScheme := Scheme;
  ThemeWatchTimer.Enabled := True;
end;

procedure TThemePreviewForm.RefreshTheme(Sender: TObject);
var
  Source: string;
  GUI: TGuiThreadInfo;
  Scheme: TDSColors;
begin
  if Application.ModalLevel > 0 then Exit;
  GUI.cbSize := SizeOf(GUI);
  if GetGUIThreadInfo(GetCurrentThreadId, GUI) and
     ((GUI.hwndCapture <> 0) or
       (GUI.flags and (GUI_INMENUMODE or GUI_POPUPMENUMODE or GUI_INMOVESIZE) <> 0)) then Exit;
  try
    Source := ReadThemeSource(FThemeFile);
    if Source = FThemeSource then Exit;
    FThemeSource := Source;
    Scheme := ParseTheme(FThemeFile, Source);
  except
    on E: EFOpenError do Exit;
    on E: EConvertError do Exit;
  end;
  ApplyTheme(Scheme);
end;

procedure TThemePreviewForm.ApplyTheme(const Scheme: TDSColors);

  function BorderChanged(Kind: TControlBorderKind): Boolean;
  var
    Style: TDarkControlBorderStyle;
  begin
    Style := ControlBorderFor(Scheme.DrawControl, Kind);
    Result := (Style <> ControlBorderFor(FScheme.DrawControl, Kind)) or
      ((Style = cbrsDefault) and
       (Scheme.DrawControl.BorderStyleOverride <> FScheme.DrawControl.BorderStyleOverride));
  end;

  procedure RecreateControls(const Samples: array of TWinControl);
  var
    Sample: TWinControl;
  begin
    for Sample in Samples do
      if Sample.HandleAllocated then
        RecreateWnd(Sample);
  end;

begin
  if not IsDarkModeEnabled then Exit;
  SetColorsScheme(Scheme);

  if BorderChanged(cbkEdit) then RecreateControls([SearchEdit, DisabledEdit]);
  if BorderChanged(cbkSpinEdit) then RecreateControls([NumberEdit]);
  if BorderChanged(cbkMemo) then RecreateControls([Notes]);
  if BorderChanged(cbkTreeView) then RecreateControls([FolderTree]);
  if BorderChanged(cbkListView) then RecreateControls([FileList]);
  if BorderChanged(cbkListBox) then RecreateControls([OptionsList]);
  if BorderChanged(cbkScrollBox) then RecreateControls([SampleScrollBox]);
  if BorderChanged(cbkOther) then RecreateControls([SamplePanel]);
  if BorderChanged(cbkGrid) then
  begin
    SampleGrid.BorderStyle := FGridBorder;
    SampleGrid.BorderColor := FGridBorderColor;
    RecreateControls([SampleGrid]);
  end;
  if BorderChanged(cbkComboList) or
     (Scheme.DrawControl.CustomDrawComboBoxs <> FScheme.DrawControl.CustomDrawComboBoxs) then
    RecreateControls([ReadOnlyCombo, EditableCombo]);

  with Scheme do
  begin
    Color := SysColor[COLOR_FORM];
    Font.Color := SysColor[COLOR_BTNTEXT];
    Slider.Color := SysColor[COLOR_BTNFACE];
    ReadOnlyCombo.Color := SysColor[COLOR_BTNFACE];
    EditableCombo.Color := SysColor[COLOR_BTNFACE];
    ReadOnlyCombo.Font.Color := Font.Color;
    EditableCombo.Font.Color := Font.Color;
    Notes.Color := SysColor[COLOR_WINDOW];
    Notes.Font.Color := SysColor[COLOR_WINDOWTEXT];
    OptionsList.Color := Notes.Color;
    OptionsList.Font.Color := Notes.Font.Color;
    FolderTree.Color := Notes.Color;
    FolderTree.TreeLineColor := SysColor[COLOR_GRAYTEXT];
    FolderTree.ExpandSignColor := FolderTree.TreeLineColor;
    if DrawControl.TreeViewExpandSignOverride then
      FolderTree.ExpandSignType := DrawControl.TreeViewExpandSignValue
    else
      FolderTree.ExpandSignType := FExpandSign;
    if FileList.HandleAllocated then
    begin
      ListView_SetBkColor(FileList.Handle, SysColor[COLOR_WINDOW]);
      ListView_SetTextBkColor(FileList.Handle, SysColor[COLOR_WINDOW]);
      ListView_SetTextColor(FileList.Handle, SysColor[COLOR_WINDOWTEXT]);
    end;
  end;
  if Scheme.SysColor[COLOR_MENU] <> FScheme.SysColor[COLOR_MENU] then
    MetaDarkFormChanged(Self);
  FScheme := Scheme;
  RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_ERASE or RDW_FRAME or RDW_ALLCHILDREN);
end;

procedure TThemePreviewForm.AlertClick(Sender: TObject);
begin
  MessageDlg('Preview the colors used by a message dialog.', mtInformation, [mbOK], 0);
end;

end.
