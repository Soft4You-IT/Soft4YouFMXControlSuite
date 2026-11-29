unit Soft4You.FMX.Controls.Popover;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YPopover - a box with an arrow, next to a control, that shows a frame
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.Types,
  System.UITypes,

  FMX.Controls,
  FMX.Forms,
  FMX.Objects,
  FMX.Types,

  Soft4You.FMX.Controls.Popover.Types,
  Soft4You.FMX.Controls.Popover.View,
  Soft4You.FMX.Controls.Tooltip.Layer,
  Soft4You.FMX.Controls.Tooltip.Types;

type
  TS4YPopover = class;

  /// <summary>The popover has closed.</summary>
  TS4YPopoverClosedEvent = procedure(Sender: TObject; const AReason: TS4YPopoverCloseReason) of object;

  /// <summary>The popover is about to close: <c>CanClose</c> False keeps it open.</summary>
  TS4YPopoverClosingEvent = procedure(Sender: TObject; const AReason: TS4YPopoverCloseReason;
    var CanClose: Boolean) of object;

  /// <summary>
  /// The base of the frames that a popover shows: the frame of the application is derived from it, and it is designed in the designer of the frames, outside the form.
  /// </summary>
  /// <remarks>
  /// The popover puts the frame in a box with an arrow. The frame can have a <c>Title</c> and a close button, that the box shows in a header, and it knows the popover (<c>Popover</c>) and the control that opened it (<c>Target</c>), and can close it (<c>ClosePopover</c>). The virtual methods <c>DoPopoverShow</c>, <c>DoPopoverClosing</c> and <c>DoPopoverClosed</c>, and the events with the same names, tell the frame what happens to the popover.
  /// A frame of the application is made in the IDE as any frame, and its ancestor is changed in the source from <c>TFrame</c> to <c>TS4YPopoverFrame</c>.
  /// </remarks>
  TS4YPopoverFrame = class(TFrame)
  strict private
    FOnPopoverClosed: TS4YPopoverClosedEvent;
    FOnPopoverClosing: TS4YPopoverClosingEvent;
    FOnPopoverShow: TNotifyEvent;
    FShowCloseButton: Boolean;
    FTitle: string;

    function GetTarget: TControl;
  private
    FPopover: TS4YPopover;
  protected
    /// <summary>The popover closed: it fires <c>OnPopoverClosed</c>.</summary>
    procedure DoPopoverClosed(const AReason: TS4YPopoverCloseReason); virtual;
    /// <summary>The popover is about to close: it fires <c>OnPopoverClosing</c>. <c>CanClose</c> False keeps it open.</summary>
    procedure DoPopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean); virtual;
    /// <summary>The popover opened and shows the frame: it fires <c>OnPopoverShow</c>.</summary>
    procedure DoPopoverShow; virtual;
  public
    /// <summary>Closes the popover that shows the frame.</summary>
    procedure ClosePopover;
    /// <summary>Esc closes the popover when the frame has the focus.</summary>
    procedure KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState); override;

    /// <summary>The popover that shows the frame; nil if the frame is not shown by one.</summary>
    property Popover: TS4YPopover read FPopover;
    /// <summary>The control that the popover was opened for; nil when the popover is closed or was opened at a point.</summary>
    property Target: TControl read GetTarget;
  published
    /// <summary>True: the header of the box has a button that closes the popover. The default is False.</summary>
    property ShowCloseButton: Boolean read FShowCloseButton write FShowCloseButton default False;
    /// <summary>The title in the header of the box. Without a title and without the close button there is no header.</summary>
    property Title: string read FTitle write FTitle;

    /// <summary>The popover has closed.</summary>
    property OnPopoverClosed: TS4YPopoverClosedEvent read FOnPopoverClosed write FOnPopoverClosed;
    /// <summary>The popover is about to close: <c>CanClose</c> False keeps it open.</summary>
    property OnPopoverClosing: TS4YPopoverClosingEvent read FOnPopoverClosing write FOnPopoverClosing;
    /// <summary>The popover has opened and shows the frame.</summary>
    property OnPopoverShow: TNotifyEvent read FOnPopoverShow write FOnPopoverShow;
  end;

  /// <summary>The class of the frames that a popover can show.</summary>
  TS4YPopoverFrameClass = class of TS4YPopoverFrame;

  /// <summary>Makes the frame that the popover shows: <c>AContent</c> is made with the popover (<c>Sender</c>) as owner, and the popover frees it.</summary>
  TS4YPopoverCreateContentEvent = procedure(Sender: TObject; var AContent: TS4YPopoverFrame) of object;

  /// <summary>
  /// A popover: a box with an arrow, shown next to a control, that holds a frame of the application with what the user needs (a filter, a form, a menu of choices).
  /// </summary>
  /// <remarks>
  /// The popover is a component that is put in a form, and it opens from the code, in the event that you choose: <c>Popover.Open(Button)</c> in the <c>OnClick</c> of a button. The frame is the class <c>ContentClass</c> (a descendant of <c>TS4YPopoverFrame</c>, designed in the designer of the frames) or the one made by <c>OnCreateContent</c>; it is made at the first opening.
  /// The box is shown in a layer over the form, so that it is not cut by the panels of the form: below the control, above it, or on the sides (<c>Placement</c>), moved inside the form, with the arrow that points at the control. Only one popover is open at a time. A click outside closes it, and the click does not reach the control below. Esc closes it too.
  /// The look comes from the style <c>S4YPopoverStyle</c>: background with the arrow, header, title, close button and the line under the header.
  /// </remarks>
  TS4YPopover = class(TComponent)
  public const
    /// <summary>The milliseconds of the fade in of the box.</summary>
    C_DEFAULT_ANIMATION_DURATION = 120;
  strict private
    FAnimated: Boolean;
    FAnimationDuration: Integer;
    FCacheContent: Boolean;
    FCloseOnOutsideClick: Boolean;
    FContent: TS4YPopoverFrame;
    FContentClass: TS4YPopoverFrameClass;
    FIsOpen: Boolean;
    FLayer: TS4YOverlayLayer;
    FOnBeforeClose: TS4YPopoverClosingEvent;
    FOnClose: TS4YPopoverClosedEvent;
    FOnCreateContent: TS4YPopoverCreateContentEvent;
    FOnShow: TNotifyEvent;
    FPlacement: TS4YTooltipPlacement;
    FShowArrow: Boolean;
    FStyleLookup: string;
    FTarget: TControl;
    FTimer: TTimer;
    FVeil: TRectangle;
    FView: TS4YPopoverView;
    // The popover that is open: one for the application (class fields go after the others)
    class var FOpenPopover: TS4YPopover;

    procedure CloseButtonClick(Sender: TObject);
    procedure CreateContent;
    procedure DoOpen(const AForm: TCommonCustomForm; const ATarget: TControl; const AAnchor: TRectF);
    function IsAnimationDurationStored: Boolean;
    procedure SetAnimationDuration(const Value: Integer);
    procedure TimerTick(Sender: TObject);
    procedure VeilMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
  private
    function CloseWithReason(const AReason: TS4YPopoverCloseReason; const Force: Boolean): Boolean;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    /// <summary>Closes the popover. It does nothing when it is closed. The events can keep it open: the result tells if it closed.</summary>
    function Close: Boolean;
    /// <summary>Opens the popover next to <c>AControl</c>: the frame appears in the box, with the arrow that points at the control. If it is already open it closes first, and another popover that is open closes.</summary>
    procedure Open(const AControl: TControl);
    /// <summary>Opens the popover at a point of a form, in the coordinates of its client area, with the arrow that points at it: for a menu on the right click, for example.</summary>
    procedure OpenAt(const AForm: TCommonCustomForm; const AClientPoint: TPointF);
    /// <summary>Closes the popover if it is open next to <c>AControl</c>, else opens it next to it.</summary>
    procedure Toggle(const AControl: TControl);

    /// <summary>The frame that the popover shows; nil before the first opening, and after the close when <c>CacheContent</c> is False.</summary>
    property Content: TS4YPopoverFrame read FContent;
    /// <summary>The class of the frame that the popover shows. Set it before the first opening, usually in the <c>OnCreate</c> of the form; <c>OnCreateContent</c> makes the frame instead when it is handled.</summary>
    property ContentClass: TS4YPopoverFrameClass read FContentClass write FContentClass;
    /// <summary>True while the popover is open.</summary>
    property IsOpen: Boolean read FIsOpen;
    /// <summary>The control that the popover was opened for; nil when it is closed or was opened at a point.</summary>
    property Target: TControl read FTarget;
  published
    /// <summary>True: the box fades in. The default is True.</summary>
    property Animated: Boolean read FAnimated write FAnimated default True;
    /// <summary>The milliseconds of the fade in. The default is 120.</summary>
    property AnimationDuration: Integer read FAnimationDuration write SetAnimationDuration stored IsAnimationDurationStored;
    /// <summary>True: the frame is kept between the openings, with what the user wrote in it. False: it is freed when the popover closes, and made again when it opens. The default is True.</summary>
    property CacheContent: Boolean read FCacheContent write FCacheContent default True;
    /// <summary>True: a click outside the popover closes it, and the click does not reach the control below. The default is True.</summary>
    property CloseOnOutsideClick: Boolean read FCloseOnOutsideClick write FCloseOnOutsideClick default True;
    /// <summary>The side of the control where the box is shown; <c>tplAuto</c> (the default) is below it, or above if there is no room. The side changes anyway when the box does not fit.</summary>
    property Placement: TS4YTooltipPlacement read FPlacement write FPlacement default tplAuto;
    /// <summary>True: the box has an arrow that points to the control. The default is True.</summary>
    property ShowArrow: Boolean read FShowArrow write FShowArrow default True;
    /// <summary>The name of the style of the box. Empty (the default): <c>S4YPopoverStyle</c>.</summary>
    property StyleLookup: string read FStyleLookup write FStyleLookup;

    /// <summary>The popover is about to close: <c>CanClose</c> False keeps it open.</summary>
    property OnBeforeClose: TS4YPopoverClosingEvent read FOnBeforeClose write FOnBeforeClose;
    /// <summary>The popover has closed, with the reason.</summary>
    property OnClose: TS4YPopoverClosedEvent read FOnClose write FOnClose;
    /// <summary>Makes the frame that the popover shows, instead of <c>ContentClass</c>.</summary>
    property OnCreateContent: TS4YPopoverCreateContentEvent read FOnCreateContent write FOnCreateContent;
    /// <summary>The popover has opened and shows the frame.</summary>
    property OnShow: TNotifyEvent read FOnShow write FOnShow;
  end;

