unit Soft4You.FMX.Controls.Tooltip;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YTooltip - the tooltips of the application, with a title, a text and an arrow
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.Diagnostics,

  FMX.Controls,
  FMX.Types,

  Soft4You.FMX.Controls.Tooltip.Layer,
  Soft4You.FMX.Controls.Tooltip.Types,
  Soft4You.FMX.Controls.Tooltip.View;

type
  /// <summary>Lets the code change the texts of a tooltip before it is shown, or not show it (<c>Allow</c> False).</summary>
  TS4YTooltipBeforeShowEvent = procedure(Sender: TObject; const AControl: TControl; var ATitle, AText: string;
    var Allow: Boolean) of object;

  /// <summary>
  /// The tooltips of the whole application: it shows the <c>Hint</c> of the controls in a box with an arrow, with a title and a text, instead of the native tooltip of the platform.
  /// </summary>
  /// <remarks>
  /// There is one for the application: put it in a form, a frame or a data module, or create it in the code with <c>Application</c> as owner. The controls need nothing else: the tooltip appears for every control that has a <c>Hint</c> and <c>ShowHint</c> (<c>ParentShowHint</c> and <c>Application.ShowHint</c> work as always). The hint can have a title: <c>Title|Text</c>; without the bar it is only the text.
  /// The tooltip takes the events of <c>Application.OnHint</c> and passes them on to the handler that was there; the native tooltip of Windows is turned off. The native tooltip of macOS is not turned off yet, and on a phone there are no tooltips yet.
  /// The look comes from the style <c>S4YTooltipStyle</c> (parts background, title and text): the background is a <c>TCalloutRectangle</c>, which draws the box and the arrow.
  /// </remarks>
  TS4YTooltip = class(TComponent)
  public const
    /// <summary>The milliseconds of the fade in of the tooltip.</summary>
    C_DEFAULT_ANIMATION_DURATION = 120;
    /// <summary>The milliseconds after which the tooltip hides itself.</summary>
    C_DEFAULT_AUTO_HIDE_DELAY = 5000;
    /// <summary>The widest that the box goes, in logical pixels.</summary>
    C_DEFAULT_MAX_WIDTH = 320;
  strict private type
    TState = (tsStarting, tsIdle, tsWaiting, tsShown);
  strict private
    FActive: Boolean;
    FAnchor: TS4YTooltipAnchor;
    FAnimated: Boolean;
    FAnimationDuration: Integer;
    FAutoHideDelay: Integer;
    FClock: TStopwatch;
    FControl: TControl;
    FHideWatch: TStopwatch;
    FHooked: Boolean;
    FLayer: TS4YOverlayLayer;
    FMaxWidth: Integer;
    FOnBeforeShow: TS4YTooltipBeforeShowEvent;
    FPlacement: TS4YTooltipPlacement;
    FPreviousOnHint: TNotifyEvent;
    FShowArrow: Boolean;
    FShowDelay: Integer;
    FState: TState;
    FStyleLookup: string;
    FText: string;
    FTimer: TTimer;
    FTitle: string;
    FView: TS4YTooltipView;
    // The tooltip that is active: one for the application (class fields go after the others)
    class var FCurrent: TS4YTooltip;

    procedure ApplyActive;
    procedure EnsureLayer(const AForm: TFmxObject);
    function FindHoveredControl: TControl;
    procedure HintChanged(Sender: TObject);
    procedure Hook;
    function IsAnimationDurationStored: Boolean;
    function IsAutoHideDelayStored: Boolean;
    function IsMaxWidthStored: Boolean;
    function IsShowDelayStored: Boolean;
    procedure SetActive(const Value: Boolean);
    procedure SetAnimationDuration(const Value: Integer);
    procedure SetAutoHideDelay(const Value: Integer);
    procedure SetMaxWidth(const Value: Integer);
    procedure SetShowDelay(const Value: Integer);
    procedure SetStyleLookup(const Value: string);
    procedure StopWaiting;
    procedure TimerTick(Sender: TObject);
    procedure Unhook;
  protected
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    /// <summary>Splits a hint into its title and its text: <c>Title|Text</c>. Without a bar the hint is only the text; with a title and no text the title is the text.</summary>
    class procedure SplitHint(const AHint: string; out ATitle, AText: string); static;

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    /// <summary>Hides the tooltip.</summary>
    procedure Hide;
    /// <summary>Shows the tooltip of <c>AControl</c> now, with the title and the text given, with no delay and with no need of a hint. The tooltip hides itself as usual.</summary>
    procedure ShowNow(const AControl: TControl; const ATitle, AText: string);

    /// <summary>True while the tooltip is on the screen.</summary>
    function IsVisible: Boolean;
  published
    /// <summary>True: the tooltip of the application is this one. Only one can be active: another one that becomes active raises an exception. The default is True.</summary>
    property Active: Boolean read FActive write SetActive default True;
    /// <summary>What the tooltip is placed against: the rectangle of the control (the default) or the point of the mouse cursor, which is better for large controls such as a grid.</summary>
    property Anchor: TS4YTooltipAnchor read FAnchor write FAnchor default tanControl;
    /// <summary>True: the tooltip fades in. The default is True.</summary>
    property Animated: Boolean read FAnimated write FAnimated default True;
    /// <summary>The milliseconds of the fade in. The default is 120.</summary>
    property AnimationDuration: Integer read FAnimationDuration write SetAnimationDuration stored IsAnimationDurationStored;
    /// <summary>The milliseconds after which the tooltip hides itself while the mouse stays on the control. The default is 5000.</summary>
    property AutoHideDelay: Integer read FAutoHideDelay write SetAutoHideDelay stored IsAutoHideDelayStored;
    /// <summary>The widest that the box goes, in logical pixels: the texts wrap. The default is 320.</summary>
    property MaxWidth: Integer read FMaxWidth write SetMaxWidth stored IsMaxWidthStored;
    /// <summary>The side of the control where the tooltip is shown; <c>tplAuto</c> (the default) is below it, or above if there is no room. The side changes anyway when the tooltip does not fit.</summary>
    property Placement: TS4YTooltipPlacement read FPlacement write FPlacement default tplAuto;
    /// <summary>True: the box has an arrow that points to the control. The default is True.</summary>
    property ShowArrow: Boolean read FShowArrow write FShowArrow default True;
    /// <summary>The milliseconds that the mouse stays on the control before the tooltip appears. The default is the one of the platform (on Windows, the double click time).</summary>
    property ShowDelay: Integer read FShowDelay write SetShowDelay stored IsShowDelayStored;
    /// <summary>The name of the style of the tooltip. Empty (the default): <c>S4YTooltipStyle</c>.</summary>
    property StyleLookup: string read FStyleLookup write SetStyleLookup;

    /// <summary>Before the tooltip of a control appears: the texts can be changed, or the tooltip can be cancelled.</summary>
    property OnBeforeShow: TS4YTooltipBeforeShowEvent read FOnBeforeShow write FOnBeforeShow;
  end;

