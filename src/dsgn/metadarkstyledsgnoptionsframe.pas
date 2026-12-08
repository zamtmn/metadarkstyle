unit MetaDarkStyleDSGNOptionsFrame;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls,
  IDEOptionsIntf,IDEOptEditorIntf,
  MetaDarkStyleDSGNOptions,uDarkStyleSchemes,uDarkStyleParams;

resourceString
  RSDarkStyleDSGNOptionsFrame='Dark style';


type

  { TDarkStyleDSGNOptionsFrame }

  TDarkStyleDSGNOptionsFrame = class(TAbstractIDEOptionsEditor)
    PAMComboBox: TComboBox;
    CSComboBox: TComboBox;
    ButtonIndicatorStyleComboBox: TComboBox;
    ButtonIndicatorStyleLabel: TLabel;
    CheckMarkComboBox: TComboBox;
    CheckMarkLabel: TLabel;
    PopupMenuBorderComboBox: TComboBox;
    PopupMenuBorderLabel: TLabel;
    ControlBorderComboBox: TComboBox;
    ControlBorderLabel: TLabel;
    TabSurfaceComboBox: TComboBox;
    TabSurfaceLabel: TLabel;
    AlwaysUseNativeCheckBox: TCheckBox;
    LightFormDesignerCheckBox: TCheckBox;
    Label1: TLabel;
    Label2: TLabel;
    procedure IndicatorStyleChange(Sender: TObject);
  public
    function GetTitle: String; override;
    procedure Setup({%H-}ADialog: TAbstractOptionsEditorDialog); override;
    procedure ReadSettings({%H-}AOptions: TAbstractIDEOptions); override;
    procedure WriteSettings({%H-}AOptions: TAbstractIDEOptions); override;
    procedure RestoreSettings({%H-}AOptions: TAbstractIDEOptions); override;
    class function SupportedOptionsClass: TAbstractIDEOptionsClass; override;
  end;

implementation

{$R *.lfm}

function TDarkStyleDSGNOptionsFrame.GetTitle: String;
begin
  result:=RSDarkStyleDSGNOptionsFrame;
end;

procedure TDarkStyleDSGNOptionsFrame.IndicatorStyleChange(Sender: TObject);
var
  Scheme: TDSColors;
begin
  Scheme:=GetScheme(CSComboBox.Text);
  CheckMarkComboBox.Enabled:=(ButtonIndicatorStyleComboBox.ItemIndex=Ord(bisWindows)) or
    ((ButtonIndicatorStyleComboBox.ItemIndex=Ord(bisScheme)) and
      not Scheme.DrawControl.CustomDrawCheckBoxRadioButtons);
  CheckMarkLabel.Enabled:=CheckMarkComboBox.Enabled;
end;

procedure TDarkStyleDSGNOptionsFrame.Setup({%H-}ADialog: TAbstractOptionsEditorDialog);
var
  i:TAppModeOpt;
  Style:TButtonIndicatorStyle;
  CheckMark:TMetaDarkStyleCheckMark;
  PopupBorder:TPopupMenuBorderSetting;
  Border:TDarkControlBorderStyle;
  TabSurface:TTabSurfaceStyle;
  itr:TSchemes.TIterator;
begin
  {$IFNDEF LCLWin32}
  LightFormDesignerCheckBox.Enabled:=False;
  {$ENDIF}
  PAMComboBox.Items.Clear;
  for i:=low(AppModeOptStr) to high(AppModeOptStr) do
    PAMComboBox.Items.Add(AppModeOptLocalizedStr[i]);
  ButtonIndicatorStyleComboBox.Items.Clear;
  for Style:=Low(TButtonIndicatorStyle) to High(TButtonIndicatorStyle) do
    ButtonIndicatorStyleComboBox.Items.Add(ButtonIndicatorStyleNames[Style]);
  CheckMarkComboBox.Items.Clear;
  for CheckMark:=Low(TMetaDarkStyleCheckMark) to High(TMetaDarkStyleCheckMark) do
    CheckMarkComboBox.Items.Add(CheckMarkNames[CheckMark]);
  PopupMenuBorderComboBox.Items.Clear;
  for PopupBorder:=Low(TPopupMenuBorderSetting) to High(TPopupMenuBorderSetting) do
    PopupMenuBorderComboBox.Items.Add(PopupMenuBorderSettingNames[PopupBorder]);
  ControlBorderComboBox.Items.Clear;
  for Border:=Low(TDarkControlBorderStyle) to High(TDarkControlBorderStyle) do
    ControlBorderComboBox.Items.Add(ControlBorderStyleNames[Border]);
  TabSurfaceComboBox.Items.Clear;
  for TabSurface:=Low(TTabSurfaceStyle) to High(TTabSurfaceStyle) do
    TabSurfaceComboBox.Items.Add(TabSurfaceStyleNames[TabSurface]);
  CSComboBox.Items.Clear;
  CSComboBox.Items.Add('Dark');
  CSComboBox.Items.Add('White');
  if Schemes<>nil then begin
    itr:=Schemes.Min;
    if itr<>nil then repeat
      CSComboBox.Items.Add(itr.Data.Value.Name);
    until not itr.Next;
    itr.free;
  end;