implementation

uses
  System.Math,
  System.SysUtils,

  FMX.Ani,
  FMX.Graphics,

  Soft4You.FMX.Controls.Popover.Strings,
  Soft4You.FMX.Controls.Tooltip.Native,
  Soft4You.FMX.Controls.Tooltip.Placement;

const
  C_ARROW_GAP = 2;
  C_EDGE_MARGIN = 4;
  C_TIMER_INTERVAL = 50;

{ TS4YPopoverFrame }

procedure TS4YPopoverFrame.ClosePopover;
begin
  if FPopover <> nil then
  begin
    FPopover.Close;
  end;
end;

procedure TS4YPopoverFrame.DoPopoverClosed(const AReason: TS4YPopoverCloseReason);
begin
  if Assigned(FOnPopoverClosed) then
  begin
    FOnPopoverClosed(Self, AReason);
  end;
end;

procedure TS4YPopoverFrame.DoPopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
begin
  if Assigned(FOnPopoverClosing) then
  begin
    FOnPopoverClosing(Self, AReason, CanClose);
  end;
end;

procedure TS4YPopoverFrame.DoPopoverShow;
begin
  if Assigned(FOnPopoverShow) then
  begin
    FOnPopoverShow(Self);
  end;
end;

function TS4YPopoverFrame.GetTarget: TControl;
begin
  if FPopover <> nil then
  begin
    Result := FPopover.Target;
  end
  else
  begin
    Result := nil;
  end;
