////////////////////////////////////////////////////////////////////////////////
//
//  Project:   AIMP
//             Programming Interface
//
//  Target:    v6.00 build 3100
//
//  Purpose:   GUI Api Wrappers
//
//  Author:    Artem Izmaylov
//             © 2006-2026
//             www.aimp.ru
//
//  FPC:       OK
//
unit apiWrappersGUI;

{$I apiConfig.inc}

interface

uses
  Classes,
  SysUtils,
  Types,
  // API
  apiActions,
  apiGUI,
  apiObjects,
  apiOptions,
  apiWrappers,
  apiTypes;

type
  TAIMPUIDrawEvent = procedure (const Sender: IUnknown;
    Canvas: HCANVAS; const R: TRect) of object;
  TAIMPUIKeyEvent = procedure (const Sender: IUnknown;
    var Key: Word; Modifiers: TShiftState) of object;
  TAIMPUIKeyPressEvent = procedure (const Sender: IUnknown; var Key: WideChar) of object;
  TAIMPUIMouseEvent = procedure (const Sender: IUnknown;
    Button: TAIMPUIMouseButton; Shift: TShiftState; X, Y: Integer) of object;
  TAIMPUIMouseMoveEvent = procedure (const Sender: IUnknown;
    Shift: TShiftState; X, Y: Integer) of object;
  TAIMPUIMouseWheelEvent = procedure (const Sender: IUnknown;
    Shift: TShiftState; Delta, X, Y: Integer; var Handled: LongBool) of object;
  TAIMPUINotifyEvent = procedure (const Sender: IUnknown) of object;

  { TAIMPUICustomEventAdapter }

  TAIMPUICustomEventAdapter = class(TInterfacedObjectEx)
  private
    FMasterAdapter: IUnknown;
  protected
    // IUnknown
    function QueryInterface({$IFDEF FPC}constref{$ELSE}const{$ENDIF}
      IID: TGUID; out Obj): HRESULT; override;
  public
    constructor Create(AMasterAdapter: IUnknown);
  end;

  { TAIMPUIDrawEventAdapter }

  TAIMPUIDrawEventAdapter = class(TAIMPUICustomEventAdapter, IAIMPUIDrawEvents)
  private
    FOnDraw: TAIMPUIDrawEvent;
  protected
    // IAIMPUIDrawEvents
    procedure OnDraw(Sender: IInterface; Canvas: HCANVAS; const R: TRect); stdcall;
  public
    constructor Create(ADrawEvent: TAIMPUIDrawEvent; AMasterAdapter: IUnknown = nil);
  end;

  { TAIMPUIKeyboardEventsAdapter }

  TAIMPUIKeyboardEventsAdapter = class(TAIMPUICustomEventAdapter, IAIMPUIKeyboardEvents)
  private
    FOnEnter: TAIMPUINotifyEvent;
    FOnExit: TAIMPUINotifyEvent;
    FOnKeyDown: TAIMPUIKeyEvent;
    FOnKeyPress: TAIMPUIKeyPressEvent;
    FOnKeyUp: TAIMPUIKeyEvent;
  protected
    // IAIMPUIKeyboardEvents
    procedure OnEnter(Sender: IInterface); stdcall;
    procedure OnExit(Sender: IInterface); stdcall;
    procedure OnKeyDown(Sender: IInterface; var Key: Word; Modifiers: Word); stdcall;
    procedure OnKeyPress(Sender: IInterface; var Key: WideChar); stdcall;
    procedure OnKeyUp(Sender: IInterface; var Key: Word; Modifiers: Word); stdcall;
  public
    constructor Create(AEnterEvent, AExitEvent: TAIMPUINotifyEvent;
      AKeyDownEvent, AKeyUpEvent: TAIMPUIKeyEvent; AKeyPressEvent: TAIMPUIKeyPressEvent;
      AMasterAdapter: IUnknown = nil);
  end;

  { TAIMPUIMouseEventsAdapter }

  TAIMPUIMouseEventsAdapter = class(TAIMPUICustomEventAdapter, IAIMPUIMouseEvents)
  private
    FOnMouseDblClick: TAIMPUIMouseEvent;
    FOnMouseDown: TAIMPUIMouseEvent;
    FOnMouseLeave: TAIMPUINotifyEvent;
    FOnMouseMove: TAIMPUIMouseMoveEvent;
    FOnMouseUp: TAIMPUIMouseEvent;
  protected
    // IAIMPUIMouseEvents
    procedure OnMouseDoubleClick(Sender: IInterface; Button: TAIMPUIMouseButton; X, Y: Integer; Modifiers: Word); stdcall;
    procedure OnMouseDown(Sender: IInterface; Button: TAIMPUIMouseButton; X, Y: Integer; Modifiers: Word); stdcall;
    procedure OnMouseMove(Sender: IInterface; X, Y: Integer; Modifiers: Word); stdcall;
    procedure OnMouseLeave(Sender: IInterface); stdcall;
    procedure OnMouseUp(Sender: IInterface; Button: TAIMPUIMouseButton; X, Y: Integer; Modifiers: Word); stdcall;
  public
    constructor Create(AMouseDownEvent, AMouseUpEvent, AMouseDblClickEvent: TAIMPUIMouseEvent;
      AMouseMoveEvent: TAIMPUIMouseMoveEvent; AMouseLeaveEvent: TAIMPUINotifyEvent; AMasterAdapter: IUnknown = nil);
  end;

  { TAIMPUIMouseWheelEventAdapter }

  TAIMPUIMouseWheelEventAdapter = class(TAIMPUICustomEventAdapter, IAIMPUIMouseWheelEvents)
  private
    FOnMouseWheel: TAIMPUIMouseWheelEvent;
  protected
    // IAIMPUIMouseWheelEvents
    function OnMouseWheel(Sender: IInterface; WheelDelta: Integer; X, Y: Integer; Modifiers: Word): LongBool; stdcall;
  public
    constructor Create(AMouseWheelEvent: TAIMPUIMouseWheelEvent; AMasterAdapter: IUnknown = nil);
  end;

  { TAIMPUITreeListEventAdapter }

  TAIMPUITreeListEventAdapter = class(TInterfacedObject, IAIMPUITreeListEvents)
  protected
    // IAIMPUITreeListEvents
    procedure OnColumnClick(Sender: IAIMPUITreeList; ColumnIndex: Integer); virtual; stdcall;
    procedure OnFocusedColumnChanged(Sender: IAIMPUITreeList); virtual; stdcall;
    procedure OnFocusedNodeChanged(Sender: IAIMPUITreeList); virtual; stdcall;
    procedure OnNodeChecked(Sender: IAIMPUITreeList; Node: IAIMPUITreeListNode); virtual; stdcall;
    procedure OnNodeDblClicked(Sender: IAIMPUITreeList; Node: IAIMPUITreeListNode); virtual; stdcall;
    procedure OnSelectionChanged(Sender: IAIMPUITreeList); virtual; stdcall;
    procedure OnSorted(Sender: IAIMPUITreeList); virtual; stdcall;
    procedure OnStructChanged(Sender: IAIMPUITreeList); virtual; stdcall;
  end;

  { TAIMPUITreeListNodeSelectEventAdapter }

  TAIMPUITreeListNodeEvent = procedure (Sender: IAIMPUITreeList; Node: IAIMPUITreeListNode) of object;
  TAIMPUITreeListNodeSelectEventAdapter = class(TAIMPUITreeListEventAdapter)
  strict private
    FEvent: TAIMPUITreeListNodeEvent;
  public
    constructor Create(AEvent: TAIMPUITreeListNodeEvent);
    procedure OnFocusedNodeChanged(Sender: IAIMPUITreeList); override;
  end;

  { TAIMPUINotifyEventAdapter }

  TAIMPUINotifyEventAdapter = class(TAIMPUICustomEventAdapter, IAIMPActionEvent, IAIMPUIChangeEvents)
  private
    FEvent: TAIMPUINotifyEvent;
    FEvent2: TThreadMethod;
    // IAIMPActionEvent
    procedure OnExecute(Data: IInterface); stdcall;
    // IAIMPUIChangeEvents
    procedure OnChanged(Sender: IUnknown); stdcall;
  public
    constructor Create(AEvent: TAIMPUINotifyEvent; AMasterAdapter: IUnknown = nil); overload;
    constructor Create(AEvent: TThreadMethod; AMasterAdapter: IUnknown = nil); overload;
  end;

  { TAIMPUIContextPopupAdapter }

  TAIMPUIContextPopupAdapter = class(TAIMPUICustomEventAdapter, IAIMPUIPopupMenuEvents)
  private
    FEvent: TAIMPUINotifyEvent;
    // IAIMPUIPopupMenuEvents
    function OnContextPopup(Sender: IUnknown; X, Y: Integer): LongBool; stdcall;
  public
    constructor Create(AEvent: TAIMPUINotifyEvent; AMasterAdapter: IUnknown = nil);
  end;