implementation

uses
  System.Math,
  System.SysUtils,
  System.Types,

  FMX.Ani,
  FMX.Forms,

  Soft4You.FMX.Controls.Tooltip.Native,
  Soft4You.FMX.Controls.Tooltip.Placement,
  Soft4You.FMX.Controls.Tooltip.Strings;

const
  C_ARROW_GAP = 2;
  C_CURSOR_HEIGHT = 20;
  C_HINT_SEPARATOR = '|';                            // Not localize
  C_RESHOW_WINDOW = 300;
  C_TIMER_INTERVAL = 40;

{ TS4YTooltip }

procedure TS4YTooltip.ApplyActive;
begin
  if FActive then
  begin
    Hook;
  end
  else
  begin
    Unhook;
  end;
end;

constructor TS4YTooltip.Create(AOwner: TComponent);
begin
  inherited;

  FActive := True;
  FAnimated := True;
  FAnimationDuration := C_DEFAULT_ANIMATION_DURATION;
  FAutoHideDelay := C_DEFAULT_AUTO_HIDE_DELAY;
  FMaxWidth := C_DEFAULT_MAX_WIDTH;
  FShowArrow := True;
  FShowDelay := SystemShowDelay;

  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.Interval := C_TIMER_INTERVAL;
  FTimer.OnTimer := TimerTick;

  // A component made in the code is not loaded: it takes the hints at the first turn of the message loop
  if csDesigning in ComponentState then
  begin
    FState := tsIdle;
  end
  else
  begin
    FState := tsStarting;
    FTimer.Enabled := True;
  end;
