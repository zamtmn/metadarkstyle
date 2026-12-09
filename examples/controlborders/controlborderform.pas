unit ControlBorderForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, StdCtrls, ComCtrls, Spin;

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
  Folder := Folders.Items.Add(nil, 'Projects');
  Folders.Items.AddChild(Folder, 'Examples');
  Folder.Expand(False);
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