end;

procedure TDarkStyleDSGNOptionsFrame.ReadSettings({%H-}AOptions: TAbstractIDEOptions);
begin
  RestoreSettings(AOptions);
end;

procedure TDarkStyleDSGNOptionsFrame.WriteSettings({%H-}AOptions: TAbstractIDEOptions);
begin
  if PAMComboBox.ItemIndex >= 0 then
    MetaDarkStyleDSGNOpt.AppMode:=TAppModeOpt(PAMComboBox.ItemIndex);
  if CSComboBox.ItemIndex >= 0 then
    MetaDarkStyleDSGNOpt.ColorScheme:=CSComboBox.Items[CSComboBox.ItemIndex];
  if ButtonIndicatorStyleComboBox.ItemIndex >= 0 then
    MetaDarkStyleDSGNOpt.ButtonIndicatorStyle:=TButtonIndicatorStyle(ButtonIndicatorStyleComboBox.ItemIndex);
  if CheckMarkComboBox.ItemIndex >= 0 then
    MetaDarkStyleDSGNOpt.CheckMark:=TMetaDarkStyleCheckMark(CheckMarkComboBox.ItemIndex);
  if PopupMenuBorderComboBox.ItemIndex >= 0 then
    MetaDarkStyleDSGNOpt.PopupMenuBorderSetting:=TPopupMenuBorderSetting(PopupMenuBorderComboBox.ItemIndex);
  if ControlBorderComboBox.ItemIndex >= 0 then
    MetaDarkStyleDSGNOpt.ControlBorderStyle:=TDarkControlBorderStyle(ControlBorderComboBox.ItemIndex);
  if TabSurfaceComboBox.ItemIndex >= 0 then
    MetaDarkStyleDSGNOpt.TabSurfaceStyle:=TTabSurfaceStyle(TabSurfaceComboBox.ItemIndex);
  MetaDarkStyleDSGNOpt.AlwaysUseNative:=AlwaysUseNativeCheckBox.Checked;
  MetaDarkStyleDSGNOpt.LightFormDesigner:=LightFormDesignerCheckBox.Checked;
  if MetaDarkStyleDSGNOpt.Modified then
    MetaDarkStyleDSGNOpt.SaveSafe;
end;

procedure TDarkStyleDSGNOptionsFrame.RestoreSettings({%H-}AOptions: TAbstractIDEOptions);
begin
  PAMComboBox.ItemIndex:=ord(MetaDarkStyleDSGNOpt.AppMode);
  ButtonIndicatorStyleComboBox.ItemIndex:=Ord(MetaDarkStyleDSGNOpt.ButtonIndicatorStyle);
  CheckMarkComboBox.ItemIndex:=Ord(MetaDarkStyleDSGNOpt.CheckMark);
  PopupMenuBorderComboBox.ItemIndex:=Ord(MetaDarkStyleDSGNOpt.PopupMenuBorderSetting);
  ControlBorderComboBox.ItemIndex:=Ord(MetaDarkStyleDSGNOpt.ControlBorderStyle);
  TabSurfaceComboBox.ItemIndex:=Ord(MetaDarkStyleDSGNOpt.TabSurfaceStyle);
  AlwaysUseNativeCheckBox.Checked:=MetaDarkStyleDSGNOpt.AlwaysUseNative;
  LightFormDesignerCheckBox.Checked:=MetaDarkStyleDSGNOpt.LightFormDesigner;
  CSComboBox.ItemIndex:=CSComboBox.Items.IndexOf(MetaDarkStyleDSGNOpt.ColorScheme);
  if CSComboBox.ItemIndex < 0 then
    CSComboBox.ItemIndex:=0;
  IndicatorStyleChange(nil);
end;

class function TDarkStyleDSGNOptionsFrame.SupportedOptionsClass: TAbstractIDEOptionsClass;
begin
  Result:=IDEEditorGroups.GetByIndex(GroupEnvironment)^.GroupClass;
end;

end.

