{
@author(Andrey Zubarev <zamtmn@yandex.ru>) 
}

unit uMetaDarkStyle;
{$mode objfpc}{$H+}

interface

{$IFDEF WINDOWS}
uses
    {IF DEFINED(LCLQT5)}
      uDarkStyle,
    {ENDIF}
    uDarkStyleParams,
    {$IFDEF LCLWIN32}
    uWin32WidgetSetDark,
    {$ENDIF}
    uDarkStyleSchemesLoader;
{$ENDIF}

{$IFDEF WINDOWS}
procedure ApplyMetaDarkStyle(const CS:TDSColors); overload;
procedure ApplyMetaDarkStyle(const CS:TDSColors; Mode:TPreferredAppMode); overload;
{$ENDIF}
procedure MetaDarkFormChanged(Form: TObject);

implementation

{$IFDEF WINDOWS}
var
  StyleInitialized: Boolean;

procedure ApplyMetaDarkStyle(const CS:TDSColors);
begin
  ApplyMetaDarkStyle(CS, PreferredAppMode);
end;

procedure ApplyMetaDarkStyle(const CS:TDSColors; Mode:TPreferredAppMode);
begin
  if StyleInitialized then Exit;
  StyleInitialized:=True;
  PreferredAppMode:=Mode;
  InitDarkMode;
  Initialize(CS);
  ApplyDarkStyle;
end;
{$ENDIF}

procedure MetaDarkFormChanged(Form: TObject);
begin
  {$IFDEF LCLWIN32}DarkFormChanged(Form);{$ENDIF}
end;
end.
