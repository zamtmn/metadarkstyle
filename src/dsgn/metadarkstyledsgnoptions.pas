unit MetaDarkStyleDSGNOptions;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  LazConfigStorage, LazFileUtils, LazFileCache,
  LazLoggerBase, ComCtrls, Graphics,
  BaseIDEIntf,uDarkStyleParams;

const
  amOptAllowDarkName='Allow dark';
  amOptForceDarkName='Force dark';
  amOptForceLightName='Force light';
resourcestring
  RSamOptAllowDarkName=amOptAllowDarkName;
  RSamOptForceDarkName=amOptForceDarkName;
  RSamOptForceLightName=amOptForceLightName;
  RSIndicatorScheme='Use color scheme';
  RSIndicatorWindows='Windows';
  RSIndicatorMetaDarkStyle='MetaDarkStyle';
  RSPopupBorderScheme='Use color scheme';
  RSPopupBorderNative='Native';
  RSPopupBorderPalette='Palette';
  RSPopupBorderNone='None';
  RSControlBorderScheme='Use color scheme';
  RSControlBorderNative='Native';
  RSControlBorderPalette='Palette';
  RSControlBorderNone='None';

type
  TAppModeOpt=(amOptAllowDark,amOptForceDark,amOptForceLight);
  TButtonIndicatorStyle=(bisScheme,bisWindows,bisMetaDarkStyle);
  TPopupMenuBorderSetting=(pmbScheme,pmbNative,pmbPalette,pmbNone);

const
  AppModeOptStr:array[TAppModeOpt] of String=(amOptAllowDarkName,amOptForceDarkName,amOptForceLightName);
  AppModeOptLocalizedStr:array[TAppModeOpt] of String=(RSamOptAllowDarkName,RSamOptForceDarkName,RSamOptForceLightName);
  ButtonIndicatorStyleNames:array[TButtonIndicatorStyle] of String=(
    RSIndicatorScheme,RSIndicatorWindows,RSIndicatorMetaDarkStyle);
  PopupMenuBorderSettingNames:array[TPopupMenuBorderSetting] of String=(
    RSPopupBorderScheme,RSPopupBorderNative,RSPopupBorderPalette,RSPopupBorderNone);
  ControlBorderStyleNames:array[TDarkControlBorderStyle] of String=(
    RSControlBorderScheme,RSControlBorderNative,RSControlBorderPalette,RSControlBorderNone);

type

  TMetaDarkStyleDSGNOptions=class
  private
    const
      DefaultAppMode:TAppModeOpt=amOptAllowDark;
      DefaultColorScheme:String='Dark';
      DefaultButtonIndicatorStyle:TButtonIndicatorStyle=bisScheme;
      DefaultBoldCheckBoxMark:Boolean=False;
      DefaultPopupMenuBorderSetting:TPopupMenuBorderSetting=pmbScheme;
      DefaultControlBorderStyle:TDarkControlBorderStyle=cbrsDefault;
    var
      FAppMode:TAppModeOpt;
      FColorScheme:String;
      FButtonIndicatorStyle:TButtonIndicatorStyle;
      FBoldCheckBoxMark:Boolean;
      FPopupMenuBorderSetting:TPopupMenuBorderSetting;
      FControlBorderStyle:TDarkControlBorderStyle;
      FChangeStamp:Integer;
      FLastSavedChangeStamp:Integer;
    procedure SetAppMode(AValue:TAppModeOpt);
    procedure SetColorScheme(AValue:String);
    procedure SetButtonIndicatorStyle(AValue:TButtonIndicatorStyle);
    procedure SetBoldCheckBoxMark(AValue:Boolean);
    procedure SetPopupMenuBorderSetting(AValue:TPopupMenuBorderSetting);
    procedure SetControlBorderStyle(AValue:TDarkControlBorderStyle);
    function GetModified:Boolean;
    procedure SetModified(AValue: Boolean);
    function Str2AppModeOpt(str:string):TAppModeOpt;
  public
    constructor Create;
    procedure SaveSafe;
    procedure LoadSafe;
    procedure SaveToFile(AFilename:String);
    procedure LoadFromFile(AFilename:String);
    procedure IncreaseChangeStamp;
  public
    property ChangeStamp:Integer read FChangeStamp;
    property Modified:Boolean read GetModified write SetModified;

    property AppMode:TAppModeOpt read FAppMode write SetAppMode;
    property ColorScheme:String  read FColorScheme write SetColorScheme;
    property ButtonIndicatorStyle:TButtonIndicatorStyle read FButtonIndicatorStyle write SetButtonIndicatorStyle;
    property BoldCheckBoxMark:Boolean read FBoldCheckBoxMark write SetBoldCheckBoxMark;
    property PopupMenuBorderSetting:TPopupMenuBorderSetting read FPopupMenuBorderSetting write SetPopupMenuBorderSetting;
    property ControlBorderStyle:TDarkControlBorderStyle read FControlBorderStyle write SetControlBorderStyle;
  end;

