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
  if (StyleIndex >= Ord(Low(TDarkControlBorderStyle))) and
     (StyleIndex <= Ord(High(TDarkControlBorderStyle))) then
    Scheme.DrawControl.ControlBorderStyle := TDarkControlBorderStyle(StyleIndex);

  PreferredAppMode := pamForceDark;
  ApplyMetaDarkStyle(Scheme);
  Application.Scaled := True;
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  MainForm.BorderStyleList.ItemIndex := Ord(Scheme.DrawControl.ControlBorderStyle);
  Application.Run;
end.