function ModifiersToShiftState(Modifiers: Word): TShiftState;

function uiCreateAction(const ID: string; const Event: IUnknown): IAIMPAction; overload;
function uiCreateAction(const ID, Name, Group: string; const Event: IUnknown): IAIMPAction; overload;
function uiCreateAction(const Name, Group: string; const Event: IUnknown): IAIMPAction; overload;

function uiMakeActionId(const PluginName, ActionName: string): string;
function uiMakeId(const PluginName, ObjTypePrefix, ObjName: string): string;
function uiMakeMenuItemId(const PluginName, MenuItemName: string): string;

function uiMessageBox(AOwner: IAIMPUIForm; const AMessage: IAIMPString; AFlags: Cardinal): Integer; overload;
function uiMessageBox(AOwnerWnd: HWND; const ACaption, AMessage: IAIMPString; AFlags: Cardinal): Integer; overload;

function uiProgressDialogStart(const AOwner: IAIMPUIForm{nullable};
  const ACaption, AMessage: string; ACount: Int64;
  const AOnCanceled: TThreadMethod = nil): IAIMPUIProgressDialog;
procedure uiProgressDialogUpdate(const ADialog: IAIMPUIProgressDialog;
  const AMessage: string; AProgress, ACount: Int64); overload;
procedure uiProgressDialogUpdate(const ADialog: IAIMPUIProgressDialog;
  AProgress, ACount: Int64); overload;
