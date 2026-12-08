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
  TPopupMenuBorderSetting=(pmbScheme,pmbNative,pmbPalette,pmbNone);
  TButtonIndicatorStyle=(bisScheme,bisWindows,bisMetaDarkStyle);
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

var
  PreferredAppMode:TPreferredAppMode=pamForceLight;
  IsDarkModeEnabled: Boolean = False;

implementation

end.
