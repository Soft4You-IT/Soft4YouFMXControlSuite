unit Soft4You.FMX.Controls.Button;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YButton - a button that is both a TButton and a TSpeedButton, and can be embedded in a TEdit
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.Messaging,
  System.UITypes,
  FMX.ActnList,
  FMX.Controls,
  FMX.Edit,
  FMX.StdCtrls,
  FMX.Types;

type
  /// <summary>
  /// A button that is both a <c>TButton</c> and a <c>TSpeedButton</c>, and that can be embedded in a <c>TEdit</c>.
  /// </summary>
  /// <remarks>
  /// It has what a <c>TButton</c> has: the focus, <c>Default</c> and <c>Cancel</c>, the images and the tint of the icon.
  /// It has what a <c>TSpeedButton</c> has: with <c>StaysPressed</c> it is a toggle, <c>IsChecked</c> tells if it is down,
  /// and the buttons with the same <c>GroupName</c> release each other, also the ones that are <c>TSpeedButton</c>; an action
  /// gives it <c>Checked</c> and <c>GroupIndex</c>. A button with <c>Default</c> or <c>Cancel</c> is never a toggle, and a toggle
  /// is never <c>Default</c> or <c>Cancel</c>.
  /// It implements <c>IEditControl</c>, as the buttons of an edit: a <c>TS4YButton</c> put inside a <c>TEdit</c> is moved by the
  /// edit into its buttons, beside the text, and a click on it gives the focus to the edit when the button has no focus of its
  /// own (<c>CanFocus = False</c> and <c>CanParentFocus = True</c>).
  /// </remarks>
  TS4YButton = class(TCustomButton, IGroupName, IIsChecked, IEditControl)
  strict private
    FCancel: Boolean;
    FDefault: Boolean;
    FDisableFocusEffectOnClick: Boolean;
    FFocusEffectOverridden: Boolean;
    FGroupName: string;
    FOldDisableFocusEffect: Boolean;

    function GetControl: TControl;
    function GetGroupName: string;
    function GetIsChecked: Boolean;
    function GroupNameIsSet(const AGroupName: string): Boolean;
    function GroupNameStored: Boolean;
    procedure GroupMessageCall(const Sender: TObject; const AMessage: TMessage);
    function IsCheckedStored: Boolean;
    procedure SetCancel(const Value: Boolean);
    procedure SetDefault(const Value: Boolean);
    procedure SetGroupName(const Value: string);
    procedure SetIsChecked(const Value: Boolean);

    function IEditControl.BoundsRect = GetBoundsRect;
  protected
    procedure ActionChange(Sender: TBasicAction; CheckDefaults: Boolean); override;
    procedure AfterDialogKey(var Key: Word; Shift: TShiftState); override;
    function IsPressedStored: Boolean; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure SetIsPressed(const Value: Boolean); override;
    procedure SetStaysPressed(const Value: Boolean); override;
    procedure ToggleStaysPressed; override;

    property Font;
    property TextAlign;
    property Trimming;
    property WordWrap;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState); override;

    property IconTintObject;
    property TintObject;
  published
    // StaysPressed first: it is read before IsPressed, IsChecked and GroupName, which only work with it
    property StaysPressed stored True default False;

    property Action;
    property Align default TAlignLayout.None;
    property Anchors;
    property AutoTranslate default True;
    property CanFocus default True;
    property CanParentFocus;
    /// <summary>When True the Escape key clicks the button. A button with Cancel is not a toggle and has no group.</summary>
    property Cancel: Boolean read FCancel write SetCancel default False;
    property ClipChildren default False;
    property ClipParent default False;
    property ControlType;
    property Cursor default crDefault;
    /// <summary>When True the Enter key clicks the button. A button with Default is not a toggle and has no group.</summary>
    property Default: Boolean read FDefault write SetDefault default False;
    property DisableFocusEffect;
    /// <summary>When True the click with the mouse does not draw the focus effect on the button, which still takes the focus. The default is False.</summary>
    property DisableFocusEffectOnClick: Boolean read FDisableFocusEffectOnClick write FDisableFocusEffectOnClick default False;
    property DragMode default TDragMode.dmManual;
    property EnableDragHighlight default True;
    property Enabled;
    /// <summary>The name of the group of toggle buttons that release each other; a number when the button is linked to an action. The group works with StaysPressed.</summary>
    property GroupName: string read GetGroupName write SetGroupName stored GroupNameStored nodefault;
    property Height;
    property HelpContext;
    property HelpKeyword;
    property HelpType;
    property Hint;
    property HitTest default True;
    property IconTintColor;
    property ImageIndex;
    property Images;
    /// <summary>True when a toggle button is down: it is the same as IsPressed, and it needs StaysPressed.</summary>
    property IsChecked: Boolean read GetIsChecked write SetIsChecked stored IsCheckedStored default False;
    property IsPressed default False;
    property Locked default False;
    property Margins;
    property ModalResult default mrNone;
    property Opacity;
    property Padding;
    property ParentShowHint;
    property PopupMenu;
    property Position;
    property RepeatClick default False;
    property RotationAngle;
    property RotationCenter;
    property Scale;
    property ShowHint;
    property Size;
    property StyledSettings;
    property StyleLookup;
    property TabOrder;
    property TabStop;
    property Text;
    property TextSettings;
    property TintColor;
    property TouchTargetExpansion;
    property Visible;
    property Width;

    property OnApplyStyleLookup;
    property OnCanFocus;
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragEnd;
    property OnDragEnter;
    property OnDragLeave;
    property OnDragOver;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnPainting;
    property OnPaint;
    property OnResize;
    property OnResized;
  end;

