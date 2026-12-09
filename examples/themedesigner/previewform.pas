unit PreviewForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, StdCtrls, ComCtrls, ExtCtrls, Menus, Grids, Spin;

type
  TThemePreviewForm = class(TForm)
    ToolBar: TToolBar;
    PreviewTool, DisabledTool: TToolButton;
    Status: TStatusBar;
    Pages: TPageControl;
    InputsTab, ListsTab: TTabSheet;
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
    MenuBar: TMainMenu;
    ViewMenu, ToolsMenu, SettingsMenu, LayoutItem, DisabledItem: TMenuItem;
    ContextMenu: TPopupMenu;
    PreviewItem, DisabledContextItem: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure AlertClick(Sender: TObject);
  end;

var
  ThemePreviewForm: TThemePreviewForm;

implementation

uses
  Dialogs;

{$R *.lfm}

procedure TThemePreviewForm.FormCreate(Sender: TObject);
var
  Folder: TTreeNode;
  Item: TListItem;
begin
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

procedure TThemePreviewForm.AlertClick(Sender: TObject);
begin
  MessageDlg('Preview the colors used by a message dialog.', mtInformation, [mbOK], 0);
end;

end.