procedure uiProgressDialogFinish(var ADialog: IAIMPUIProgressDialog);

function uiWrap(AEvent: TThreadMethod; AMasterAdapter: IUnknown = nil): IUnknown; overload;
function uiWrap(AEvent: TAIMPUINotifyEvent; AMasterAdapter: IUnknown = nil): IUnknown; overload;
implementation

type
  TAIMPUIProgressDialogCancelAdapter = class(TInterfacedObjectEx, IAIMPUIProgressDialogEvents)
  strict private
    FOnCanceled: TThreadMethod;
    // IAIMPUIProgressDialogEvents
    procedure OnCanceled; stdcall;
  public
    constructor Create(AOnCanceled: TThreadMethod);
  end;

function ModifiersToShiftState(Modifiers: Word): TShiftState;
begin
  Result := [];
  if Modifiers and AIMPUI_FLAGS_MOD_CTRL <> 0 then
    Include(Result, ssCtrl);
  if Modifiers and AIMPUI_FLAGS_MOD_ALT <> 0 then
    Include(Result, ssAlt);
  if Modifiers and AIMPUI_FLAGS_MOD_SHIFT <> 0 then
    Include(Result, ssShift);
end;

function uiCreateAction(const Name, Group: string; const Event: IUnknown): IAIMPAction;
begin
  Result := uiCreateAction(uiMakeActionId(Group, Name), Name, Group, Event);
end;

function uiCreateAction(const ID: string; const Event: IUnknown): IAIMPAction;
begin
  Result := uiCreateAction(ID, '', '', Event);
end;

function uiCreateAction(const ID, Name, Group: string; const Event: IUnknown): IAIMPAction;
begin
  CoreCreateObject(IAIMPAction, Result);
  PropListSetStr(Result, AIMP_ACTION_PROPID_ID, ID);
  PropListSetObj(Result, AIMP_ACTION_PROPID_EVENT, Event);
  if Name <> '' then
    PropListSetStr(Result, AIMP_ACTION_PROPID_NAME, Name);
  if Group <> '' then
    PropListSetStr(Result, AIMP_ACTION_PROPID_GROUPNAME, Group);
end;

function uiMakeActionId(const PluginName, ActionName: string): string;
begin
  Result := uiMakeId(PluginName, 'action', ActionName)
end;

function uiMakeId(const PluginName, ObjTypePrefix, ObjName: string): string;

  function Clean(const S: string): string;
  begin
    Result := StringReplace(LowerCase(S), ' ', '_', [rfReplaceAll])
  end;

begin
  Result := Format('aimp.%s.%s.%s', [Clean(PluginName), Clean(ObjTypePrefix), Clean(ObjName)]);
