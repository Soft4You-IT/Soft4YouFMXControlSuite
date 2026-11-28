unit Soft4You.FMX.Controls.Toast.Engine;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YToast - the layer over the form, the view of a toast and its animations
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.Diagnostics,
  System.Messaging,

  FMX.Controls,
  FMX.Forms,
  FMX.Layouts,
  FMX.Objects,
  FMX.Types,

  Soft4You.FMX.Controls.Toast.Queue,
  Soft4You.FMX.Controls.Toast.Types;

type
  /// <summary>
  /// The view of a toast: a rounded box with the message, drawn by the style <c>S4YToastStyle</c> (parts background and message).
  /// </summary>
  /// <remarks>
  /// The view is internal: the host of the toasts creates it. The message has at most three lines, then it is cut with an ellipsis.
  /// </remarks>
  TS4YToastView = class(TStyledControl)
  strict private
    FEntry: TS4YToastEntry;
    FHoldLeft: Boolean;
    FMessage: string;
    FMessageText: TText;

    procedure SetMessage(const Value: string);
  protected
    procedure ApplyStyle; override;
    procedure FreeStyle; override;
    function GetDefaultStyleLookupName: string; override;
    function GetStyleObject: TFmxObject; override;
    /// <summary>The minimum height of the view. Zero in the base view.</summary>
    function MinimumHeight: Single; virtual;
    /// <summary>The width that the view takes away from the width of the message: the margins of the message in the base view, plus the parts beside it in a derived view.</summary>
    function ReservedWidth: Single; virtual;
    /// <summary>The height that a text takes with the font and the wrap of the message of the style, in the width.</summary>
    function TextHeight(const AString: string; const AWidth: Single): Single;

    /// <summary>True while a derived view moves itself (a swipe): the host does not set its left.</summary>
    property HoldLeft: Boolean read FHoldLeft write FHoldLeft;
    /// <summary>The text of the style that shows the message, or nil.</summary>
    property MessageText: TText read FMessageText;
  public
    constructor Create(AOwner: TComponent); override;

    /// <summary>Starts the animation that shows the view: it fades in and slides from the offset to the position it has now.</summary>
    procedure AnimateIn(const AOffset: Single; const ADuration: Integer);
    /// <summary>Starts the animation that hides the view (it fades out) and calls the handler when it ends. Without duration the handler is called at once.</summary>
    procedure AnimateOut(const ADuration: Integer; const AOnFinish: TNotifyEvent);
    /// <summary>Moves the view to the position, with an animation when the duration is not zero.</summary>
    procedure MoveTo(const ALeft, ATop: Single; const ADuration: Integer);
    /// <summary>The height that the view needs for the message with the width.</summary>
    function MeasureHeight(const AWidth: Single): Single; virtual;
    /// <summary>Gives the view the message of the queue that it shows. A derived view reads the data of its own kind of entry here.</summary>
    procedure Setup(const AEntry: TS4YToastEntry); virtual;

    /// <summary>The message of the queue that the view shows.</summary>
    property Entry: TS4YToastEntry read FEntry write FEntry;
    /// <summary>The text of the toast.</summary>
    property Message: string read FMessage write SetMessage;
  end;

  TS4YToastViewClass = class of TS4YToastView;

  /// <summary>
  /// What the host tells when a toast has gone: the entry, still valid in the handler, and why.
  /// </summary>
  TS4YToastClosedEvent = procedure(const AEntry: TS4YToastEntry; const AReason: TS4YToastCloseReason) of object;

  /// <summary>
  /// What the host tells when it has made the view of an entry, before it is shown.
  /// </summary>
  TS4YToastViewEvent = procedure(const AView: TS4YToastView) of object;

  /// <summary>
  /// The host of the toasts of a form: it keeps the layer over the form, the queue and the views, and the timer that makes the toasts expire.
  /// </summary>
  /// <remarks>
  /// The host is owned by the form, so it goes with it. The layer is added to the form and is brought to the front every time a toast is shown. It does not take the mouse or the touch where there is no toast.
  /// </remarks>
  TS4YToastHost = class(TComponent)
  strict private
    FAnimationDuration: Integer;
    FForm: TCommonCustomForm;
    FKeyboardHeight: Single;
    FKeyboardSubscription: Integer;
    FLastStamp: Int64;
    FLayer: TLayout;
    FMargin: Single;
    FOnClosed: TS4YToastClosedEvent;
    FOnViewCreated: TS4YToastViewEvent;
    FPauseOnHover: Boolean;
    FPosition: TS4YToastPosition;
    FQueue: TS4YToastQueue;
    FSpacing: Single;
    FTimer: TTimer;
    FViewClass: TS4YToastViewClass;
    FWidth: Single;

    function ActualPosition: TS4YToastPosition;
    function ActualWidth: Single;
    function GetMaxVisible: Integer;
    procedure KeyboardChanged(const Sender: TObject; const AMessage: TMessage);
    procedure LayerResized(Sender: TObject);
    procedure QueueExpire(const AEntry: TS4YToastEntry);
    procedure QueueShow(const AEntry: TS4YToastEntry);
    procedure SetMaxVisible(const Value: Integer);
    procedure TimerTick(Sender: TObject);
    procedure ViewClick(Sender: TObject);
    procedure ViewHidden(Sender: TObject);
    procedure ViewMouseEnter(Sender: TObject);
    procedure ViewMouseLeave(Sender: TObject);
  public
    constructor Create(const AForm: TCommonCustomForm); reintroduce;
    destructor Destroy; override;

    /// <summary>Puts the views in their places, with an animation when Animated is True.</summary>
    procedure Arrange(const Animated: Boolean);
    /// <summary>Closes the message with the id: a visible one with its animation, one that waits at once (the event is fired for both). It does nothing for an id that is not in the queue.</summary>
    procedure Close(const AId: Integer);
    /// <summary>Closes the visible toasts and forgets the ones that wait.</summary>
    procedure CloseAll;
    /// <summary>Closes a visible message with its animation, for the reason, unless it is already going away.</summary>
    procedure CloseEntry(const AEntry: TS4YToastEntry; const AReason: TS4YToastCloseReason);
    /// <summary>Adds a message: it is shown at once when there is a place, else it waits.</summary>
    procedure Show(const AMessage: string; const ADuration: Integer); overload;
    /// <summary>Adds an entry made by the caller (of a derived class), which the queue owns from now on. Returns its id.</summary>
    function Show(const AEntry: TS4YToastEntry): Integer; overload;

    /// <summary>The milliseconds of the animations. Zero: no animation.</summary>
    property AnimationDuration: Integer read FAnimationDuration write FAnimationDuration;
    /// <summary>The form that the layer is on.</summary>
    property Form: TCommonCustomForm read FForm;
    /// <summary>The space between the toasts and the edges of the form.</summary>
    property Margin: Single read FMargin write FMargin;
    /// <summary>How many toasts are visible together at most.</summary>
    property MaxVisible: Integer read GetMaxVisible write SetMaxVisible;
    /// <summary>True: the time of a toast does not run while the mouse is over it.</summary>
    property PauseOnHover: Boolean read FPauseOnHover write FPauseOnHover;
    /// <summary>Where the toasts appear.</summary>
    property Position: TS4YToastPosition read FPosition write FPosition;
    /// <summary>The space between two toasts.</summary>
    property Spacing: Single read FSpacing write FSpacing;
    /// <summary>The class of the views that show the messages. TS4YToastView by default; a derived class gives other parts and look.</summary>
    property ViewClass: TS4YToastViewClass read FViewClass write FViewClass;
    /// <summary>The width of a toast. Zero: it depends on the platform.</summary>
    property Width: Single read FWidth write FWidth;

    /// <summary>A toast has gone: it expired, it was closed or tapped.</summary>
    property OnClosed: TS4YToastClosedEvent read FOnClosed write FOnClosed;
    /// <summary>The view of a message has been made and given its entry, before it is shown: the place to connect the events of a derived view.</summary>
    property OnViewCreated: TS4YToastViewEvent read FOnViewCreated write FOnViewCreated;
  end;

  /// <summary>
  /// The base of the components that show messages over a form (the toast and the snackbar): the settings, the host tied to a form and the choice of the form.
  /// </summary>
  /// <remarks>
  /// The settings are protected: a derived component publishes the ones it needs, with its own defaults. The host is made the first time a message is shown and gets the settings at every message.
  /// </remarks>
  TS4YCustomToast = class(TComponent)
  public const
    C_DEFAULT_ANIMATION_DURATION = 200;
    C_DEFAULT_MARGIN = 16;
    C_DEFAULT_SPACING = 8;
  strict private
    FHost: TS4YToastHost;

    procedure HostClosedHandler(const AEntry: TS4YToastEntry; const AReason: TS4YToastCloseReason);
    function ResolveForm: TCommonCustomForm;
  protected
    FAnimationDuration: Integer;
    FDuration: Integer;
    FMargin: Single;
    FMaxVisible: Integer;
    FPauseOnHover: Boolean;
    FPosition: TS4YToastPosition;
    FSpacing: Single;
    FWidth: Single;

    /// <summary>The host of the form, made if it does not exist and given the settings. Nil at design time or when there is no form.</summary>
    function GetHost: TS4YToastHost;
    /// <summary>The host has just been made: a derived component sets the class of its views and its events here.</summary>
    procedure HostCreated(const AHost: TS4YToastHost); virtual;
    /// <summary>A message has gone.</summary>
    procedure HostClosed(const AEntry: TS4YToastEntry; const AReason: TS4YToastCloseReason); virtual;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    /// <summary>The duration of a message: the one asked, or the one of the component when it is negative.</summary>
    function ResolveDuration(const ADuration: Integer): Integer;

    /// <summary>The host of the form, nil until a message has been shown. It does not make it, GetHost does.</summary>
    property Host: TS4YToastHost read FHost;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    /// <summary>Closes the visible messages and forgets the ones that wait.</summary>
    procedure CloseAll;
  end;

