unit ThemeScheme;

{$mode objfpc}{$H+}

interface

uses
  Graphics, LCLType, uDarkStyleParams;

const
  ThemeColorNames: array[0..COLOR_ENDCOLORS] of string = (
    'COLOR_SCROLLBAR', 'COLOR_BACKGROUND', 'COLOR_ACTIVECAPTION',
    'COLOR_INACTIVECAPTION', 'COLOR_MENU', 'COLOR_WINDOW', 'COLOR_WINDOWFRAME',
    'COLOR_MENUTEXT', 'COLOR_WINDOWTEXT', 'COLOR_CAPTIONTEXT',
    'COLOR_ACTIVEBORDER', 'COLOR_INACTIVEBORDER', 'COLOR_APPWORKSPACE',
    'COLOR_HIGHLIGHT', 'COLOR_HIGHLIGHTTEXT', 'COLOR_BTNFACE', 'COLOR_BTNSHADOW',
    'COLOR_GRAYTEXT', 'COLOR_BTNTEXT', 'COLOR_INACTIVECAPTIONTEXT',
    'COLOR_BTNHIGHLIGHT', 'COLOR_3DDKSHADOW', 'COLOR_3DLIGHT', 'COLOR_INFOTEXT',
    'COLOR_INFOBK', 'COLOR_25', 'COLOR_HOTLIGHT', 'COLOR_GRADIENTACTIVECAPTION',
    'COLOR_GRADIENTINACTIVECAPTION', 'COLOR_MENUHILIGHT', 'COLOR_MENUBAR', 'COLOR_FORM');

  ThemeColorLabels: array[0..COLOR_ENDCOLORS] of string = (
    'Scrollbar', 'Desktop', 'Active title bar', 'Inactive title bar', 'Menu',
    'Control background', 'Window frame', 'Menu text', 'Control text',
    'Active title text', 'Control outline', 'Inactive window outline', 'Workspace',
    'Selection and focus', 'Selection text', 'Button and panel background',
    'Button shadow', 'Disabled and hint text', 'Button text', 'Inactive title text',
    'Light edge', 'Deep shadow', 'Raised edge', 'Tooltip text',
    'Tooltip background', 'Reserved Windows color (25)', 'Hot link',
    'Active title gradient', 'Inactive title gradient', 'Menu highlight',
    'Menu bar', 'Form background');

function LoadTheme(const FileName: string): TDSColors;
function ReadThemeSource(const FileName: string): string;
function ParseTheme(const FileName, Source: string): TDSColors;
procedure SaveTheme(const FileName: string; const Scheme: TDSColors; ReplaceExisting: Boolean = True);
function ColorHex(Color: TColor): string;
function TryHexColor(const Value: string; out Color: TColor): Boolean;

implementation

uses
  Classes, SysUtils, TypInfo, Windows, LazFileUtils, LazUTF8, uDarkStyleSchemesLoader;

function LoadTheme(const FileName: string): TDSColors;
begin
  Result := ParseTheme(FileName, ReadThemeSource(FileName));
end;

function ReadThemeSource(const FileName: string): string;
var
  FileHandle: THandle;
  Stream: THandleStream;
begin
  FileHandle := CreateFileW(PWideChar(UTF8ToUTF16(FileName)), GENERIC_READ,
    FILE_SHARE_READ or FILE_SHARE_DELETE, nil, OPEN_EXISTING,
    FILE_ATTRIBUTE_NORMAL, 0);
  if FileHandle = INVALID_HANDLE_VALUE then
    raise EFOpenError.CreateFmt('Could not open "%s".', [FileName]);
  try
    Stream := THandleStream.Create(FileHandle);
    try
      Result := '';
      SetLength(Result, Stream.Size);
      if Result <> '' then Stream.ReadBuffer(Result[1], Length(Result));
    finally
      Stream.Free;
    end;
  finally
    CloseHandle(FileHandle);
  end;
end;

function ParseTheme(const FileName, Source: string): TDSColors;
var
  Error: string;
begin
  if not ParseColors(ExtractFileName(FileName), Source, Result, Error) then
    raise EConvertError.CreateFmt('Could not read "%s".%s%s', [FileName, LineEnding, Error]);
end;

procedure SaveTheme(const FileName: string; const Scheme: TDSColors; ReplaceExisting: Boolean);
var
  Lines: TStringList;
  Index: Integer;
  Kind: TControlBorderKind;
  Color: TColor;
  TempName, Directory, Destination: UnicodeString;
  Buffer: array[0..MAX_PATH] of WideChar;
  MoveFlags: DWORD;
  FileHandle: THandle;
  Stream: THandleStream;

  procedure AddFlag(const Name: string; Value: Boolean);
  begin
    Lines.Add('  ' + Name + ' := ' + BoolToStr(Value, True) + ';');
  end;

