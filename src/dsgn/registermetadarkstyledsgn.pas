unit registerMetaDarkStyleDSGN;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  IDEOptionsIntf, IDEOptEditorIntf, LazIDEIntf, lazconf,
  uDarkStyleParams, uDarkStyleSchemes, uMetaDarkStyle,
  MetaDarkStyleDSGNOptionsFrame, MetaDarkStyleDSGNOptions;

var
  MetaDarkStyleOptionsID: integer = 1000;


procedure Register;

implementation

function AppModeOpt2PreferredAppMode(am:TAppModeOpt):TPreferredAppMode;
begin
  case am of
    amOptAllowDark:result:=pamAllowDark;
    amOptForceDark:result:=pamForceDark;
   amOptForceLight:result:=pamForceLight;
  end;
end;

procedure SetDarkStyle;
{$IF DEFINED(MSWINDOWS)}
var
  Scheme:TDSColors;
{$ENDIF}
begin
 {$IF DEFINED(MSWINDOWS)}
  LoadLResources;
  LoadPath(GetPrimaryConfigPath+'/userschemes','*.'+DSColorsTypeName);
  LoadPath(GetSecondaryConfigPath+'/userschemes','*.'+DSColorsTypeName);
  MetaDarkStyleDSGNOpt:=TMetaDarkStyleDSGNOptions.Create;
  MetaDarkStyleDSGNOpt.LoadSafe;
  PreferredAppMode:=AppModeOpt2PreferredAppMode(MetaDarkStyleDSGNOpt.AppMode);
  Scheme:=GetScheme(MetaDarkStyleDSGNOpt.ColorScheme);
  case MetaDarkStyleDSGNOpt.ButtonIndicatorStyle of
    bisWindows:Scheme.DrawControl.CustomDrawCheckBoxRadioButtons:=False;
    bisMetaDarkStyle:Scheme.DrawControl.CustomDrawCheckBoxRadioButtons:=True;
  end;
  Scheme.DrawControl.BoldCheckBoxMark:=MetaDarkStyleDSGNOpt.BoldCheckBoxMark;
  case MetaDarkStyleDSGNOpt.PopupMenuBorderSetting of
    pmbNative:Scheme.DrawControl.PopupMenuBorderStyle:=pmbsNative;
    pmbPalette:Scheme.DrawControl.PopupMenuBorderStyle:=pmbsPalette;
    pmbNone:Scheme.DrawControl.PopupMenuBorderStyle:=pmbsNone;
  end;
  if MetaDarkStyleDSGNOpt.ControlBorderStyle<>cbrsDefault then
    Scheme.DrawControl.ControlBorderStyle:=MetaDarkStyleDSGNOpt.ControlBorderStyle;
  ApplyMetaDarkStyle(Scheme);
 {$ENDIF}
end;

procedure Register;
begin
  MetaDarkStyleOptionsID:=RegisterIDEOptionsEditor(GroupEnvironment,
                                                   TDarkStyleDSGNOptionsFrame,
                                                   MetaDarkStyleOptionsID)^.Index;
end;

initialization
  AddBootHandler(libhEnvironmentOptionsLoaded,@SetDarkStyle);
end.