implementation

uses
  System.Math,
  System.SysUtils,
  System.Types,
  System.UITypes,

  FMX.Ani,
  FMX.Graphics,
  FMX.Styles,
  FMX.TextLayout;

{$IF DEFINED(IOS)}
{$R Soft4You.FMX.Controls.Toast.ios.res}
{$ELSEIF DEFINED(MACOS)}
{$R Soft4You.FMX.Controls.Toast.mac.res}
{$ELSEIF DEFINED(ANDROID)}
{$R Soft4You.FMX.Controls.Toast.android.res}
{$ELSEIF DEFINED(MSWINDOWS)}
{$R Soft4You.FMX.Controls.Toast.win.res}
{$ENDIF}

const
  C_DEFAULT_DESKTOP_WIDTH = 360;
  C_DEFAULT_FONT_SIZE = 14;
  C_DEFAULT_MOBILE_MAX_WIDTH = 560;
  C_DEFAULT_PADDING_HORIZONTAL = 16;
  C_DEFAULT_PADDING_VERTICAL = 12;
  C_MAX_LINES = 3;
  C_MILLISECONDS_PER_SECOND = 1000;
  C_SLIDE_OFFSET = 16;
  C_STYLE_MESSAGE = 'message';                       // Not localize
  C_STYLE_NAME = 'S4YToastStyle';                    // Not localize
  C_TEXT_LINE_FACTOR = 1.4;
  C_TEXT_MAX_HEIGHT = 10000;
  C_TIMER_INTERVAL = 50;