end;

function uiMakeMenuItemId(const PluginName, MenuItemName: string): string;
begin
  Result := uiMakeId(PluginName, 'menuitem', MenuItemName);
end;

function uiMessageBox(AOwner: IAIMPUIForm; const AMessage: IAIMPString; AFlags: Cardinal): Integer;
var
  LCaption: IAIMPString;
begin
  AOwner.GetValueAsObject(AIMPUI_FORM_PROPID_CAPTION, IAIMPString, LCaption);
  Result := uiMessageBox(AOwner.GetHandle, LCaption, AMessage, AFlags);
end;

function uiMessageBox(AOwnerWnd: HWND; const ACaption, AMessage: IAIMPString; AFlags: Cardinal): Integer;
var
  LService: IAIMPUIMessageDialog;
begin
  Result := 0;
  if CoreGetService(IAIMPUIMessageDialog, LService) then
    Result := LService.Execute(AOwnerWnd, ACaption, AMessage, AFlags);
end;

procedure uiProgressDialogFinish(var ADialog: IAIMPUIProgressDialog);
begin
  if ADialog <> nil then
    ADialog.Finished;
  ADialog := nil;
end;

function uiProgressDialogStart(const AOwner: IAIMPUIForm{nullable};
  const ACaption, AMessage: string; ACount: Int64;
  const AOnCanceled: TThreadMethod = nil): IAIMPUIProgressDialog;
var
  LEvents: IUnknown;
  LService: IAIMPServiceUI;
begin
  Result := nil;
  if CoreGetService(IAIMPServiceUI, LService) then
  begin
    LEvents := nil;
    if Assigned(AOnCanceled) then
      LEvents := TAIMPUIProgressDialogCancelAdapter.Create(AOnCanceled);
    if Succeeded(LService.CreateObject(AOwner, LEvents, IAIMPUIProgressDialog, Result)) then
    begin
      Result.SetValueAsObject(AIMPUI_PROGRESSDLG_PROPID_CAPTION, MakeString(ACaption));
      Result.SetValueAsObject(AIMPUI_PROGRESSDLG_PROPID_MESSAGE, MakeString(AMessage));
      Result.Started;
      Result.Progress(0, ACount);
    end;
  end;
end;

procedure uiProgressDialogUpdate(const ADialog: IAIMPUIProgressDialog;
  const AMessage: string; AProgress, ACount: Int64);
begin
  if ADialog <> nil then
  begin
    ADialog.SetValueAsObject(AIMPUI_PROGRESSDLG_PROPID_MESSAGE, MakeString(AMessage));
    ADialog.Progress(AProgress, ACount);
  end;
end;

procedure uiProgressDialogUpdate(const ADialog: IAIMPUIProgressDialog; AProgress, ACount: Int64);
begin
  if ADialog <> nil then
    ADialog.Progress(AProgress, ACount);
end;

function uiWrap(AEvent: TThreadMethod; AMasterAdapter: IUnknown = nil): IUnknown;
begin
  Result := TAIMPUINotifyEventAdapter.Create(AEvent, AMasterAdapter);
end;

function uiWrap(AEvent: TAIMPUINotifyEvent; AMasterAdapter: IUnknown = nil): IUnknown;
begin
  Result := TAIMPUINotifyEventAdapter.Create(AEvent, AMasterAdapter);
end;

{ TAIMPUICustomEventAdapter }

constructor TAIMPUICustomEventAdapter.Create(AMasterAdapter: IInterface);
begin
  inherited Create;
  FMasterAdapter := AMasterAdapter;
end;

function TAIMPUICustomEventAdapter.QueryInterface;
begin
  Result := inherited;
  if Result = E_NOINTERFACE then
  begin
    if FMasterAdapter <> nil then
      Result := FMasterAdapter.QueryInterface(IID, Obj);
  end;
end;

{ TAIMPUIDrawEventAdapter }

constructor TAIMPUIDrawEventAdapter.Create(ADrawEvent: TAIMPUIDrawEvent; AMasterAdapter: IUnknown = nil);
begin
  inherited Create(AMasterAdapter);
  FOnDraw := ADrawEvent;
end;

procedure TAIMPUIDrawEventAdapter.OnDraw(Sender: IInterface; Canvas: HCANVAS; const R: TRect);
begin
  if Assigned(FOnDraw) then
    FOnDraw(Sender, Canvas, R);
end;