end;

destructor TS4YTooltip.Destroy;
begin
  Unhook;
  FLayer := nil;
  FView := nil;

  inherited;
end;

procedure TS4YTooltip.EnsureLayer(const AForm: TFmxObject);
begin
  // The layer over the whole form, shared with the popover: the tooltip is not cut by the panels of the form
  FLayer := TS4YOverlayLayer.ForForm(AForm);
  FLayer.FreeNotification(Self);

  // The view lives in the layer of the form where the tooltip is shown
  if (FView <> nil) and (FView.Parent <> FLayer) then
  begin
    FreeAndNil(FView);
  end;

  if FView = nil then
  begin
    FView := TS4YTooltipView.Create(FLayer);
    FView.Parent := FLayer;
    FView.FreeNotification(Self);
  end;
end;

function TS4YTooltip.FindHoveredControl: TControl;
var
  LClient: TPointF;
  LForm: TCommonCustomForm;
  LObject: IControl;
  LPoint: TPointF;
  I: Integer;
begin
  Result := nil;
  LPoint := Screen.MousePos;

  // The forms of the application, the active one first: the one under the mouse
  for I := -1 to Screen.FormCount - 1 do
  begin
    if I < 0 then
    begin
      LForm := Screen.ActiveForm;
    end
    else
    begin
      LForm := Screen.Forms[I];
    end;

    if (LForm <> nil) and LForm.Visible then
    begin
      LClient := LForm.ScreenToClient(LPoint);

      if TRectF.Create(0, 0, LForm.ClientWidth, LForm.ClientHeight).Contains(LClient) then
      begin
        LObject := LForm.ObjectAtPoint(LPoint);

        if (LObject <> nil) and (LObject.GetObject is TControl) then
        begin
          Result := TControl(LObject.GetObject);
          Exit;
        end;
      end;
    end;
  end;
end;

procedure TS4YTooltip.Hide;
begin
  StopWaiting;

  if (FView <> nil) and FView.Visible then
  begin
    FView.Visible := False;
    FHideWatch := TStopwatch.StartNew;
  end;

  FControl := nil;
end;

procedure TS4YTooltip.HintChanged(Sender: TObject);
var
  LAllow: Boolean;
  LControl: TControl;
  LText: string;
  LTitle: string;
begin
  // The handler that was there goes on working
  if Assigned(FPreviousOnHint) then
  begin
    FPreviousOnHint(Sender);
  end;

  Hide;

  // An empty hint: the mouse left the controls that have one
  if Application.Hint = '' then
  begin
    Exit;
  end;

  // The native tooltip of the platform is turned on at every hint
  SuppressNativeHint;

  LControl := FindHoveredControl;

  if LControl = nil then
  begin
    Exit;
  end;

  SplitHint(Application.Hint, LTitle, LText);
  LAllow := True;

  if Assigned(FOnBeforeShow) then
  begin
    FOnBeforeShow(Self, LControl, LTitle, LText, LAllow);
  end;

  if not LAllow then
  begin
    Exit;
  end;

  FControl := LControl;
  FControl.FreeNotification(Self);
  FText := LText;
  FTitle := LTitle;

  // Right after another tooltip it appears at once, as the native one does
  if FHideWatch.IsRunning and (FHideWatch.ElapsedMilliseconds < C_RESHOW_WINDOW) then
  begin
    ShowNow(FControl, FTitle, FText);
  end
  else
  begin
    FState := tsWaiting;
    FClock := TStopwatch.StartNew;
    FTimer.Enabled := True;
  end;