{ TS4YToastView }

constructor TS4YToastView.Create(AOwner: TComponent);
begin
  inherited;

  HitTest := True;
  Cursor := crHandPoint;
end;

procedure TS4YToastView.AnimateIn(const AOffset: Single; const ADuration: Integer);
begin
  if ADuration <= 0 then
  begin
    Opacity := 1;
    Exit;
  end;

  Opacity := 0;
  Position.Y := Position.Y + AOffset;
  TAnimator.AnimateFloat(Self, 'Opacity', 1, ADuration / C_MILLISECONDS_PER_SECOND);
  TAnimator.AnimateFloat(Self, 'Position.Y', Position.Y - AOffset, ADuration / C_MILLISECONDS_PER_SECOND);
end;

procedure TS4YToastView.AnimateOut(const ADuration: Integer; const AOnFinish: TNotifyEvent);
var
  LAnimation: TFloatAnimation;
begin
  if ADuration <= 0 then
  begin
    AOnFinish(Self);
    Exit;
  end;

  // The animation is a child of the view: the handler gets it as the sender
  LAnimation := TFloatAnimation.Create(Self);
  LAnimation.Parent := Self;
  LAnimation.PropertyName := 'Opacity';
  LAnimation.StartFromCurrent := True;
  LAnimation.StopValue := 0;
  LAnimation.Duration := ADuration / C_MILLISECONDS_PER_SECOND;
  LAnimation.OnFinish := AOnFinish;
  LAnimation.Start;