{ TAIMPUIKeyboardEventsAdapter }

constructor TAIMPUIKeyboardEventsAdapter.Create(
  AEnterEvent, AExitEvent: TAIMPUINotifyEvent;
  AKeyDownEvent, AKeyUpEvent: TAIMPUIKeyEvent;
  AKeyPressEvent: TAIMPUIKeyPressEvent;
  AMasterAdapter: IUnknown = nil);
begin
  inherited Create(AMasterAdapter);
  FOnEnter := AEnterEvent;
  FOnExit := AExitEvent;
  FOnKeyDown := AKeyDownEvent;
  FOnKeyPress := AKeyPressEvent;
  FOnKeyUp := AKeyUpEvent;
end;

procedure TAIMPUIKeyboardEventsAdapter.OnEnter(Sender: IUnknown);
begin
  if Assigned(FOnEnter) then
    FOnEnter(Sender);
end;

procedure TAIMPUIKeyboardEventsAdapter.OnExit(Sender: IUnknown);
begin
  if Assigned(FOnExit) then
    FOnExit(Sender);
end;

procedure TAIMPUIKeyboardEventsAdapter.OnKeyDown(Sender: IUnknown; var Key: Word; Modifiers: Word);
begin
  if Assigned(FOnKeyDown) then
    FOnKeyDown(Sender, Key, ModifiersToShiftState(Modifiers));
end;

procedure TAIMPUIKeyboardEventsAdapter.OnKeyPress(Sender: IUnknown; var Key: WideChar);
begin
  if Assigned(FOnKeyPress) then
    FOnKeyPress(Sender, Key);
end;

procedure TAIMPUIKeyboardEventsAdapter.OnKeyUp(Sender: IUnknown; var Key: Word; Modifiers: Word);
begin
  if Assigned(FOnKeyUp) then
    FOnKeyUp(Sender, Key, ModifiersToShiftState(Modifiers));
end;

{ TAIMPUIMouseEventsAdapter }

constructor TAIMPUIMouseEventsAdapter.Create(
  AMouseDownEvent, AMouseUpEvent, AMouseDblClickEvent: TAIMPUIMouseEvent;
  AMouseMoveEvent: TAIMPUIMouseMoveEvent; AMouseLeaveEvent: TAIMPUINotifyEvent;
  AMasterAdapter: IUnknown = nil);
begin
  inherited Create(AMasterAdapter);
  FOnMouseLeave := AMouseLeaveEvent;
  FOnMouseDblClick := AMouseDblClickEvent;
  FOnMouseDown := AMouseDownEvent;
  FOnMouseUp := AMouseUpEvent;
  FOnMouseMove := AMouseMoveEvent;
end;

procedure TAIMPUIMouseEventsAdapter.OnMouseDoubleClick(
  Sender: IUnknown; Button: TAIMPUIMouseButton; X, Y: Integer; Modifiers: Word);
begin
  if Assigned(FOnMouseDblClick) then
    FOnMouseDblClick(Sender, Button, ModifiersToShiftState(Modifiers), X, Y);
end;

procedure TAIMPUIMouseEventsAdapter.OnMouseDown(
  Sender: IUnknown; Button: TAIMPUIMouseButton; X, Y: Integer; Modifiers: Word);
begin
  if Assigned(FOnMouseDown) then
    FOnMouseDown(Sender, Button, ModifiersToShiftState(Modifiers), X, Y);
end;

procedure TAIMPUIMouseEventsAdapter.OnMouseLeave(Sender: IUnknown);
begin
  if Assigned(FOnMouseLeave) then
    FOnMouseLeave(Sender);
end;

procedure TAIMPUIMouseEventsAdapter.OnMouseMove(Sender: IUnknown; X, Y: Integer; Modifiers: Word);
begin
  if Assigned(FOnMouseMove) then
    FOnMouseMove(Sender, ModifiersToShiftState(Modifiers), X, Y);
end;

procedure TAIMPUIMouseEventsAdapter.OnMouseUp(
  Sender: IUnknown; Button: TAIMPUIMouseButton; X, Y: Integer; Modifiers: Word);
begin
  if Assigned(FOnMouseUp) then
    FOnMouseUp(Sender, Button, ModifiersToShiftState(Modifiers), X, Y);
end;

{ TAIMPUIMouseWheelEventAdapter }