end;

procedure TS4YPopoverFrame.KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState);
begin
  // Esc closes the popover when the frame has the focus
  if (Key = vkEscape) and (FPopover <> nil) and FPopover.IsOpen then
  begin
    Key := 0;
    FPopover.CloseWithReason(pcrEscape, False);
  end
  else
  begin
    inherited;
  end;
end;

{ TS4YPopover }

procedure TS4YPopover.CloseButtonClick(Sender: TObject);
begin
  CloseWithReason(pcrCloseButton, False);
end;

function TS4YPopover.Close: Boolean;
begin
  Result := CloseWithReason(pcrCode, False);
end;

function TS4YPopover.CloseWithReason(const AReason: TS4YPopoverCloseReason; const Force: Boolean): Boolean;
var
  LAllow: Boolean;
begin
  Result := not FIsOpen;

  if Result then
  begin
    Exit;
  end;

  // The frame and the event can keep the popover open, except when another one opens
  LAllow := True;

  if not Force then
  begin
    if FContent <> nil then
    begin
      FContent.DoPopoverClosing(AReason, LAllow);
    end;

    if LAllow and Assigned(FOnBeforeClose) then
    begin
      FOnBeforeClose(Self, AReason, LAllow);
    end;

    if not LAllow then
    begin
      Exit;
    end;
  end;

  FTimer.Enabled := False;
  FIsOpen := False;
  FOpenPopover := nil;
  FreeAndNil(FVeil);

  if FView <> nil then
  begin
    FView.Visible := False;
  end;

  FTarget := nil;

  if FContent <> nil then
  begin
    // The frame leaves the box: it is kept, or freed, according to CacheContent
    FContent.Parent := nil;
    FContent.DoPopoverClosed(AReason);

    if not FCacheContent then
    begin
      FreeAndNil(FContent);
    end;
  end;

  if Assigned(FOnClose) then
  begin
    FOnClose(Self, AReason);
  end;

  Result := True;