end;

procedure TS4YTooltip.Hook;
begin
  if FHooked then
  begin
    Exit;
  end;

  if (FCurrent <> nil) and (FCurrent <> Self) then
  begin
    raise EInvalidOperation.CreateFmt(S_TOOLTIP_ALREADY_ACTIVE, [FCurrent.Name]);
  end;

  FCurrent := Self;
  FPreviousOnHint := Application.OnHint;
  Application.OnHint := HintChanged;
  FHooked := True;
end;

function TS4YTooltip.IsAnimationDurationStored: Boolean;
begin
  Result := FAnimationDuration <> C_DEFAULT_ANIMATION_DURATION;
end;

function TS4YTooltip.IsAutoHideDelayStored: Boolean;
begin
  Result := FAutoHideDelay <> C_DEFAULT_AUTO_HIDE_DELAY;
end;

function TS4YTooltip.IsMaxWidthStored: Boolean;
begin
  Result := FMaxWidth <> C_DEFAULT_MAX_WIDTH;
end;

function TS4YTooltip.IsShowDelayStored: Boolean;
begin
  Result := FShowDelay <> SystemShowDelay;
end;

function TS4YTooltip.IsVisible: Boolean;
begin
  Result := (FView <> nil) and FView.Visible;
end;

procedure TS4YTooltip.Loaded;
begin
  inherited;

  if not (csDesigning in ComponentState) then
  begin
    ApplyActive;
  end;
end;

procedure TS4YTooltip.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited;

  if Operation = opRemove then
  begin
    if AComponent = FLayer then
    begin
      FLayer := nil;
      FView := nil;
    end
    else if AComponent = FView then
    begin
      FView := nil;
    end
    else if AComponent = FControl then
    begin
      FControl := nil;
      StopWaiting;
    end;
  end;
end;

procedure TS4YTooltip.SetActive(const Value: Boolean);
begin
  if FActive = Value then
  begin
    Exit;
  end;

  FActive := Value;

  if not (csLoading in ComponentState) and not (csDesigning in ComponentState) then
  begin
    try
      ApplyActive;
    except
      FActive := False;
      raise;
    end;
  end;
end;

procedure TS4YTooltip.SetAnimationDuration(const Value: Integer);
begin
  FAnimationDuration := Max(Value, 0);
end;

procedure TS4YTooltip.SetAutoHideDelay(const Value: Integer);
begin
  FAutoHideDelay := Max(Value, 0);
end;

procedure TS4YTooltip.SetMaxWidth(const Value: Integer);
begin
  FMaxWidth := Max(Value, 1);
end;

procedure TS4YTooltip.SetShowDelay(const Value: Integer);
begin
  FShowDelay := Max(Value, 0);
end;

procedure TS4YTooltip.SetStyleLookup(const Value: string);
begin
  if FStyleLookup = Value then
  begin
    Exit;
  end;

  FStyleLookup := Value;

  // The next tooltip is made with the new style
  Hide;

  if FView <> nil then
  begin
    FView.StyleLookup := Value;
  end;
end;

procedure TS4YTooltip.ShowNow(const AControl: TControl; const ATitle, AText: string);
var
  LAnchor: TRectF;
  LBounds: TRectF;
  LForm: TCommonCustomForm;
  LPoint: TPointF;
  LResult: TS4YTooltipPlacementResult;
  LSize: TSizeF;