constructor TAIMPUIMouseWheelEventAdapter.Create(
  AMouseWheelEvent: TAIMPUIMouseWheelEvent; AMasterAdapter: IUnknown = nil);
begin
  inherited Create(AMasterAdapter);
  FOnMouseWheel := AMouseWheelEvent;
end;

function TAIMPUIMouseWheelEventAdapter.OnMouseWheel(
  Sender: IUnknown; WheelDelta, X, Y: Integer; Modifiers: Word): LongBool;
begin
  Result := False;
  if Assigned(FOnMouseWheel) then
    FOnMouseWheel(Sender, ModifiersToShiftState(Modifiers), WheelDelta, X, Y, Result);
end;

{ TAIMPUITreeListEventAdapter }

procedure TAIMPUITreeListEventAdapter.OnFocusedColumnChanged(Sender: IAIMPUITreeList);
begin
  // do nothing
end;

procedure TAIMPUITreeListEventAdapter.OnFocusedNodeChanged(Sender: IAIMPUITreeList);
begin
  // do nothing
end;

procedure TAIMPUITreeListEventAdapter.OnColumnClick(Sender: IAIMPUITreeList; ColumnIndex: Integer);
begin
  // do nothing
end;

procedure TAIMPUITreeListEventAdapter.OnNodeChecked(Sender: IAIMPUITreeList; Node: IAIMPUITreeListNode);
begin
  // do nothing
end;

procedure TAIMPUITreeListEventAdapter.OnNodeDblClicked(Sender: IAIMPUITreeList; Node: IAIMPUITreeListNode);
begin
  // do nothing
end;

procedure TAIMPUITreeListEventAdapter.OnSelectionChanged(Sender: IAIMPUITreeList);
begin
  // do nothing
end;

procedure TAIMPUITreeListEventAdapter.OnSorted(Sender: IAIMPUITreeList);
begin
  // do nothing
end;

procedure TAIMPUITreeListEventAdapter.OnStructChanged(Sender: IAIMPUITreeList);
begin
  // do nothing
end;

{ TAIMPUITreeListNodeSelectEventAdapter }

constructor TAIMPUITreeListNodeSelectEventAdapter.Create(AEvent: TAIMPUITreeListNodeEvent);
begin
  inherited Create;
  FEvent := AEvent;
end;

procedure TAIMPUITreeListNodeSelectEventAdapter.OnFocusedNodeChanged(Sender: IAIMPUITreeList);
var
  LNode: IAIMPUITreeListNode;
begin
  if Succeeded(Sender.GetFocused(IAIMPUITreeListNode, LNode)) then
    FEvent(Sender, LNode)
  else
    FEvent(Sender, nil);
end;

{ TAIMPUINotifyEventAdapter }

constructor TAIMPUINotifyEventAdapter.Create(AEvent: TAIMPUINotifyEvent; AMasterAdapter: IUnknown = nil);
begin
  inherited Create(AMasterAdapter);
  FEvent := AEvent;
end;

procedure TAIMPUINotifyEventAdapter.OnExecute(Data: IUnknown);
begin
  OnChanged(Data);
end;

constructor TAIMPUINotifyEventAdapter.Create(AEvent: TThreadMethod; AMasterAdapter: IUnknown);
begin
  inherited Create(AMasterAdapter);
  FEvent2 := AEvent;
end;

procedure TAIMPUINotifyEventAdapter.OnChanged(Sender: IUnknown);
begin
  if Assigned(FEvent)  then FEvent(Sender);
  if Assigned(FEvent2) then FEvent2();
end;

{ TAIMPUIContextPopupAdapter }

constructor TAIMPUIContextPopupAdapter.Create(
  AEvent: TAIMPUINotifyEvent; AMasterAdapter: IUnknown);
begin
  inherited Create(AMasterAdapter);
  FEvent := AEvent;
end;

function TAIMPUIContextPopupAdapter.OnContextPopup(
  Sender: IUnknown; X, Y: Integer): LongBool;
begin
  FEvent(Sender);
  Result := False;
end;

{ TAIMPUIProgressDialogCancelAdapter }

constructor TAIMPUIProgressDialogCancelAdapter.Create(AOnCanceled: TThreadMethod);
begin
  inherited Create;
  FOnCanceled := AOnCanceled;
end;

procedure TAIMPUIProgressDialogCancelAdapter.OnCanceled;
begin
  if Assigned(FOnCanceled) then FOnCanceled();
end;

end.