end;

constructor TS4YPopover.Create(AOwner: TComponent);
begin
  inherited;

  FAnimated := True;
  FAnimationDuration := C_DEFAULT_ANIMATION_DURATION;
  FCacheContent := True;
  FCloseOnOutsideClick := True;
  FShowArrow := True;

  FTimer := TTimer.Create(Self);
  FTimer.Enabled := False;
  FTimer.Interval := C_TIMER_INTERVAL;
  FTimer.OnTimer := TimerTick;
end;

procedure TS4YPopover.CreateContent;
begin
  if FContent <> nil then
  begin
    Exit;
  end;

  if Assigned(FOnCreateContent) then
  begin
    FOnCreateContent(Self, FContent);
  end;

  if (FContent = nil) and (FContentClass <> nil) then
  begin
    FContent := FContentClass.Create(Self);
  end;

  if FContent = nil then
  begin
    raise EInvalidOperation.CreateFmt(S_POPOVER_NO_CONTENT, [Name]);
  end;

  FContent.FPopover := Self;
  FContent.FreeNotification(Self);
end;

destructor TS4YPopover.Destroy;
begin
  if FOpenPopover = Self then
  begin
    FOpenPopover := nil;
  end;

  FIsOpen := False;
  FreeAndNil(FVeil);

  // A frame that the application made with another owner is freed here
  if (FContent <> nil) and (FContent.Owner <> Self) then
  begin
    FContent.FPopover := nil;
    FreeAndNil(FContent);
  end;

  inherited;
end;

procedure TS4YPopover.DoOpen(const AForm: TCommonCustomForm; const ATarget: TControl; const AAnchor: TRectF);
var
  LBounds: TRectF;
  LResult: TS4YTooltipPlacementResult;
  LSize: TSizeF;