implementation

uses
  System.Actions,
  System.RTLConsts,
  System.SysUtils;

{ TS4YButton }

constructor TS4YButton.Create(AOwner: TComponent);
begin
  inherited;

  CanFocus := True;
  TMessageManager.DefaultManager.SubscribeToMessage(TSpeedButtonGroupMessage, GroupMessageCall);
end;

destructor TS4YButton.Destroy;
begin
  TMessageManager.DefaultManager.Unsubscribe(TSpeedButtonGroupMessage, GroupMessageCall);

  inherited;
end;

procedure TS4YButton.ActionChange(Sender: TBasicAction; CheckDefaults: Boolean);
begin
  inherited;

  if Sender is TCustomAction then
  begin
    if not CheckDefaults or not GetIsChecked then
    begin
      SetIsChecked(TCustomAction(Sender).Checked);
    end;

    if not CheckDefaults or (GroupName = '') or (GroupName = '0') then
    begin
      GroupName := IntToStr(TCustomAction(Sender).GroupIndex);
    end;
  end;
end;

procedure TS4YButton.AfterDialogKey(var Key: Word; Shift: TShiftState);
begin
  inherited;

  if (FDefault and (Key = vkReturn)) or (FCancel and (Key = vkEscape)) then
  begin
    Click;
    Key := 0;
  end;
end;

function TS4YButton.GetControl: TControl;
begin
  Result := Self;
end;

function TS4YButton.GetGroupName: string;
begin
  Result := FGroupName;
end;

function TS4YButton.GetIsChecked: Boolean;
begin
  Result := IsPressed;
end;

procedure TS4YButton.GroupMessageCall(const Sender: TObject; const AMessage: TMessage);
begin
  // Another toggle button of the group in the same scene is now down: this one is released
  if (FGroupName <> '') and SameText(TSpeedButtonGroupMessage(AMessage).Value, FGroupName) and (Sender <> Self) and
    (Scene <> nil) and (not (Sender is TControl) or (TControl(Sender).Scene = Scene)) then
  begin
    IsPressed := False;
  end;
end;

function TS4YButton.GroupNameIsSet(const AGroupName: string): Boolean;
var
  LGroupName: string;
begin
  LGroupName := AGroupName.Trim;

  Result := (LGroupName <> '') and (LGroupName <> '0') and (LGroupName <> '-1');
end;

function TS4YButton.GroupNameStored: Boolean;
begin
  if ActionClient and (ActionLink <> nil) and (Action is TContainedAction) then
  begin
    Result := False;
  end
  else
  begin
    Result := GroupNameIsSet(FGroupName);
  end;
end;

function TS4YButton.IsCheckedStored: Boolean;
begin
  Result := IsPressedStored;
end;

function TS4YButton.IsPressedStored: Boolean;
begin
  Result := not (ActionClient and (ActionLink <> nil) and ActionLink.CheckedLinked and (Action is TContainedAction));
end;