const
  MetaDarkStyleDSGNFileName='metadarkstyledsgnoptions.xml';

var
  MetaDarkStyleDSGNOpt: TMetaDarkStyleDSGNOptions = nil;

implementation

{ TDockedOptions }

function TMetaDarkStyleDSGNOptions.GetModified:Boolean;
begin
  Result:=FLastSavedChangeStamp<>FChangeStamp;
end;

procedure TMetaDarkStyleDSGNOptions.SetModified(AValue:Boolean);
begin
  if AValue then
    IncreaseChangeStamp
  else
    FLastSavedChangeStamp:=FChangeStamp;
end;

procedure TMetaDarkStyleDSGNOptions.SetAppMode(AValue:TAppModeOpt);
begin
  if FAppMode=AValue then Exit;
  FAppMode:=AValue;
  IncreaseChangeStamp;
end;

procedure TMetaDarkStyleDSGNOptions.SetColorScheme(AValue:String);
begin
  if FColorScheme=AValue then Exit;
  FColorScheme:=AValue;
  IncreaseChangeStamp;
end;

procedure TMetaDarkStyleDSGNOptions.SetButtonIndicatorStyle(AValue:TButtonIndicatorStyle);
begin
  if FButtonIndicatorStyle=AValue then Exit;
  FButtonIndicatorStyle:=AValue;
  IncreaseChangeStamp;
end;

procedure TMetaDarkStyleDSGNOptions.SetBoldCheckBoxMark(AValue:Boolean);
begin
  if FBoldCheckBoxMark=AValue then Exit;
  FBoldCheckBoxMark:=AValue;
  IncreaseChangeStamp;
end;

procedure TMetaDarkStyleDSGNOptions.SetPopupMenuBorderSetting(AValue:TPopupMenuBorderSetting);
begin
  if FPopupMenuBorderSetting=AValue then Exit;
  FPopupMenuBorderSetting:=AValue;
  IncreaseChangeStamp;
end;

procedure TMetaDarkStyleDSGNOptions.SetControlBorderStyle(AValue:TDarkControlBorderStyle);
begin
  if FControlBorderStyle=AValue then Exit;
  FControlBorderStyle:=AValue;
  IncreaseChangeStamp;
end;

constructor TMetaDarkStyleDSGNOptions.Create;
begin
  FAppMode:=DefaultAppMode;
  FButtonIndicatorStyle:=DefaultButtonIndicatorStyle;
  FBoldCheckBoxMark:=DefaultBoldCheckBoxMark;
  FPopupMenuBorderSetting:=DefaultPopupMenuBorderSetting;
  FControlBorderStyle:=DefaultControlBorderStyle;
  FChangeStamp:=LUInvalidChangeStamp+1;
  FLastSavedChangeStamp:=FChangeStamp;
end;

procedure TMetaDarkStyleDSGNOptions.SaveSafe;
begin
  try
    SaveToFile(MetaDarkStyleDSGNFileName);
    Modified:=False;
  except
    on E: Exception do
      DebugLn(['Error: (lazarus) [TMetaDarkStyleDSGNOptions.SaveSafe] ', E.Message]);
  end;
end;

