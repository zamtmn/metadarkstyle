unit MetaDarkStyleColorsDialog;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Forms, Controls, Graphics, Grids, StdCtrls, ExtCtrls,
  Dialogs, ButtonPanel, TypInfo, uDarkStyleParams, uMetaDarkStyleComponent;

type
  TColorsDialog = class(TForm)
    Palette: TStringGrid;
    Actions: TPanel;
    EditButton: TButton;
    ResetButton: TButton;
    Buttons: TButtonPanel;
    ColorDialog: TColorDialog;
    procedure EditColor(Sender: TObject);
    procedure ResetColor(Sender: TObject);
    procedure DrawColor(Sender: TObject; ACol, ARow: Integer; ARect: TRect;
      AState: TGridDrawState);
    procedure SelectColor(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
  private
    FColors: TMetaDarkStyleColors;
    FBaseColors: TSysColors;
    FProperties: array of PPropInfo;
    function EffectiveColor(Row: Integer): TColor;
    procedure UpdateRow(Row: Integer);
  public
    destructor Destroy; override;
    procedure LoadColors(Source: TMetaDarkStyleColors; const Base: TSysColors);
    property Colors: TMetaDarkStyleColors read FColors;
  end;

implementation

uses
  SysUtils;

{$R *.lfm}

destructor TColorsDialog.Destroy;
begin
  FColors.Free;
  inherited Destroy;
end;

procedure TColorsDialog.LoadColors(Source: TMetaDarkStyleColors; const Base: TSysColors);
var
  Properties: PPropList;
  Count, Index: Integer;
begin
  if FColors = nil then FColors := TMetaDarkStyleColors.Create;
  FColors.Assign(Source);
  FBaseColors := Base;
  Count := GetPropList(FColors, Properties);
  try
    SetLength(FProperties, Count);
    for Index := 0 to Count - 1 do
      FProperties[Index] := Properties^[Index];
  finally
    FreeMem(Properties);
  end;
  Palette.RowCount := Count + 1;
  Palette.Rows[0].CommaText := 'Color,Swatch,Value,Source';
  for Index := 1 to Count do
  begin
    Palette.Cells[0, Index] := FProperties[Index - 1]^.Name;
    UpdateRow(Index);
  end;
  ResetButton.Enabled := GetOrdProp(FColors, FProperties[Palette.Row - 1]) <> clDefault;
end;

function TColorsDialog.EffectiveColor(Row: Integer): TColor;
var
  Prop: PPropInfo;
begin
  Prop := FProperties[Row - 1];
  Result := TColor(GetOrdProp(FColors, Prop));
  if Result = clDefault then Result := FBaseColors[Prop^.Index];
  Result := ColorToRGB(Result);
end;

procedure TColorsDialog.UpdateRow(Row: Integer);
var
  Red, Green, Blue: Byte;
begin
  RedGreenBlue(EffectiveColor(Row), Red, Green, Blue);
  Palette.Cells[2, Row] := '#' + IntToHex(Red, 2) + IntToHex(Green, 2) + IntToHex(Blue, 2);
  if GetOrdProp(FColors, FProperties[Row - 1]) = clDefault then
    Palette.Cells[3, Row] := 'Inherited'
  else
    Palette.Cells[3, Row] := 'Override';
end;

procedure TColorsDialog.DrawColor(Sender: TObject; ACol, ARow: Integer;
  ARect: TRect; AState: TGridDrawState);
begin
  if (ACol <> 1) or (ARow < 1) or (FColors = nil) then Exit;
  InflateRect(ARect, -6, -4);
  Palette.Canvas.Brush.Color := EffectiveColor(ARow);
  Palette.Canvas.Pen.Color := clActiveBorder;
  Palette.Canvas.Rectangle(ARect);
end;

procedure TColorsDialog.SelectColor(Sender: TObject; ACol, ARow: Integer;
  var CanSelect: Boolean);
begin
  ResetButton.Enabled := (FColors <> nil) and (ARow > 0) and
    (ARow <= Length(FProperties)) and
    (GetOrdProp(FColors, FProperties[ARow - 1]) <> clDefault);
end;

procedure TColorsDialog.EditColor(Sender: TObject);
var
  Row: Integer;
begin
  Row := Palette.Row;
  ColorDialog.Color := EffectiveColor(Row);
  if ColorDialog.Execute then
  begin
    SetOrdProp(FColors, FProperties[Row - 1], ColorDialog.Color);
    UpdateRow(Row);
    ResetButton.Enabled := True;
    Palette.Invalidate;
  end;
end;

procedure TColorsDialog.ResetColor(Sender: TObject);
var
  Row: Integer;
begin
  Row := Palette.Row;
  SetOrdProp(FColors, FProperties[Row - 1], clDefault);
  UpdateRow(Row);
  ResetButton.Enabled := False;
  Palette.Invalidate;
end;

end.