end;

procedure TS4YToastView.ApplyStyle;
begin
  inherited;

  FindStyleResource<TText>(C_STYLE_MESSAGE, FMessageText);

  if FMessageText <> nil then
  begin
    FMessageText.Text := FMessage;
  end;
end;

procedure TS4YToastView.FreeStyle;
begin
  FMessageText := nil;

  inherited;
end;

function TS4YToastView.GetDefaultStyleLookupName: string;
begin
  Result := C_STYLE_NAME;
end;

function TS4YToastView.GetStyleObject: TFmxObject;
begin
  // The style named by StyleLookup or, when it is empty, S4YToastStyle, in the style book or in the
  // active style; else the default style linked into the package.
  Result := LookupStyleObject(Self, GetStyleContext, Scene, StyleLookup, GetDefaultStyleLookupName, '', True);

  if not Assigned(Result) then
  begin
    Result := TStyleStreaming.LoadFromResource(HInstance, GetDefaultStyleLookupName, RT_RCDATA);
  end;
end;

function TS4YToastView.MeasureHeight(const AWidth: Single): Single;
var
  LLineHeight: Single;
  LMarginsVertical: Single;
  LTextWidth: Single;
begin
  if FMessageText <> nil then
  begin
    LMarginsVertical := FMessageText.Margins.Top + FMessageText.Margins.Bottom;
  end
  else
  begin
    LMarginsVertical := 2 * C_DEFAULT_PADDING_VERTICAL;
  end;

  // At most three lines: what goes beyond is cut by the trimming of the text
  LTextWidth := AWidth - ReservedWidth;
  LLineHeight := TextHeight('Wg', LTextWidth);
  Result := Max(Min(TextHeight(FMessage, LTextWidth), C_MAX_LINES * LLineHeight) + LMarginsVertical, MinimumHeight);
end;

function TS4YToastView.MinimumHeight: Single;
begin
  Result := 0;
end;

function TS4YToastView.ReservedWidth: Single;
begin
  if FMessageText <> nil then
  begin
    Result := FMessageText.Margins.Left + FMessageText.Margins.Right;
  end
  else
  begin
    Result := 2 * C_DEFAULT_PADDING_HORIZONTAL;
  end;
end;

procedure TS4YToastView.MoveTo(const ALeft, ATop: Single; const ADuration: Integer);
begin
  if not FHoldLeft then
  begin
    Position.X := ALeft;
  end;

  if (ADuration <= 0) or SameValue(Position.Y, ATop) then
  begin
    Position.Y := ATop;
  end
  else
  begin
    TAnimator.AnimateFloat(Self, 'Position.Y', ATop, ADuration / C_MILLISECONDS_PER_SECOND);
  end;
end;

procedure TS4YToastView.Setup(const AEntry: TS4YToastEntry);
begin
  FEntry := AEntry;
  SetMessage(AEntry.Message);
end;

procedure TS4YToastView.SetMessage(const Value: string);
begin
  FMessage := Value;

  if FMessageText <> nil then
  begin
    FMessageText.Text := FMessage;
  end;
