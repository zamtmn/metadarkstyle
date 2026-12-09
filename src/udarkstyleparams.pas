{
@author(Andrey Zubarev <zamtmn@yandex.ru>) 
}

unit uDarkStyleParams;
{$mode objfpc}{$H+}

interface

uses
  LCLType,Graphics,ComCtrls;

type
  TSysColors=array[0..COLOR_ENDCOLORS] of TColor;
  TPopupMenuBorderStyle=(pmbsPalette,pmbsNative,pmbsNone);
  TDarkControlBorderStyle=(cbrsDefault,cbrsNative,cbrsPalette,cbrsNone);
  TTabSurfaceStyle=(tssDefault,tssLighter,tssDarker,tssNoFill);
  TPopupMenuBorderSetting=(pmbScheme,pmbNative,pmbPalette,pmbNone);
  TButtonIndicatorStyle=(bisScheme,bisWindows,bisMetaDarkStyle);
  TMetaDarkStyleCheckMark=(mcmScheme,mcmRegular,mcmBold);
  TDrawControl=record
    TreeViewDisableHideSelection:Boolean;
    TreeViewExpandSignOverride:Boolean;
    TreeViewExpandSignValue: TTreeViewExpandSignType;
    BorderStyleOverride:Boolean;
    CustomDrawScrollbars:Boolean;
    CustomDrawPushButtons:Boolean;
    CustomDrawComboBoxs:Boolean;
    CustomDrawTreeViews:Boolean;
    CustomDrawCheckBoxRadioButtons:Boolean;
    BoldCheckBoxMark:Boolean;
    PopupMenuBorderStyle:TPopupMenuBorderStyle;
    ControlBorderStyle:TDarkControlBorderStyle;
    TabSurfaceStyle:TTabSurfaceStyle;
  end;

  TDSColors=record
    SysColor:TSysColors;
    DrawControl:TDrawControl;
  end;

  // Insider 18334
  TPreferredAppMode =
  (
    pamDefault,
    pamAllowDark,
    pamForceDark,
    pamForceLight
  );

procedure ApplyStyleOverrides(var Scheme: TDSColors; IndicatorStyle: TButtonIndicatorStyle;
  CheckMark: TMetaDarkStyleCheckMark; ControlBorder: TDarkControlBorderStyle;
  PopupBorder: TPopupMenuBorderSetting; TabSurface: TTabSurfaceStyle = tssDefault);

var
  PreferredAppMode:TPreferredAppMode=pamForceLight;
  IsDarkModeEnabled: Boolean = False;

implementation

procedure ApplyStyleOverrides(var Scheme: TDSColors; IndicatorStyle: TButtonIndicatorStyle;
  CheckMark: TMetaDarkStyleCheckMark; ControlBorder: TDarkControlBorderStyle;
  PopupBorder: TPopupMenuBorderSetting; TabSurface: TTabSurfaceStyle);
begin
  with Scheme.DrawControl do
  begin
    case IndicatorStyle of
      bisWindows: CustomDrawCheckBoxRadioButtons:=False;
      bisMetaDarkStyle: CustomDrawCheckBoxRadioButtons:=True;
    end;
    if CheckMark<>mcmScheme then
      BoldCheckBoxMark:=CheckMark=mcmBold;
    if ControlBorder<>cbrsDefault then
      ControlBorderStyle:=ControlBorder;
    if TabSurface<>tssDefault then
      TabSurfaceStyle:=TabSurface;
    case PopupBorder of
      pmbNative: PopupMenuBorderStyle:=pmbsNative;
      pmbPalette: PopupMenuBorderStyle:=pmbsPalette;
      pmbNone: PopupMenuBorderStyle:=pmbsNone;
    end;
  end;
end;

end.
