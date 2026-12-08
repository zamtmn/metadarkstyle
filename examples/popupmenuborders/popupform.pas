unit PopupForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, StdCtrls, Menus;

type
  TMainForm = class(TForm)
    StyleList: TComboBox;
    StyleLabel: TLabel;
    ApplyButton: TButton;
    MenuBar: TMainMenu;
    HelpMenu: TMenuItem;
    HelpTopics: TMenuItem;
    MoreMenu: TMenuItem;
    AboutItem: TMenuItem;
    AdvancedMenu: TMenuItem;
    DiagnosticsItem: TMenuItem;
    ContextMenu: TPopupMenu;
    ContextOpen: TMenuItem;
    ContextClose: TMenuItem;
    procedure ApplyButtonClick(Sender: TObject);
  end;

var
  MainForm: TMainForm;

implementation

uses
  SysUtils, LazUTF8, UTF8Process;

{$R *.lfm}

procedure TMainForm.ApplyButtonClick(Sender: TObject);
var
  Demo: TProcessUTF8;
begin
  if StyleList.ItemIndex < 0 then Exit;
  Demo := TProcessUTF8.Create(nil);
  try
    Demo.Executable := ParamStrUTF8(0);
    Demo.Parameters.Add(IntToStr(StyleList.ItemIndex));
    Demo.Execute;
  finally
    Demo.Free;
  end;
  Close;
end;

end.
