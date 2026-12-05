unit aimp_visDemoMain;

{$I apiConfig.inc}

interface

uses
{$IFDEF MSWINDOWS}
  Windows,
{$ELSE}
  Cairo,
{$ENDIF}
  // System
  Classes,
  SysUtils,
  // SDK
  apiCore,
  apiGUI,
  apiMenu,
  apiObjects,
  apiPlugin,
  apiTypes,
  apiVisuals,
  apiWrappers,
  apiWrappersGUI,
  AIMPCustomPlugin;

type

  { TVisualPlugin }

  TVisualPlugin = class(TAIMPCustomPlugin)
  protected
    function InfoGet(Index: Integer): PChar; override;
    function InfoGetCategories: Cardinal; override;
    function Initialize(Core: IAIMPCore): HRESULT; override;
  end;

  { TVisualization }

  TVisualization = class(TInterfacedObject,
    IAIMPExtensionEmbeddedVisualization,
    IAIMPUIPopupMenu)
  strict private
    FR, FG, FB: Byte;
    FBarIndent: Integer;
    FBarHeight: Integer;
    FWidth, FHeight: Integer;
    FSettingGreen: IAIMPUIMenuItem;
    FSettingRed: IAIMPUIMenuItem;
    FSettingsMenu: IAIMPUIPopupMenu;
    procedure SelectGreen;
    procedure SelectRed;
  public
    // IAIMPExtensionEmbeddedVisualization
    function GetFlags: LongWord; stdcall;
    function GetMaxDisplaySize(out Width, Height: Integer): HRESULT; stdcall;
    function GetName(out S: IAIMPString): HRESULT; stdcall;
    // Initialization / Finalization
    function Initialize(Width, Height: Integer): HRESULT; stdcall;
    procedure Finalize; stdcall;
    // Basic functionality
    procedure Action(X, Y, Action: Integer); stdcall;
    procedure Draw(DC: HCANVAS; Data: PAIMPVisualData); stdcall;
    procedure Resize(NewWidth, NewHeight: Integer); stdcall;
    // Built-in menu
    property SettingsMenu: IAIMPUIPopupMenu read FSettingsMenu implements IAIMPUIPopupMenu;
  end;

implementation

{ TVisualPlugin }

function TVisualPlugin.InfoGet(Index: Integer): PChar;
begin
  case Index of
    AIMP_PLUGIN_INFO_NAME:
      Result := 'Embedded peak-based visualization demo';
    AIMP_PLUGIN_INFO_AUTHOR:
      Result := 'Artem Izmaylov';
  else
    Result := '';
  end;
end;

function TVisualPlugin.InfoGetCategories: Cardinal;
begin
  Result := AIMP_PLUGIN_CATEGORY_VISUALS;
end;

function TVisualPlugin.Initialize(Core: IAIMPCore): HRESULT;
begin
  Result := inherited;
  Core.RegisterExtension(IID_IAIMPServiceVisualizations, TVisualization.Create)
end;

{ TVisualization }

procedure TVisualization.Action(X, Y, Action: Integer);
begin
  // do nothing
end;

procedure TVisualization.Draw(DC: HCANVAS; Data: PAIMPVisualData);
{$IFDEF MSWINDOWS}
var LBrush: HBRUSH;
{$ENDIF}
begin
  // --------------------------------------------
  // INDENT
  // [======= BAR =========]
  // INDENT
  // [======= BAR =========]
  // INDENT
  // --------------------------------------------
{$IFDEF MSWINDOWS}

  // fill the background
  FillRect(DC, Rect(0, 0, FWidth, FHeight), GetStockObject(BLACK_BRUSH));

  LBrush := CreateSolidBrush(RGB(FR, FG, FB));
  // draw left peak
  FillRect(DC, Bounds(0, FBarIndent, Round(FWidth * Data^.Peaks[0]), FBarHeight), LBrush);
  // draw right peak
  FillRect(DC, Bounds(0, FBarIndent + FBarHeight + FBarIndent, Round(FWidth * Data^.Peaks[1]), FBarHeight), LBrush);
  DeleteObject(LBrush);

{$ELSE}

  // fill the background
  cairo_set_source_rgb(DC, 0, 0, 0); // Black
  cairo_rectangle(DC, 0, 0, FWidth, FHeight);
  cairo_fill(DC);

  // draw left peak
  cairo_set_source_rgb(DC, FR / 255, FG / 255, FB / 255);
  cairo_rectangle(DC, 0, FBarIndent, FWidth * Data^.Peaks[0], FBarHeight);
  cairo_fill(DC);

  // draw right peak
  cairo_set_source_rgb(DC, FR / 255, FG / 255, FB / 255);
  cairo_rectangle(DC, 0, FBarIndent + FBarHeight + FBarIndent, FWidth * Data^.Peaks[1], FBarHeight);
  cairo_fill(DC);

{$ENDIF}
end;

procedure TVisualization.Finalize;
begin
  FSettingsMenu := nil;
  FSettingGreen := nil;
  FSettingRed := nil;
end;

function TVisualization.GetFlags: LongWord;
begin
  Result := 0; // this visualization uses peak data only
end;

function TVisualization.GetMaxDisplaySize(out Width, Height: Integer): HRESULT;
begin
  Result := E_FAIL; // Our plugin have no limitation
end;

function TVisualization.GetName(out S: IAIMPString): HRESULT;
begin
  S := MakeString('Simple Peak Visualization');
  Result := S_OK;
end;

function TVisualization.Initialize(Width, Height: Integer): HRESULT;

  function AddSetting(const ACaption: string; AEvent: TThreadMethod): IAIMPUIMenuItem;
  begin
    CheckResult(FSettingsMenu.Add(nil, Result));
    PropListSetObj(Result, AIMP_MENUITEM_PROPID_EVENT, uiWrap(AEvent));
    PropListSetStr(Result, AIMP_MENUITEM_PROPID_CAPTION, ACaption);
    PropListSetInt32(Result, AIMP_MENUITEM_PROPID_STYLE, AIMP_MENUITEM_STYLE_RADIOBOX);
  end;

var
  LGui: IAIMPServiceUI;
begin
  if CoreGetService(IAIMPServiceUI, LGui) then
  begin
    if Succeeded(LGui.CreateObject(nil, nil, IAIMPUIPopupMenu, FSettingsMenu)) then
    begin
      FSettingGreen := AddSetting('Green', SelectGreen);
      FSettingRed := AddSetting('Red', SelectRed);
    end
    else
    begin
      FSettingsMenu := nil;
      FSettingGreen := nil;
      FSettingRed := nil;
    end;
  end;
  SelectGreen;
  Resize(Width, Height);
  Result := S_OK;
end;

procedure TVisualization.Resize(NewWidth, NewHeight: Integer);
begin
  // --------------------------------------------
  // INDENT
  // [======= BAR =========]
  // INDENT
  // [======= BAR =========]
  // INDENT
  // --------------------------------------------
  FHeight := NewHeight;
  FWidth := NewWidth;
  FBarIndent := (NewHeight div 8);
  FBarHeight := (FHeight - 3 * FBarIndent) div 2;
end;

procedure TVisualization.SelectGreen;
begin
  if FSettingGreen <> nil then
    PropListSetBool(FSettingGreen, AIMP_MENUITEM_PROPID_CHECKED, True);

  FR := 0;
  FG := 255;
  FB := 0;
end;

procedure TVisualization.SelectRed;
begin
  if FSettingRed <> nil then
    PropListSetBool(FSettingRed, AIMP_MENUITEM_PROPID_CHECKED, True);

  FR := 255;
  FG := 0;
  FB := 0;
end;

end.
