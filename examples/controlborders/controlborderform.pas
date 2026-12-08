unit ControlBorderForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, StdCtrls, ComCtrls, Spin, Grids, Menus;

type
  TMainForm = class(TForm)
    BorderStyleLabel: TLabel;
    BorderStyleList: TComboBox;
    ApplyButton: TButton;
    TextEdit: TEdit;
    IntegerEdit: TSpinEdit;
    DecimalEdit: TFloatSpinEdit;
    Memo: TMemo;
    Items: TListBox;
    Files: TListView;
    Folders: TTreeView;
    ScrollBox: TScrollBox;
    ScrollBoxLabel: TLabel;
    EmptyList: TListBox;
    ReadOnlyCombo: TComboBox;
    EditableCombo: TComboBox;
    BorderlessEdit: TEdit;
    Tabs: TTabControl;
    Grid: TStringGrid;
    Indicators: TGroupBox;
    CheckBox: TCheckBox;
    RadioButton: TRadioButton;
    DisabledCheckBox: TCheckBox;
    MainMenu: TMainMenu;
    ViewMenu: TMenuItem;
    LayoutMenu: TMenuItem;
    ResetItem: TMenuItem;
    DisabledItem: TMenuItem;
    procedure ApplyButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  end;

var
  MainForm: TMainForm;

implementation

uses
  SysUtils, LazUTF8, UTF8Process;

{$R *.lfm}

procedure TMainForm.FormCreate(Sender: TObject);
var
  Folder: TTreeNode;
begin
  Files.Items.Add.Caption := 'notes.txt';
  Files.Items.Add.Caption := 'settings.ini';
  Files.Items[0].Selected := True;
  Folder := Folders.Items.Add(nil, 'Projects');
  Folders.Items.AddChild(Folder, 'Examples');
  Folder.Expand(False);
  Folders.Selected := Folder.GetFirstChild;
  Grid.Cells[0, 0] := 'Name';
  Grid.Cells[1, 0] := 'Type';
  Grid.Cells[0, 1] := 'notes.txt';
  Grid.Cells[1, 1] := 'Text';
end;

procedure TMainForm.ApplyButtonClick(Sender: TObject);
var
  Demo: TProcessUTF8;
begin
  Demo := TProcessUTF8.Create(nil);
  try
    Demo.Executable := ParamStrUTF8(0);
    Demo.Parameters.Add(IntToStr(BorderStyleList.ItemIndex));
    Demo.Execute;
  finally
    Demo.Free;
  end;
  Close;
end;

end.