end;

function TS4YToastView.TextHeight(const AString: string; const AWidth: Single): Single;
var
  LLayout: TTextLayout;
begin
  // Without the text of the style there is nothing to measure: a line of the default font size
  if FMessageText = nil then
  begin
    Result := Ceil(C_DEFAULT_FONT_SIZE * C_TEXT_LINE_FACTOR);
    Exit;
  end;

  // The height that the text takes with the font, the wrap and the width of the style, as it is drawn
  LLayout := TTextLayoutManager.DefaultTextLayout.Create;
  try
    LLayout.BeginUpdate;
    try
      LLayout.Text := AString;
      LLayout.Font.Assign(FMessageText.Font);
      LLayout.WordWrap := FMessageText.WordWrap;
      LLayout.Trimming := FMessageText.Trimming;
      LLayout.MaxSize := TPointF.Create(Max(AWidth, 1), C_TEXT_MAX_HEIGHT);
    finally
      LLayout.EndUpdate;
    end;

    Result := Ceil(LLayout.TextHeight);
  finally
    LLayout.Free;
  end;
end;

{ TS4YCustomToast }

const
  C_AUTO_MAX_VISIBLE_DESKTOP = 3;
  C_AUTO_MAX_VISIBLE_MOBILE = 1;

constructor TS4YCustomToast.Create(AOwner: TComponent);
begin
  inherited;

  FAnimationDuration := C_DEFAULT_ANIMATION_DURATION;
  FMargin := C_DEFAULT_MARGIN;
  FPauseOnHover := True;
  FPosition := tpAuto;
  FSpacing := C_DEFAULT_SPACING;
end;

destructor TS4YCustomToast.Destroy;
begin
  if FHost <> nil then
  begin
    FHost.OnClosed := nil;
    FHost.OnViewCreated := nil;
    FHost.RemoveFreeNotification(Self);
  end;

  inherited;
end;

procedure TS4YCustomToast.CloseAll;
begin
  if FHost <> nil then
  begin
    FHost.CloseAll;
  end;
end;

function TS4YCustomToast.GetHost: TS4YToastHost;
var
  LForm: TCommonCustomForm;
begin
  Result := nil;

  if csDesigning in ComponentState then
  begin
    Exit;
  end;

  LForm := ResolveForm;

  if LForm = nil then
  begin
    Exit;
  end;

  // The host is tied to a form: with another form the old one goes
  if (FHost <> nil) and (FHost.Form <> LForm) then
  begin
    FHost.OnClosed := nil;
    FHost.OnViewCreated := nil;
    FHost.RemoveFreeNotification(Self);
    FHost.Free;
    FHost := nil;
  end;

  if FHost = nil then
  begin
    FHost := TS4YToastHost.Create(LForm);
    FHost.FreeNotification(Self);
    FHost.OnClosed := HostClosedHandler;
    HostCreated(FHost);
  end;

  FHost.AnimationDuration := FAnimationDuration;
  FHost.Margin := FMargin;
  FHost.PauseOnHover := FPauseOnHover;
  FHost.Position := FPosition;
  FHost.Spacing := FSpacing;
  FHost.Width := FWidth;

  if FMaxVisible > 0 then
  begin
    FHost.MaxVisible := FMaxVisible;
  end
  else
  begin
    {$IF DEFINED(IOS) OR DEFINED(ANDROID)}
    FHost.MaxVisible := C_AUTO_MAX_VISIBLE_MOBILE;
    {$ELSE}
    FHost.MaxVisible := C_AUTO_MAX_VISIBLE_DESKTOP;
    {$ENDIF}
  end;

  Result := FHost;
end;

procedure TS4YCustomToast.HostClosed(const AEntry: TS4YToastEntry; const AReason: TS4YToastCloseReason);
begin
  // The derived component tells its own event
end;

procedure TS4YCustomToast.HostClosedHandler(const AEntry: TS4YToastEntry; const AReason: TS4YToastCloseReason);
begin
  HostClosed(AEntry, AReason);
end;

