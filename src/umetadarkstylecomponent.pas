unit uMetaDarkStyleComponent;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, uDarkStyleParams;

type
  TMetaDarkStyleScheme = (mdsDark, mdsWhite, mdsCustomDark);
  TMetaDarkStyleCheckMark = (mcmScheme, mcmRegular, mcmBold);

  TMetaDarkStyle = class(TComponent)
  private
    FEnabled: Boolean;
    FAppMode: TPreferredAppMode;
    FColorScheme: TMetaDarkStyleScheme;
    FSchemeFile: TFileName;
    FButtonIndicatorStyle: TButtonIndicatorStyle;
    FCheckMark: TMetaDarkStyleCheckMark;
    FControlBorderStyle: TDarkControlBorderStyle;
    FPopupMenuBorderStyle: TPopupMenuBorderSetting;
  protected
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Apply;
  published
    property Enabled: Boolean read FEnabled write FEnabled default True;
    property AppMode: TPreferredAppMode read FAppMode write FAppMode default pamAllowDark;
    property ColorScheme: TMetaDarkStyleScheme read FColorScheme write FColorScheme default mdsDark;
    property SchemeFile: TFileName read FSchemeFile write FSchemeFile;
    property ButtonIndicatorStyle: TButtonIndicatorStyle read FButtonIndicatorStyle
      write FButtonIndicatorStyle default bisScheme;
    property CheckMark: TMetaDarkStyleCheckMark read FCheckMark write FCheckMark default mcmScheme;
    property ControlBorderStyle: TDarkControlBorderStyle read FControlBorderStyle
      write FControlBorderStyle default cbrsDefault;
    property PopupMenuBorderStyle: TPopupMenuBorderSetting read FPopupMenuBorderStyle
      write FPopupMenuBorderStyle default pmbScheme;
  end;

procedure Register;

implementation

{$IFDEF LCLWin32}
uses
  LazFileUtils, LazLoggerBase, LazUTF8, uDarkStyleSchemes, uDarkStyleSchemesLoader,
  uDarkStyleSchemesAdditional, uMetaDarkStyle;
{$ENDIF}

constructor TMetaDarkStyle.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FEnabled := True;
  FAppMode := pamAllowDark;
end;

procedure TMetaDarkStyle.Loaded;
begin
  inherited Loaded;
  Apply;
end;

procedure TMetaDarkStyle.Apply;
{$IFDEF LCLWin32}
var
  Scheme, FileScheme: TDSColors;
  Filename: string;
{$ENDIF}
begin
{$IFDEF LCLWin32}
  if not Enabled or (csDesigning in ComponentState) then Exit;

  case ColorScheme of
    mdsDark: Scheme := DefaultDark;
    mdsWhite: Scheme := DefaultWhite;
    mdsCustomDark:
      begin
        LoadLResources;
        Scheme := GetScheme('CustomDark');
      end;
  end;

  if SchemeFile <> '' then
  begin
    Filename := SchemeFile;
    if not FilenameIsAbsolute(Filename) then
      Filename := ExtractFilePath(ParamStrUTF8(0)) + Filename;
    try
      if ParseColorsFile(Filename, FileScheme) then
        Scheme := FileScheme;
    except
      on E: EFOpenError do DebugLn(E.Message);
    end;
  end;

  case ButtonIndicatorStyle of
    bisWindows: Scheme.DrawControl.CustomDrawCheckBoxRadioButtons := False;
    bisMetaDarkStyle: Scheme.DrawControl.CustomDrawCheckBoxRadioButtons := True;
  end;
  if CheckMark <> mcmScheme then
    Scheme.DrawControl.BoldCheckBoxMark := CheckMark = mcmBold;
  if ControlBorderStyle <> cbrsDefault then
    Scheme.DrawControl.ControlBorderStyle := ControlBorderStyle;
  case PopupMenuBorderStyle of
    pmbNative: Scheme.DrawControl.PopupMenuBorderStyle := pmbsNative;
    pmbPalette: Scheme.DrawControl.PopupMenuBorderStyle := pmbsPalette;
    pmbNone: Scheme.DrawControl.PopupMenuBorderStyle := pmbsNone;
  end;

  ApplyMetaDarkStyle(Scheme, AppMode);
{$ENDIF}
end;

procedure Register;
begin
{$IFDEF LCLWin32}
  RegisterComponents('MetaDarkStyle', [TMetaDarkStyle]);
{$ENDIF}
end;

end.
