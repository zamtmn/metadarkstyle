unit uMetaDarkStyleComponent;

{$mode objfpc}{$H+}

{$IF DEFINED(LCLWin32) OR (DEFINED(WINDOWS) AND (DEFINED(LCLQt5) OR DEFINED(LCLQt6)))}
{$DEFINE MDS_COMPONENT_SUPPORTED}
{$ENDIF}

interface

uses
  Classes, SysUtils, uDarkStyleParams;

type
  TMetaDarkStyleScheme = (mdsDark, mdsWhite, mdsCustomDark);
  TMetaDarkStyleCheckMark = uDarkStyleParams.TMetaDarkStyleCheckMark;

const
  mcmScheme = uDarkStyleParams.mcmScheme;
  mcmRegular = uDarkStyleParams.mcmRegular;
  mcmBold = uDarkStyleParams.mcmBold;

type
  TMetaDarkStyle = class(TComponent)
  private
    FEnabled: Boolean;
    FAppMode: TPreferredAppMode;
    FColorScheme: TMetaDarkStyleScheme;
    FSchemeFile: TFileName;
    FAlwaysUseNative: Boolean;
    FButtonIndicatorStyle: TButtonIndicatorStyle;
    FCheckMark: TMetaDarkStyleCheckMark;
    FControlBorderStyle: TDarkControlBorderStyle;
    FTabSurfaceStyle: TTabSurfaceStyle;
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
    property AlwaysUseNative: Boolean read FAlwaysUseNative write FAlwaysUseNative default False;
    property ButtonIndicatorStyle: TButtonIndicatorStyle read FButtonIndicatorStyle
      write FButtonIndicatorStyle default bisScheme;
    property CheckMark: TMetaDarkStyleCheckMark read FCheckMark write FCheckMark default mcmScheme;
    property ControlBorderStyle: TDarkControlBorderStyle read FControlBorderStyle
      write FControlBorderStyle default cbrsDefault;
    property TabSurfaceStyle: TTabSurfaceStyle read FTabSurfaceStyle
      write FTabSurfaceStyle default tssDefault;
    property PopupMenuBorderStyle: TPopupMenuBorderSetting read FPopupMenuBorderStyle
      write FPopupMenuBorderStyle default pmbScheme;
  end;

procedure Register;

implementation

{$IFDEF MDS_COMPONENT_SUPPORTED}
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
{$IFDEF MDS_COMPONENT_SUPPORTED}
var
  Scheme, FileScheme: TDSColors;
  Filename: string;
{$ENDIF}
begin
{$IFDEF MDS_COMPONENT_SUPPORTED}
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

  ApplyStyleOverrides(Scheme, ButtonIndicatorStyle, CheckMark, ControlBorderStyle,
    PopupMenuBorderStyle, TabSurfaceStyle);
  ApplyMetaDarkStyle(Scheme, AppMode, AlwaysUseNative);
{$ENDIF}
end;

procedure Register;
begin
{$IFDEF MDS_COMPONENT_SUPPORTED}
  RegisterComponents('MetaDarkStyle', [TMetaDarkStyle]);
{$ENDIF}
end;

end.
