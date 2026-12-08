program PopupBorderDemo;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, SysUtils, uDarkStyleParams, uDarkStyleSchemes, uMetaDarkStyle,
  PopupForm;

{$R *.res}

var
  Scheme: TDSColors;
  StyleIndex: Integer;

begin
  Scheme := DefaultDark;
  StyleIndex := StrToIntDef(ParamStr(1), Ord(pmbScheme));
  if (StyleIndex < Ord(Low(TPopupMenuBorderSetting))) or
     (StyleIndex > Ord(High(TPopupMenuBorderSetting))) then
    StyleIndex := Ord(pmbScheme);
  ApplyStyleOverrides(Scheme, bisScheme, mcmScheme, cbrsDefault,
    TPopupMenuBorderSetting(StyleIndex));
  ApplyMetaDarkStyle(Scheme, pamForceDark);
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  MainForm.StyleList.ItemIndex := StyleIndex;
  Application.Run;
end.