begin
  if (AControl = nil) or not (AControl.Root.GetObject is TCommonCustomForm) then
  begin
    Exit;
  end;

  Hide;
  FControl := AControl;
  LForm := TCommonCustomForm(AControl.Root.GetObject);
  EnsureLayer(LForm);

  FView.StyleLookup := FStyleLookup;
  FView.Setup(ATitle, AText, FMaxWidth, FShowArrow);

  // The rectangle that the tooltip points to, in the coordinates of the form, which are the ones of the layer
  if FAnchor = tanCursor then
  begin
    LPoint := LForm.ScreenToClient(Screen.MousePos);
    LAnchor := TRectF.Create(LPoint.X, LPoint.Y, LPoint.X + 1, LPoint.Y + C_CURSOR_HEIGHT);
  end
  else
  begin
    LAnchor := AControl.AbsoluteRect;
  end;

  LBounds := TRectF.Create(0, 0, LForm.ClientWidth, LForm.ClientHeight);

  // The size depends on the side of the arrow: first as if it were above or below, then, if the side is another, again
  LSize := FView.SizeFor(tplBottom);
  LResult := TS4YTooltipPlacer.Calculate(LAnchor, LSize, LBounds, FPlacement, C_ARROW_GAP, FView.ArrowInset);

  if LResult.Side in [tplLeft, tplRight] then
  begin
    LSize := FView.SizeFor(LResult.Side);
    LResult := TS4YTooltipPlacer.Calculate(LAnchor, LSize, LBounds, LResult.Side, C_ARROW_GAP, FView.ArrowInset);
  end;

  FView.Place(LResult.Side, LResult.ArrowOffset, LResult.Bounds.TopLeft);
  FLayer.BringToFront;

  if FAnimated and (FAnimationDuration > 0) and (FView.Scene <> nil) then
  begin
    FView.Opacity := 0;
    FView.Visible := True;
    TAnimator.AnimateFloat(FView, 'Opacity', 1, FAnimationDuration / 1000);
  end
  else
  begin
    FView.Opacity := 1;
    FView.Visible := True;
  end;

  FState := tsShown;
  FClock := TStopwatch.StartNew;
  FTimer.Enabled := True;
end;

class procedure TS4YTooltip.SplitHint(const AHint: string; out ATitle, AText: string);
var
  LPosition: Integer;
begin
  LPosition := AHint.IndexOf(C_HINT_SEPARATOR);

  if LPosition < 0 then
  begin
    ATitle := '';
    AText := AHint;
  end
  else
  begin
    ATitle := AHint.Substring(0, LPosition).Trim;
    AText := AHint.Substring(LPosition + 1).Trim;
  end;

  // A title alone is shown as the text
  if AText = '' then
  begin
    AText := ATitle;
    ATitle := '';
  end;
end;

procedure TS4YTooltip.StopWaiting;
begin
  FState := tsIdle;
  FTimer.Enabled := False;
end;

procedure TS4YTooltip.TimerTick(Sender: TObject);
begin
  case FState of
    tsStarting:
      begin
        StopWaiting;

        if FActive and not (csLoading in ComponentState) then
        begin
          ApplyActive;
        end;
      end;
    tsWaiting:
      begin
        if IsHideRequested then
        begin
          StopWaiting;
        end
        else if FClock.ElapsedMilliseconds >= FShowDelay then
        begin
          ShowNow(FControl, FTitle, FText);
        end;
      end;
    tsShown:
      begin
        if IsHideRequested or (FClock.ElapsedMilliseconds >= FAutoHideDelay) then
        begin
          Hide;
        end;
      end;
  else
    StopWaiting;
  end;
end;

procedure TS4YTooltip.Unhook;
begin
  if not FHooked then
  begin
    Exit;
  end;

  Hide;

  // The handler of the application goes back to the one that was there, if nobody took it after us
  if TMethod(Application.OnHint).Data = Pointer(Self) then
  begin
    Application.OnHint := FPreviousOnHint;
  end;

  FPreviousOnHint := nil;
  FHooked := False;

  if FCurrent = Self then
  begin
    FCurrent := nil;
  end;
end;

end.