procedure TS4YCustomToast.HostCreated(const AHost: TS4YToastHost);
begin
  // Nothing in the base component
end;

procedure TS4YCustomToast.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited;

  // The host goes with its form
  if (Operation = opRemove) and (AComponent = FHost) then
  begin
    FHost := nil;
  end;
end;

function TS4YCustomToast.ResolveDuration(const ADuration: Integer): Integer;
begin
  if ADuration < 0 then
  begin
    Result := FDuration;
  end
  else
  begin
    Result := ADuration;
  end;
end;

function TS4YCustomToast.ResolveForm: TCommonCustomForm;
begin
  Result := nil;

  if Owner is TCommonCustomForm then
  begin
    Result := TCommonCustomForm(Owner);
  end;

  if (Result = nil) and (Screen <> nil) then
  begin
    Result := Screen.ActiveForm;
  end;

  if Result = nil then
  begin
    Result := Application.MainForm;
  end;
end;

{ TS4YToastHost }

constructor TS4YToastHost.Create(const AForm: TCommonCustomForm);
begin
  inherited Create(AForm);

  FForm := AForm;
  FAnimationDuration := 200;
  FMargin := 16;
  FPauseOnHover := True;
  FPosition := tpAuto;
  FSpacing := 8;
  FViewClass := TS4YToastView;

  FQueue := TS4YToastQueue.Create;
  FQueue.OnExpire := QueueExpire;
  FQueue.OnShow := QueueShow;

  FLayer := TLayout.Create(Self);
  FLayer.HitTest := False;
  FLayer.Align := TAlignLayout.Client;
  FLayer.OnResized := LayerResized;
  FLayer.Parent := FForm;

  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.Interval := C_TIMER_INTERVAL;
  FTimer.OnTimer := TimerTick;

  {$IF DEFINED(IOS) OR DEFINED(ANDROID)}
  // The toasts at the bottom go up over the virtual keyboard
  FKeyboardSubscription := TMessageManager.DefaultManager.SubscribeToMessage(TVKStateChangeMessage, KeyboardChanged);
  {$ENDIF}
end;

destructor TS4YToastHost.Destroy;
begin
  {$IF DEFINED(IOS) OR DEFINED(ANDROID)}
  TMessageManager.DefaultManager.Unsubscribe(TVKStateChangeMessage, FKeyboardSubscription);
  {$ENDIF}

  FTimer.Enabled := False;
  FQueue.OnExpire := nil;
  FQueue.OnShow := nil;
  FQueue.Free;

  inherited;
end;

function TS4YToastHost.ActualPosition: TS4YToastPosition;
begin
  Result := FPosition;

  if Result = tpAuto then
  begin
    {$IF DEFINED(IOS) OR DEFINED(ANDROID)}
    Result := tpBottom;
    {$ELSE}
    Result := tpBottomRight;
    {$ENDIF}
  end;
end;

function TS4YToastHost.ActualWidth: Single;
var
  LAvailable: Single;
begin
  LAvailable := Max(FLayer.Width - 2 * FMargin, 1);

  if FWidth > 0 then
  begin
    Result := Min(FWidth, LAvailable);
  end
  else
  begin
    {$IF DEFINED(IOS) OR DEFINED(ANDROID)}
    Result := Min(LAvailable, C_DEFAULT_MOBILE_MAX_WIDTH);
    {$ELSE}
    Result := Min(LAvailable, C_DEFAULT_DESKTOP_WIDTH);
    {$ENDIF}
  end;
end;

procedure TS4YToastHost.Arrange(const Animated: Boolean);
var
  LAnimation: Integer;
  LIndex: Integer;
  LLeft: Single;
  LOffset: Single;
  LPosition: TS4YToastPosition;
  LTop: Single;
  LTotal: Single;
  LView: TS4YToastView;
  LWidth: Single;