begin
  // The popover that is open closes first, this one included, so that it opens in the new place
  if FOpenPopover <> nil then
  begin
    FOpenPopover.CloseWithReason(pcrAnotherOpened, True);
  end;

  CreateContent;

  // The layer over the whole form, shared with the tooltip
  FLayer := TS4YOverlayLayer.ForForm(AForm);
  FLayer.FreeNotification(Self);

  if (FView <> nil) and (FView.Parent <> FLayer) then
  begin
    FreeAndNil(FView);
  end;

  if FView = nil then
  begin
    FView := TS4YPopoverView.Create(FLayer);
    FView.Parent := FLayer;
    FView.OnCloseClick := CloseButtonClick;
    FView.FreeNotification(Self);
  end;

  // The veil takes the clicks outside the box: it closes the popover, and the click goes no further
  FreeAndNil(FVeil);

  if FCloseOnOutsideClick then
  begin
    FVeil := TRectangle.Create(FLayer);
    FVeil.Fill.Kind := TBrushKind.None;
    FVeil.Stroke.Kind := TBrushKind.None;
    FVeil.HitTest := True;
    FVeil.Align := TAlignLayout.Contents;
    FVeil.OnMouseDown := VeilMouseDown;
    FVeil.TagString := 'S4YPopoverVeil';
    FVeil.Parent := FLayer;
    FVeil.FreeNotification(Self);
  end;

  FView.BringToFront;
  FView.StyleLookup := FStyleLookup;
  FView.Setup(FContent.Title, FContent.ShowCloseButton, TSizeF.Create(FContent.Width, FContent.Height), FShowArrow);

  // The frame goes into the box
  FContent.Align := TAlignLayout.None;
  FContent.Position.Point := TPointF.Create(0, 0);
  FContent.Visible := True;
  FContent.Parent := FView.ContentHost;

  // The size depends on the side of the arrow: first as if it were above or below, then, if the side is another, again
  LBounds := TRectF.Create(C_EDGE_MARGIN, C_EDGE_MARGIN, AForm.ClientWidth - C_EDGE_MARGIN,
    AForm.ClientHeight - C_EDGE_MARGIN);
  LSize := FView.SizeFor(tplBottom);
  LResult := TS4YTooltipPlacer.Calculate(AAnchor, LSize, LBounds, FPlacement, C_ARROW_GAP, FView.ArrowInset);

  if LResult.Side in [tplLeft, tplRight] then
  begin
    LSize := FView.SizeFor(LResult.Side);
    LResult := TS4YTooltipPlacer.Calculate(AAnchor, LSize, LBounds, LResult.Side, C_ARROW_GAP, FView.ArrowInset);
  end;

  FView.Place(LResult.Side, LResult.ArrowOffset, LResult.Bounds.TopLeft);

  FTarget := ATarget;

  if FTarget <> nil then
  begin
    FTarget.FreeNotification(Self);
  end;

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

  FIsOpen := True;
  FOpenPopover := Self;
  FTimer.Enabled := True;

  FContent.DoPopoverShow;

  if Assigned(FOnShow) then
  begin
    FOnShow(Self);
  end;
end;

function TS4YPopover.IsAnimationDurationStored: Boolean;
begin
  Result := FAnimationDuration <> C_DEFAULT_ANIMATION_DURATION;
end;

procedure TS4YPopover.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited;

  if Operation = opRemove then
  begin
    if AComponent = FLayer then
    begin
      FLayer := nil;
      FView := nil;
      FVeil := nil;
    end
    else if AComponent = FView then
    begin
      FView := nil;
    end
    else if AComponent = FVeil then
    begin
      FVeil := nil;
    end
    else if AComponent = FContent then
    begin
      FContent := nil;
    end
    else if AComponent = FTarget then
    begin
      FTarget := nil;
    end;
  end;
end;

procedure TS4YPopover.Open(const AControl: TControl);
var
  LForm: TCommonCustomForm;
begin
  if AControl = nil then
  begin
    raise EInvalidOperation.CreateFmt(S_POPOVER_NO_FORM, ['nil']);
  end;

  if (AControl.Root = nil) or not (AControl.Root.GetObject is TCommonCustomForm) then
  begin
    raise EInvalidOperation.CreateFmt(S_POPOVER_NO_FORM, [AControl.Name]);
  end;

  LForm := TCommonCustomForm(AControl.Root.GetObject);

  // The rectangle of the control in the coordinates of the form, which are the ones of the layer
  DoOpen(LForm, AControl, AControl.AbsoluteRect);
end;

procedure TS4YPopover.OpenAt(const AForm: TCommonCustomForm; const AClientPoint: TPointF);
begin
  DoOpen(AForm, nil, TRectF.Create(AClientPoint.X, AClientPoint.Y, AClientPoint.X + 1, AClientPoint.Y + 1));
end;

procedure TS4YPopover.SetAnimationDuration(const Value: Integer);
begin
  FAnimationDuration := Max(Value, 0);
end;

procedure TS4YPopover.TimerTick(Sender: TObject);
begin
  // Esc closes the popover when the focus is not in the frame (on Windows)
  if FIsOpen and (FLayer <> nil) and (Screen.ActiveForm = FLayer.Parent) and IsEscapePressed then
  begin
    CloseWithReason(pcrEscape, False);
  end;
end;

procedure TS4YPopover.Toggle(const AControl: TControl);
begin
  if FIsOpen and (FTarget = AControl) then
  begin
    Close;
  end
  else
  begin
    Open(AControl);
  end;
end;

procedure TS4YPopover.VeilMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  CloseWithReason(pcrOutsideClick, False);
end;

end.
