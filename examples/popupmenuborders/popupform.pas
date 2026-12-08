unit PopupForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, Forms, StdCtrls, Menus, uDarkStyleParams, uDarkStyleSchemes,
  uWin32WidgetSetDark;

type
  TMainForm = class(TForm)
    StyleList: TComboBox;
    StyleLabel: TLabel;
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
    procedure StyleListChange(Sender: TObject);
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

procedure TMainForm.StyleListChange(Sender: TObject);
const
  BorderStyles: array[0..2] of TPopupMenuBorderStyle =
    (pmbsPalette, pmbsNative, pmbsNone);
var
  Scheme: TDSColors;
begin
  if StyleList.ItemIndex < 0 then Exit;
  Scheme := DefaultDark;
  Scheme.DrawControl.PopupMenuBorderStyle := BorderStyles[StyleList.ItemIndex];
  SetColorsScheme(Scheme);
end;

end.