begin
  if FQueue.VisibleCount = 0 then
  begin
    Exit;
  end;

  LPosition := ActualPosition;
  LWidth := ActualWidth;

  if Animated then
  begin
    LAnimation := FAnimationDuration;
  end
  else
  begin
    LAnimation := 0;
  end;

  // The height of the stack, to center it and to start from the edge
  LTotal := 0;

  for LIndex := 0 to FQueue.VisibleCount - 1 do
  begin
    LView := TS4YToastView(FQueue.Visible[LIndex].Data);
    LView.Width := LWidth;
    LView.Height := LView.MeasureHeight(LWidth);
    LTotal := LTotal + LView.Height;

    if LIndex > 0 then
    begin
      LTotal := LTotal + FSpacing;
    end;
  end;

  if LPosition in [tpTopRight, tpBottomRight] then
  begin
    LLeft := FLayer.Width - FMargin - LWidth;
  end
  else
  begin
    LLeft := (FLayer.Width - LWidth) / 2;
  end;

  LOffset := 0;

  for LIndex := 0 to FQueue.VisibleCount - 1 do
  begin
    LView := TS4YToastView(FQueue.Visible[LIndex].Data);

    case LPosition of
      tpTop, tpTopRight:
        LTop := FMargin + LOffset;
      tpCenter:
        LTop := (FLayer.Height - LTotal) / 2 + LOffset;
    else
      // At the bottom the first toast is the nearest to the edge (over the keyboard), the next ones go up
      LTop := FLayer.Height - FKeyboardHeight - FMargin - LOffset - LView.Height;
    end;

    LView.MoveTo(LLeft, LTop, LAnimation);
    LOffset := LOffset + LView.Height + FSpacing;
  end;
end;

procedure TS4YToastHost.Close(const AId: Integer);
var
  LEntry: TS4YToastEntry;
begin
  LEntry := FQueue.FindVisible(AId);

  if LEntry <> nil then
  begin
    CloseEntry(LEntry, tcrCommand);
    Exit;
  end;

  // A message that waits has no view: it goes at once
  LEntry := FQueue.ExtractPending(AId);

  if LEntry <> nil then
  begin
    try
      if Assigned(FOnClosed) then
      begin
        FOnClosed(LEntry, tcrCommand);
      end;
    finally
      LEntry.Free;
    end;
  end;
end;

procedure TS4YToastHost.CloseAll;
var
  LEntries: TArray<TS4YToastEntry>;
  LEntry: TS4YToastEntry;
  LIndex: Integer;
begin
  FQueue.ClearPending;

  SetLength(LEntries, FQueue.VisibleCount);

  for LIndex := 0 to FQueue.VisibleCount - 1 do
  begin
    LEntries[LIndex] := FQueue.Visible[LIndex];
  end;

  for LEntry in LEntries do
  begin
    CloseEntry(LEntry, tcrCommand);
  end;
end;

procedure TS4YToastHost.CloseEntry(const AEntry: TS4YToastEntry; const AReason: TS4YToastCloseReason);
var
  LView: TS4YToastView;
begin
  if AEntry.Closing then
  begin
    Exit;
  end;

  LView := TS4YToastView(AEntry.Data);
  AEntry.Closing := True;
  AEntry.CloseReason := AReason;
  LView.HitTest := False;
  LView.AnimateOut(FAnimationDuration, ViewHidden);
end;

function TS4YToastHost.GetMaxVisible: Integer;
begin
  Result := FQueue.MaxVisible;
end;

procedure TS4YToastHost.KeyboardChanged(const Sender: TObject; const AMessage: TMessage);
var
  LMessage: TVKStateChangeMessage;
begin
  LMessage := TVKStateChangeMessage(AMessage);

  if LMessage.KeyboardVisible then
  begin
    FKeyboardHeight := LMessage.KeyboardBounds.Height;
  end
  else
  begin
    FKeyboardHeight := 0;
  end;

  Arrange(True);
end;

procedure TS4YToastHost.LayerResized(Sender: TObject);
begin
  Arrange(False);
end;

procedure TS4YToastHost.QueueExpire(const AEntry: TS4YToastEntry);
begin
  // The queue has already marked the entry as closing
  TS4YToastView(AEntry.Data).HitTest := False;
  TS4YToastView(AEntry.Data).AnimateOut(FAnimationDuration, ViewHidden);
