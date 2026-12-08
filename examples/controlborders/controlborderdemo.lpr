program ControlBorderDemo;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, SysUtils, uDarkStyleParams, uDarkStyleSchemes,
  uMetaDarkStyle, ControlBorderForm;

{$R *.res}

var
  Scheme: TDSColors;
  StyleIndex: Integer;

begin
  Scheme := DefaultDark;
  StyleIndex := StrToIntDef(ParamStr(1), Ord(cbrsDefault));
  if (StyleIndex < Ord(Low(TDarkControlBorderStyle))) or
     (StyleIndex > Ord(High(TDarkControlBorderStyle))) then
    StyleIndex := Ord(cbrsDefault);
  ApplyStyleOverrides(Scheme, bisScheme, mcmScheme,
    TDarkControlBorderStyle(StyleIndex), pmbScheme);

  ApplyMetaDarkStyle(Scheme, pamForceDark);
  Application.Scaled := True;
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  MainForm.BorderStyleList.ItemIndex := StyleIndex;
  Application.Run;
end.