procedure TMetaDarkStyleDSGNOptions.LoadSafe;
begin
  try
    LoadFromFile(MetaDarkStyleDSGNFileName);
  except
    on E: Exception do
      DebugLn(['Error: (lazarus) [TMetaDarkStyleDSGNOptions.LoadSafe] ', E.Message]);
  end;
  Modified:=False;
end;

procedure TMetaDarkStyleDSGNOptions.SaveToFile(AFilename: String);
var
  Cfg: TConfigStorage;
begin
  Cfg:=GetIDEConfigStorage(AFilename,False);
  try
    Cfg.SetDeleteValue('AppMode/Value',AppModeOptStr[AppMode],AppModeOptStr[DefaultAppMode]);
    Cfg.SetDeleteValue('ColorScheme/Value',ColorScheme,DefaultColorScheme);
    Cfg.SetDeleteValue('ButtonIndicatorStyle/Value',Ord(ButtonIndicatorStyle),Ord(DefaultButtonIndicatorStyle));
    Cfg.SetDeleteValue('BoldCheckBoxMark/Value',BoldCheckBoxMark,DefaultBoldCheckBoxMark);
    Cfg.SetDeleteValue('PopupMenuBorderStyle/Value',Ord(PopupMenuBorderSetting),Ord(DefaultPopupMenuBorderSetting));
    Cfg.SetDeleteValue('ControlBorderStyle/Value',Ord(ControlBorderStyle),Ord(DefaultControlBorderStyle));
  finally
    Cfg.Free;
  end;
end;

function TMetaDarkStyleDSGNOptions.Str2AppModeOpt(str:string):TAppModeOpt;
var
  i:TAppModeOpt;
begin
  for i:=low(AppModeOptStr) to high(AppModeOptStr) do
    if AppModeOptStr[i]=str then
      exit(i);
  result:=DefaultAppMode;
end;

procedure TMetaDarkStyleDSGNOptions.LoadFromFile(AFilename: String);
var
  Cfg: TConfigStorage;
  IndicatorStyle: Integer;
  BorderSetting: Integer;
  BorderStyle: Integer;
begin
  Cfg := GetIDEConfigStorage(AFilename,True);
  try
    AppMode:= Str2AppModeOpt(Cfg.GetValue('AppMode/Value',AppModeOptStr[DefaultAppMode]));
    ColorScheme:= Cfg.GetValue('ColorScheme/Value',DefaultColorScheme);
    BoldCheckBoxMark:= Cfg.GetValue('BoldCheckBoxMark/Value',DefaultBoldCheckBoxMark);
    IndicatorStyle:= Cfg.GetValue('ButtonIndicatorStyle/Value',Ord(DefaultButtonIndicatorStyle));
    if (IndicatorStyle >= Ord(Low(TButtonIndicatorStyle))) and
       (IndicatorStyle <= Ord(High(TButtonIndicatorStyle))) then
      ButtonIndicatorStyle:= TButtonIndicatorStyle(IndicatorStyle)
    else
      ButtonIndicatorStyle:= DefaultButtonIndicatorStyle;
    BorderSetting:= Cfg.GetValue('PopupMenuBorderStyle/Value',Ord(DefaultPopupMenuBorderSetting));
    if (BorderSetting >= Ord(Low(TPopupMenuBorderSetting))) and
       (BorderSetting <= Ord(High(TPopupMenuBorderSetting))) then
      PopupMenuBorderSetting:= TPopupMenuBorderSetting(BorderSetting)
    else
      PopupMenuBorderSetting:= DefaultPopupMenuBorderSetting;
    BorderStyle:= Cfg.GetValue('ControlBorderStyle/Value',Ord(DefaultControlBorderStyle));
    if (BorderStyle >= Ord(Low(TDarkControlBorderStyle))) and
       (BorderStyle <= Ord(High(TDarkControlBorderStyle))) then
      ControlBorderStyle:= TDarkControlBorderStyle(BorderStyle)
    else
      ControlBorderStyle:= DefaultControlBorderStyle;
  finally
    Cfg.Free;
  end;
end;

procedure TMetaDarkStyleDSGNOptions.IncreaseChangeStamp;
begin
  LUIncreaseChangeStamp(FChangeStamp);
end;

end.

