program PopupBorderDemo;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, uDarkStyleParams, uDarkStyleSchemes, uMetaDarkStyle,
  PopupForm;

{$R *.res}

begin
  PreferredAppMode := pamForceDark;
  ApplyMetaDarkStyle(DefaultDark);
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