begin
  Lines := TStringList.Create;
  try
    Lines.Add('begin');
    Lines.Add('  Scheme := DefaultDark;');
    for Index := Low(Scheme.SysColor) to High(Scheme.SysColor) do
    begin
      Color := ColorToRGB(Scheme.SysColor[Index]);
      Lines.Add(Format('  Colors[%s] := RGBToColor(%d, %d, %d);',
        [ThemeColorNames[Index], Red(Color), Green(Color), Blue(Color)]));
    end;
    with Scheme.DrawControl do
    begin
      AddFlag('CustomDrawScrollbars', CustomDrawScrollbars);
      AddFlag('CustomDrawPushButtons', CustomDrawPushButtons);
      AddFlag('CustomDrawComboBoxs', CustomDrawComboBoxs);
      AddFlag('CustomDrawTreeViews', CustomDrawTreeViews);
      AddFlag('CustomDrawCheckBoxRadioButtons', CustomDrawCheckBoxRadioButtons);
      AddFlag('BoldCheckBoxMark', BoldCheckBoxMark);
      AddFlag('TreeViewDisableHideSelection', TreeViewDisableHideSelection);
      AddFlag('TreeViewExpandSignOverride', TreeViewExpandSignOverride);
      Lines.Add('  TreeViewExpandSignValue := ' +
        GetEnumName(TypeInfo(TreeViewExpandSignValue), Ord(TreeViewExpandSignValue)) + ';');
      AddFlag('BorderStyleOverride', BorderStyleOverride);
      Lines.Add('  ControlBorderStyle := ' +
        GetEnumName(TypeInfo(TDarkControlBorderStyle), Ord(ControlBorderStyle)) + ';');
      for Kind := Low(Kind) to High(Kind) do
        if ControlBorders[Kind] <> cbrsDefault then
          Lines.Add(Format('  ControlBorders[%s] := %s;',
            [GetEnumName(TypeInfo(TControlBorderKind), Ord(Kind)),
             GetEnumName(TypeInfo(TDarkControlBorderStyle), Ord(ControlBorders[Kind]))]));
      Lines.Add('  PopupMenuBorderStyle := ' +
        GetEnumName(TypeInfo(TPopupMenuBorderStyle), Ord(PopupMenuBorderStyle)) + ';');
      if TabSurfaceStyle <> tssDefault then
        Lines.Add('  TabSurfaceStyle := ' +
          GetEnumName(TypeInfo(TTabSurfaceStyle), Ord(TabSurfaceStyle)) + ';');
    end;
    Lines.Add('end.');

    Destination := UTF8ToUTF16(ExpandFileNameUTF8(FileName));
    Directory := ExtractFileDir(Destination);
    if GetTempFileNameW(PWideChar(Directory), 'MDS', 0, @Buffer[0]) = 0 then
      RaiseLastOSError;
    TempName := PWideChar(@Buffer[0]);
    try
      FileHandle := FileCreateUTF8(UTF16ToUTF8(TempName));
      if FileHandle = THandle(-1) then RaiseLastOSError;
      Stream := THandleStream.Create(FileHandle);
      try
        Lines.SaveToStream(Stream);
      finally
        Stream.Free;
        FileClose(FileHandle);
      end;
      MoveFlags := 0;
      if ReplaceExisting then MoveFlags := MOVEFILE_REPLACE_EXISTING;
      if not MoveFileExW(PWideChar(TempName), PWideChar(Destination), MoveFlags) then
        RaiseLastOSError;
    finally
      DeleteFileW(PWideChar(TempName));
    end;
  finally
    Lines.Free;
  end;
end;

function ColorHex(Color: TColor): string;
begin
  Color := ColorToRGB(Color);
  Result := '#' + IntToHex(Red(Color), 2) + IntToHex(Green(Color), 2) + IntToHex(Blue(Color), 2);
end;

function TryHexColor(const Value: string; out Color: TColor): Boolean;
var
  Hex: string;
  Digit: Char;
  RGB: Integer;
begin
  Hex := Trim(Value);
  if (Length(Hex) = 7) and (Hex[1] = '#') then Delete(Hex, 1, 1);
  if Length(Hex) <> 6 then Exit(False);
  for Digit in Hex do
    if not (Digit in ['0'..'9', 'a'..'f', 'A'..'F']) then Exit(False);
  RGB := StrToInt('$' + Hex);
  Color := RGBToColor((RGB shr 16) and $FF, (RGB shr 8) and $FF, RGB and $FF);
  Result := True;
end;

end.
