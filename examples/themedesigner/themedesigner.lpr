program ThemeDesigner;

{$mode objfpc}{$H+}

uses
  Interfaces, Forms, Dialogs, SysUtils, LazUTF8, uDarkStyleParams,
  uDarkStyleSchemes, uMetaDarkStyle, ThemeScheme, DesignerForm, PreviewForm;

{$R *.res}

var
  Scheme: TDSColors;

begin
  Application.Scaled := True;
  if (ParamCount = 2) and (ParamStr(1) = '--preview') then
  begin
    try
      Scheme := LoadTheme(ParamStrUTF8(2));
    except
      on E: Exception do
      begin
        Application.Initialize;
        MessageDlg(E.Message, mtError, [mbOK], 0);
        Halt(1);
      end;
    end;
    ApplyMetaDarkStyle(Scheme, pamForceDark);
    Application.Initialize;
    Application.CreateForm(TThemePreviewForm, ThemePreviewForm);
  end
  else
  begin
    ApplyMetaDarkStyle(DefaultDark, pamAllowDark);
    Application.Initialize;
    Application.CreateForm(TThemeDesignerForm, ThemeDesignerForm);
    if ParamCount = 1 then
      ThemeDesignerForm.OpenTheme(ParamStrUTF8(1));
  end;
  Application.Run;
end.