end;

procedure TS4YToastHost.QueueShow(const AEntry: TS4YToastEntry);
var
  LView: TS4YToastView;
begin
  LView := FViewClass.Create(nil);
  LView.Setup(AEntry);
  LView.OnClick := ViewClick;
  LView.OnMouseEnter := ViewMouseEnter;
  LView.OnMouseLeave := ViewMouseLeave;
  AEntry.Data := LView;

  if Assigned(FOnViewCreated) then
  begin
    FOnViewCreated(LView);
  end;

  // The style is applied before the layout, because the height depends on the font of the style
  LView.Opacity := 0;
  FLayer.AddObject(LView);
  LView.ApplyStyleLookup;
  FLayer.BringToFront;

  Arrange(False);

  // It slides from the edge of the position toward its place
  if ActualPosition in [tpTop, tpTopRight] then
  begin
    LView.AnimateIn(-C_SLIDE_OFFSET, FAnimationDuration);
  end
  else
  begin
    LView.AnimateIn(C_SLIDE_OFFSET, FAnimationDuration);
  end;

  FLastStamp := TStopwatch.GetTimeStamp;
  FTimer.Enabled := True;
end;

procedure TS4YToastHost.SetMaxVisible(const Value: Integer);
begin
  FQueue.MaxVisible := Value;
end;

procedure TS4YToastHost.Show(const AMessage: string; const ADuration: Integer);
begin
  FQueue.Add(AMessage, ADuration);
end;

function TS4YToastHost.Show(const AEntry: TS4YToastEntry): Integer;
begin
  // The id is read first: the entry can be shown, and later freed, inside Add
  Result := AEntry.Id;
  FQueue.Add(AEntry);
end;

procedure TS4YToastHost.TimerTick(Sender: TObject);
var
  LElapsed: Integer;
  LStamp: Int64;
begin
  LStamp := TStopwatch.GetTimeStamp;
  LElapsed := Round((LStamp - FLastStamp) * C_MILLISECONDS_PER_SECOND / TStopwatch.Frequency);
  FLastStamp := LStamp;
  FQueue.Advance(LElapsed);

  if FQueue.VisibleCount = 0 then
  begin
    FTimer.Enabled := False;
  end;
end;

procedure TS4YToastHost.ViewClick(Sender: TObject);
var
  LEntry: TS4YToastEntry;
begin
  LEntry := TS4YToastView(Sender).Entry;

  if LEntry <> nil then
  begin
    CloseEntry(LEntry, tcrDismissed);
  end;
end;

procedure TS4YToastHost.ViewHidden(Sender: TObject);
var
  LEntry: TS4YToastEntry;
  LView: TS4YToastView;
begin
  // The animation that ends is a child of the view
  if Sender is TS4YToastView then
  begin
    LView := TS4YToastView(Sender);
  end
  else
  begin
    LView := TS4YToastView(TFmxObject(Sender).Parent);
  end;

  LEntry := LView.Entry;

  // The view leaves the layer at once and is freed when the animation has finished its handler
  LView.Parent := nil;
  LView.Entry := nil;
  LEntry.Data := nil;
  TThread.ForceQueue(nil,
    procedure
    begin
      LView.Free;
    end);

  // The event is fired while the entry exists: Remove frees it
  if Assigned(FOnClosed) then
  begin
    FOnClosed(LEntry, LEntry.CloseReason);
  end;

  FQueue.Remove(LEntry);
  Arrange(True);
end;

procedure TS4YToastHost.ViewMouseEnter(Sender: TObject);
begin
  if FPauseOnHover and (TS4YToastView(Sender).Entry <> nil) then
  begin
    TS4YToastView(Sender).Entry.Paused := True;
  end;
end;

procedure TS4YToastHost.ViewMouseLeave(Sender: TObject);
begin
  if TS4YToastView(Sender).Entry <> nil then
  begin
    TS4YToastView(Sender).Entry.Paused := False;
  end;
end;

end.