procedure TS4YButton.KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState);
begin
  // The space key toggles the button as the click of the mouse does; the inherited method then clicks it
  if StaysPressed and (KeyChar = ' ') and (Shift = []) then
  begin
    ToggleStaysPressed;
  end;

  inherited;
end;

procedure TS4YButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  if FDisableFocusEffectOnClick then
  begin
    FOldDisableFocusEffect := DisableFocusEffect;
    FFocusEffectOverridden := True;
    DisableFocusEffect := True;
  end;

  inherited;

  // A button inside an edit is moved by the edit into its container of buttons, which has CanParentFocus = False: FMX
  // stops there and the focus never reaches the edit. A button without a focus of its own gives it to the edit, so that
  // a click on it leaves the focus on the field that it belongs to
  if not (csDesigning in ComponentState) and not CanFocus and CanParentFocus and (Parent is TContentEdit) and
    Assigned(TContentEdit(Parent).Edit) and not TContentEdit(Parent).Edit.IsFocused then
  begin
    TContentEdit(Parent).Edit.SetFocus;
  end;
end;

procedure TS4YButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  inherited;

  if FFocusEffectOverridden then
  begin
    FFocusEffectOverridden := False;
    DisableFocusEffect := FOldDisableFocusEffect;
  end;
end;

procedure TS4YButton.SetCancel(const Value: Boolean);
begin
  if FCancel = Value then
  begin
    Exit;
  end;

  FCancel := Value;

  // A button with Cancel is not a toggle
  if FCancel then
  begin
    GroupName := '';
    StaysPressed := False;
  end;
end;

procedure TS4YButton.SetDefault(const Value: Boolean);
begin
  if FDefault = Value then
  begin
    Exit;
  end;

  FDefault := Value;

  // A button with Default is not a toggle
  if FDefault then
  begin
    GroupName := '';
    StaysPressed := False;
  end;
end;

procedure TS4YButton.SetGroupName(const Value: string);
var
  LGroupIndex: Integer;
  LGroupName: string;
begin
  LGroupName := Value.Trim;

  if FGroupName = LGroupName then
  begin
    Exit;
  end;

  LGroupIndex := 0;

  // A number is also the GroupIndex of the action; any other name is refused when there is an action
  if LGroupName.IsEmpty or TryStrToInt(LGroupName, LGroupIndex) then
  begin
    FGroupName := LGroupName;

    if ActionClient and (ActionLink <> nil) and (Action is TContainedAction) then
    begin
      TContainedAction(Action).GroupIndex := LGroupIndex;
    end;
  end
  else
  begin
    if ActionClient and (ActionLink <> nil) and (Action is TContainedAction) then
    begin
      raise EComponentError.Create(SInvalidPropertyValue);
    end;

    FGroupName := Value;
  end;

  // In the designer, giving a group makes the button a toggle
  if ([csLoading, csDesigning] * ComponentState = [csDesigning]) and GroupNameIsSet(FGroupName) then
  begin
    FCancel := False;
    FDefault := False;
    StaysPressed := True;
  end;
end;

procedure TS4YButton.SetIsChecked(const Value: Boolean);
begin
  IsPressed := Value;
end;

procedure TS4YButton.SetIsPressed(const Value: Boolean);
var
  LMessage: TSpeedButtonGroupMessage;
begin
  if not StaysPressed or (IsPressed = Value) then
  begin
    Exit;
  end;

  // Sets the state and applies the triggers of the style
  inherited SetIsPressed(Value);

  if not IsPressedStored then
  begin
    // The state belongs to the action
    TContainedAction(Action).Checked := IsPressed;
  end
  else if Value then
  begin
    // The other buttons of the group are released
    LMessage := TSpeedButtonGroupMessage.Create(FGroupName);
    TMessageManager.DefaultManager.SendMessage(Self, LMessage, True);
  end;
end;

procedure TS4YButton.SetStaysPressed(const Value: Boolean);
begin
  inherited;

  // A toggle is not a button with Default or Cancel and does not close a dialog
  if StaysPressed then
  begin
    FCancel := False;
    FDefault := False;
    ModalResult := mrNone;
  end;
end;

procedure TS4YButton.ToggleStaysPressed;
begin
  // A button of a group is always put down: only another button of the group releases it
  if FGroupName <> '' then
  begin
    IsPressed := True;
  end
  else
  begin
    IsPressed := not IsPressed;
  end;
end;

initialization
  RegisterFmxClasses([TS4YButton]);

end.
