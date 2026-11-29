unit Soft4You.FMX.Controls.Rating;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YRating - rating made of stars, for showing or choosing a value
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.Rtti,
  System.Types,
  System.UITypes,

  FMX.Ani,
  FMX.Controls,
  FMX.Graphics,
  FMX.Objects,
  FMX.Types;

type
  /// <summary>
  /// A rating: a row of stars, from 0 to <c>MaxValue</c>, that shows a value (also with decimals, the last star is filled in proportion) or lets the user choose it with the mouse, the finger and the keyboard.
  /// </summary>
  /// <remarks>
  /// <c>Value</c> can have any decimals. <c>Step</c> is how the user chooses it: 1 whole stars, 0.5 half stars, 0.1 tenths, 0 any value, following the pointer. A value set by the code is never rounded. When the value changes the stars fill smoothly (<c>AnimationDuration</c>), one after the other; while the user drags it follows the pointer without delay.
  /// With the mouse the stars up to the pointer show a preview before the click; on a phone the finger chooses by tapping and by dragging over the stars. Touching again the value that is already chosen clears it (<c>AllowClear</c>). The arrow keys change the value by <c>Step</c>, Home clears it, End gives the maximum and a digit sets it.
  /// The value can be bound with the LiveBindings, as the one of a track bar (a link to a field of a dataset, or to a property of an object): the changes of the user are sent to the link at once when it has Track, else when the rating loses the focus, and the dataset goes into edit mode as with the other controls. The values that come from the link are not sent back.
  /// The shape of the star and the colors come from the style <c>S4YRatingStyle</c>: the parts star (a path that gives the shape and the default size), emptycolor, filledcolor, hovercolor (rectangles whose fill is the color) and focus. A style with another path in the part star gives another shape, such as a heart.
  /// </remarks>
  TS4YRating = class(TStyledControl)
  public const
    C_DEFAULT_ANIMATION_DURATION = 200;
    C_DEFAULT_MAX_VALUE = 5;
    C_DEFAULT_SPACING = 4;
    C_DEFAULT_STAR_SIZE = 22;
    C_DEFAULT_STEP = 1;
    C_MAX_VALUE_LIMIT = 20;
  strict private
    FAllowClear: Boolean;
    FAnimated: Boolean;
    FAnimation: TFloatAnimation;
    FAnimationDuration: Integer;
    FAutoSize: Boolean;
    FClearPending: Boolean;
    FDisplayValue: Single;
    FEmptyColor: TAlphaColor;
    FFilledColor: TAlphaColor;
    FFocusEffect: TControl;
    FHoverValue: Single;
    FMaxValue: Integer;
    FOnChange: TNotifyEvent;
    FPaintPath: TPathData;
    FPressed: Boolean;
    FReadOnly: Boolean;
    FSpacing: Single;
    FStarPath: TPathData;
    FStarSize: Single;
    FStep: Single;
    FStyleEmptyColor: TAlphaColor;
    FStyleFilledColor: TAlphaColor;
    FStyleHoverColor: TAlphaColor;
    FStyleStarSize: Single;
    FValue: Single;

    function ActualStarSize: Single;
    procedure AnimateDisplay(const ATarget: Single; const AAnimate: Boolean);
    function ApplyValue(const AValue: Single; const AAnimate: Boolean): Boolean;
    function ChangeByUser(const AValue: Single; const AAnimate: Boolean): Boolean;
    function ContentLeft: Single;
    function IsAnimationDurationStored: Boolean;
    function IsLinkReadOnly: Boolean;
    function IsSpacingStored: Boolean;
    function IsStarSizeStored: Boolean;
    function IsStepStored: Boolean;
    function IsValueStored: Boolean;
    function KeyStep: Single;
    procedure NotifyLinks;
    procedure SetAllowClear(const Value: Boolean);
    procedure SetAnimationDuration(const Value: Integer);
    procedure SetDisplayValue(const Value: Single);
    procedure SetAutoSize(const Value: Boolean);
    procedure SetEmptyColor(const Value: TAlphaColor);
    procedure SetFilledColor(const Value: TAlphaColor);
    procedure SetMaxValue(const Value: Integer);
    procedure SetReadOnly(const Value: Boolean);
    procedure SetSpacing(const Value: Single);
    procedure SetStarSize(const Value: Single);
    procedure SetStep(const Value: Single);
    procedure SetValue(const Value: Single);
    function TotalWidth: Single;
    procedure UpdateFocusEffect;
    procedure UpdateSize;
    procedure UserValue(const AValue: Single);
    function ValueAt(const AX: Single): Single;
  protected
    procedure ApplyStyle; override;
    function CanObserve(const ID: Integer): Boolean; override;
    procedure DoChange; virtual;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure DoMouseLeave; override;
    procedure FreeStyle; override;
    function GetData: TValue; override;
    function GetDefaultSize: TSizeF; override;
    function GetStyleObject: TFmxObject; override;
    procedure KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState); override;
    procedure Loaded; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Single); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure Paint; override;
    procedure SetData(const Value: TValue); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    /// <summary>The value that the stars show now: it goes from the old value to the new one while the animation runs.</summary>
    property DisplayValue: Single read FDisplayValue write SetDisplayValue;
  published
    /// <summary>True: touching again the value that is already chosen clears it (the value becomes 0), so that the user can say "not rated". The default is True.</summary>
    property AllowClear: Boolean read FAllowClear write SetAllowClear default True;
    property Align;
    /// <summary>True: the stars fill or empty smoothly when the value changes. False: they change at once, whatever the duration. The default is True.</summary>
    property Animated: Boolean read FAnimated write FAnimated default True;
    /// <summary>The milliseconds that the stars take to fill or to empty when the value changes. Zero: no animation. The default is 200.</summary>
    property AnimationDuration: Integer read FAnimationDuration write SetAnimationDuration stored IsAnimationDurationStored;
    property Anchors;
    /// <summary>True: the size follows the stars (the width, and the height with Align None, Top or Bottom as far as the Align allows). The default is True.</summary>
    property AutoSize: Boolean read FAutoSize write SetAutoSize default True;
    /// <summary>The color of the stars that are not filled. Null, the default, is the color of the style.</summary>
    property EmptyColor: TAlphaColor read FEmptyColor write SetEmptyColor default TAlphaColors.Null;
    property Enabled;
    /// <summary>The color of the filled part of the stars. Null, the default, is the color of the style.</summary>
    property FilledColor: TAlphaColor read FFilledColor write SetFilledColor default TAlphaColors.Null;
    property Height;
    property HitTest;
    property Margins;
    /// <summary>How many stars there are, from 1 to 20. The default is 5.</summary>
    property MaxValue: Integer read FMaxValue write SetMaxValue default C_DEFAULT_MAX_VALUE;
    property Opacity;
    property PopupMenu;
    property Position;
    /// <summary>True: the rating only shows the value: no mouse, touch or keyboard, and no focus. The default is False.</summary>
    property ReadOnly: Boolean read FReadOnly write SetReadOnly default False;
    property RotationAngle;
    property RotationCenter;
    property Scale;
    property Size;
    /// <summary>The space between two stars. The default is 4.</summary>
    property Spacing: Single read FSpacing write SetSpacing stored IsSpacingStored;
    /// <summary>The size of a star. Zero, the default, is the size of the style (22, and larger on a phone).</summary>
    property StarSize: Single read FStarSize write SetStarSize stored IsStarSizeStored;
    /// <summary>How the user chooses the value: 1 whole stars (the default), 0.5 half stars, 0.1 tenths, 0 any value following the pointer. It does not round a value set by the code.</summary>
    property Step: Single read FStep write SetStep stored IsStepStored;
    property StyleLookup;
    property TabOrder;
    property TabStop;
    /// <summary>The value, from 0 to MaxValue, with any decimals. The last star that has a part of it is filled in proportion. The default is 0.</summary>
    property Value: Single read FValue write SetValue stored IsValueStored;
    property Visible;
    property Width;

    /// <summary>Fires when the value changes, by the user or by the code. While the user drags it fires at every change.</summary>
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnClick;
    property OnDblClick;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
  end;

implementation

uses
  System.Math,
  System.SysUtils,

  Data.Bind.Components,

  FMX.Styles;

{$IF DEFINED(IOS)}
{$R *.ios.res}
{$ELSEIF DEFINED(MACOS)}
{$R *.mac.res}
{$ELSEIF DEFINED(ANDROID)}
{$R *.android.res}
{$ELSEIF DEFINED(MSWINDOWS)}
{$R *.win.res}
{$ENDIF}

const
  // The star of the unit, as a path on a 24 x 24 square (the Material star): used when the style has no part star
  C_FRAMEWORK_EXTENSION = 'FMX';                    // Not localize
  C_DEFAULT_STAR_PATH = 'M12,17.27L18.18,21l-1.64,-7.03L22,9.24l-7.19,-0.61L12,2 9.19,8.63 2,9.24l5.46,4.73L5.82,21z';
  C_DEFAULT_EMPTY_COLOR = $FFD2D0CE;
  C_DEFAULT_FILLED_COLOR = $FFE8A200;
  C_DEFAULT_HOVER_COLOR = $FFF2C94C;
  C_DEFAULT_KEY_STEP = 0.1;
  C_MILLISECONDS_PER_SECOND = 1000;
  C_STYLE_EMPTY_COLOR = 'emptycolor';                // Not localize
  C_STYLE_FILLED_COLOR = 'filledcolor';              // Not localize
  C_STYLE_FOCUS = 'focus';                           // Not localize
  C_STYLE_HOVER_COLOR = 'hovercolor';                // Not localize
  C_STYLE_STAR = 'star';                             // Not localize
  C_TOLERANCE = 0.0001;
  C_VALUE_DECIMALS = -4;

{ TS4YRating }

constructor TS4YRating.Create(AOwner: TComponent);
begin
  inherited;

  FAllowClear := True;
  FAnimated := True;
  FAnimationDuration := C_DEFAULT_ANIMATION_DURATION;
  FAutoSize := True;
  FHoverValue := -1;
  FMaxValue := C_DEFAULT_MAX_VALUE;
  FSpacing := C_DEFAULT_SPACING;
  FStep := C_DEFAULT_STEP;
  FStyleEmptyColor := C_DEFAULT_EMPTY_COLOR;
  FStyleFilledColor := C_DEFAULT_FILLED_COLOR;
  FStyleHoverColor := C_DEFAULT_HOVER_COLOR;
  FStyleStarSize := C_DEFAULT_STAR_SIZE;

  FPaintPath := TPathData.Create;
  FStarPath := TPathData.Create;
  FStarPath.Data := C_DEFAULT_STAR_PATH;

  CanFocus := True;
  Cursor := crHandPoint;
  HitTest := True;
end;

destructor TS4YRating.Destroy;
begin
  FPaintPath.Free;
  FStarPath.Free;

  inherited;
end;

function TS4YRating.ActualStarSize: Single;
begin
  if FStarSize > 0 then
  begin
    Result := FStarSize;
  end
  else
  begin
    Result := FStyleStarSize;
  end;
end;

procedure TS4YRating.AnimateDisplay(const ATarget: Single; const AAnimate: Boolean);
begin
  if FAnimation <> nil then
  begin
    FAnimation.Stop;
  end;

  if not AAnimate or not FAnimated or (FAnimationDuration <= 0) or (csLoading in ComponentState) or (csDesigning in ComponentState) or
    (Scene = nil) then
  begin
    FDisplayValue := ATarget;
    Repaint;
    Exit;
  end;

  // The animation drives the property DisplayValue (without a property it does not start)
  if FAnimation = nil then
  begin
    FAnimation := TFloatAnimation.Create(Self);
    FAnimation.Parent := Self;
    FAnimation.PropertyName := 'DisplayValue';
    FAnimation.Interpolation := TInterpolationType.Quadratic;
    FAnimation.AnimationType := TAnimationType.Out;
  end;

  FAnimation.StartValue := FDisplayValue;
  FAnimation.StopValue := ATarget;
  FAnimation.Duration := FAnimationDuration / C_MILLISECONDS_PER_SECOND;
  FAnimation.Start;
end;

procedure TS4YRating.ApplyStyle;
var
  LColorPart: TRectangle;
  LStarPart: TPath;
begin
  inherited;

  LColorPart := nil;
  LStarPart := nil;
  FindStyleResource<TPath>(C_STYLE_STAR, LStarPart);

  // The shape and the size of the star come from the style; without a part star the star of the unit
  if (LStarPart <> nil) and (LStarPart.Data.Count > 0) then
  begin
    FStarPath.Assign(LStarPart.Data);
    FStyleStarSize := LStarPart.Width;
  end
  else
  begin
    FStarPath.Data := C_DEFAULT_STAR_PATH;
    FStyleStarSize := C_DEFAULT_STAR_SIZE;
  end;

  FStyleEmptyColor := C_DEFAULT_EMPTY_COLOR;
  FStyleFilledColor := C_DEFAULT_FILLED_COLOR;
  FStyleHoverColor := C_DEFAULT_HOVER_COLOR;

  FindStyleResource<TRectangle>(C_STYLE_EMPTY_COLOR, LColorPart);

  if LColorPart <> nil then
  begin
    FStyleEmptyColor := LColorPart.Fill.Color;
  end;

  LColorPart := nil;
  FindStyleResource<TRectangle>(C_STYLE_FILLED_COLOR, LColorPart);

  if LColorPart <> nil then
  begin
    FStyleFilledColor := LColorPart.Fill.Color;
  end;

  LColorPart := nil;
  FindStyleResource<TRectangle>(C_STYLE_HOVER_COLOR, LColorPart);

  if LColorPart <> nil then
  begin
    FStyleHoverColor := LColorPart.Fill.Color;
  end;

  FindStyleResource<TControl>(C_STYLE_FOCUS, FFocusEffect);
  UpdateFocusEffect;
  UpdateSize;
  Repaint;
end;

function TS4YRating.ApplyValue(const AValue: Single; const AAnimate: Boolean): Boolean;
var
  LValue: Single;
begin
  LValue := SimpleRoundTo(EnsureRange(AValue, 0, FMaxValue), C_VALUE_DECIMALS);
  Result := not SameValue(FValue, LValue, C_TOLERANCE);

  if not Result then
  begin
    Exit;
  end;

  FValue := LValue;
  AnimateDisplay(FValue, AAnimate);
  DoChange;
end;

function TS4YRating.CanObserve(const ID: Integer): Boolean;
begin
  // The link that gives the value (ControlValue), the one of a dataset (EditLink): as the value of a track bar
  Result := (ID = TObserverMapping.EditLinkID) or (ID = TObserverMapping.ControlValueID);
end;

function TS4YRating.ChangeByUser(const AValue: Single; const AAnimate: Boolean): Boolean;
var
  LValue: Single;
begin
  Result := False;
  LValue := SimpleRoundTo(EnsureRange(AValue, 0, FMaxValue), C_VALUE_DECIMALS);

  if SameValue(FValue, LValue, C_TOLERANCE) then
  begin
    Exit;
  end;

  // A dataset that is not in edit mode, or that cannot be edited, does not take the change: the value stays
  if Observers.IsObserving(TObserverMapping.EditLinkID) then
  begin
    if TLinkObservers.EditLinkIsReadOnly(Observers) or not TLinkObservers.EditLinkEdit(Observers) then
    begin
      Exit;
    end;
  end;

  Result := ApplyValue(LValue, AAnimate);

  if Result then
  begin
    NotifyLinks;
  end;
end;

function TS4YRating.ContentLeft: Single;
begin
  // With AutoSize the control is as wide as the stars; else the stars are centered
  if FAutoSize then
  begin
    Result := 0;
  end
  else
  begin
    Result := Max((Width - TotalWidth) / 2, 0);
  end;
end;

procedure TS4YRating.DoChange;
begin
  if Assigned(FOnChange) then
  begin
    FOnChange(Self);
  end;
end;

procedure TS4YRating.DoEnter;
begin
  inherited;

  UpdateFocusEffect;
end;

procedure TS4YRating.DoExit;
begin
  // A link without Track receives the value here, when the rating loses the focus
  if Observers.IsObserving(TObserverMapping.EditLinkID) and TLinkObservers.EditLinkIsModified(Observers) then
  begin
    TLinkObservers.EditLinkUpdate(Observers);
  end;

  if Observers.IsObserving(TObserverMapping.ControlValueID) then
  begin
    TLinkObservers.ControlValueUpdate(Observers);
  end;

  inherited;

  UpdateFocusEffect;
end;

procedure TS4YRating.DoMouseLeave;
begin
  inherited;

  // The preview of the mouse goes
  if FHoverValue >= 0 then
  begin
    FHoverValue := -1;
    Repaint;
  end;
end;

procedure TS4YRating.FreeStyle;
begin
  FFocusEffect := nil;

  inherited;
end;

function TS4YRating.GetData: TValue;
begin
  Result := FValue;
end;

function TS4YRating.GetStyleObject: TFmxObject;
begin
  // The style named by StyleLookup or, when it is empty, the one named after the class, in the
  // style book or in the active style; never the style of the parent class.
  Result := LookupStyleObject(Self, GetStyleContext, Scene, StyleLookup, GetDefaultStyleLookupName, '', True);

  // The style linked into the package is used when no other style is found.
  if not Assigned(Result) then
  begin
    Result := TStyleStreaming.LoadFromResource(HInstance, GetDefaultStyleLookupName, RT_RCDATA);
  end;
end;

function TS4YRating.GetDefaultSize: TSizeF;
begin
  Result := TSizeF.Create(C_DEFAULT_MAX_VALUE * C_DEFAULT_STAR_SIZE + (C_DEFAULT_MAX_VALUE - 1) * C_DEFAULT_SPACING,
    C_DEFAULT_STAR_SIZE);
end;

function TS4YRating.IsAnimationDurationStored: Boolean;
begin
  Result := FAnimationDuration <> C_DEFAULT_ANIMATION_DURATION;
end;

function TS4YRating.IsLinkReadOnly: Boolean;
begin
  Result := Observers.IsObserving(TObserverMapping.EditLinkID) and TLinkObservers.EditLinkIsReadOnly(Observers);
end;

function TS4YRating.IsSpacingStored: Boolean;
begin
  Result := not SameValue(FSpacing, C_DEFAULT_SPACING);
end;

function TS4YRating.IsStarSizeStored: Boolean;
begin
  Result := FStarSize <> 0;
end;

function TS4YRating.IsStepStored: Boolean;
begin
  Result := not SameValue(FStep, C_DEFAULT_STEP);
end;

function TS4YRating.IsValueStored: Boolean;
begin
  Result := FValue <> 0;
end;

procedure TS4YRating.KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState);
begin
  if FReadOnly or IsLinkReadOnly then
  begin
    inherited;
    Exit;
  end;

  if (KeyChar >= '0') and (KeyChar <= '9') then
  begin
    UserValue(Ord(KeyChar) - Ord('0'));
    KeyChar := #0;
    Key := 0;
    Exit;
  end;

  case Key of
    vkLeft, vkDown:
      begin
        UserValue(FValue - KeyStep);
        Key := 0;
      end;
    vkRight, vkUp:
      begin
        UserValue(FValue + KeyStep);
        Key := 0;
      end;
    vkHome:
      begin
        UserValue(0);
        Key := 0;
      end;
    vkEnd:
      begin
        UserValue(FMaxValue);
        Key := 0;
      end;
  else
    inherited;
  end;
end;

function TS4YRating.KeyStep: Single;
begin
  // With any value as the step the keys use a tenth
  if FStep > 0 then
  begin
    Result := FStep;
  end
  else
  begin
    Result := C_DEFAULT_KEY_STEP;
  end;
end;

procedure TS4YRating.Loaded;
begin
  inherited;

  FDisplayValue := FValue;
  UpdateSize;
end;

procedure TS4YRating.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
var
  LValue: Single;
begin
  inherited;

  if FReadOnly or IsLinkReadOnly or (Button <> TMouseButton.mbLeft) then
  begin
    Exit;
  end;

  FPressed := True;
  Capture;
  FHoverValue := -1;
  LValue := ValueAt(X);

  // The same value again: it is cleared when the button goes up, unless the pointer moves to another value
  FClearPending := FAllowClear and SameValue(LValue, FValue, C_TOLERANCE);

  if not FClearPending then
  begin
    ChangeByUser(LValue, True);
  end;
end;

procedure TS4YRating.MouseMove(Shift: TShiftState; X, Y: Single);
var
  LValue: Single;
begin
  inherited;

  if FReadOnly or IsLinkReadOnly then
  begin
    Exit;
  end;

  LValue := ValueAt(X);

  if FPressed then
  begin
    // Dragging: the value follows the pointer, with no animation
    if not SameValue(LValue, FValue, C_TOLERANCE) then
    begin
      FClearPending := False;
      ChangeByUser(LValue, False);
    end;
  end
  else if not (ssTouch in Shift) and not SameValue(LValue, FHoverValue, C_TOLERANCE) then
  begin
    FHoverValue := LValue;
    Repaint;
  end;
end;

procedure TS4YRating.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  inherited;

  if not FPressed then
  begin
    Exit;
  end;

  FPressed := False;
  ReleaseCapture;

  if FClearPending then
  begin
    FClearPending := False;
    ChangeByUser(0, True);
  end;
end;

procedure TS4YRating.NotifyLinks;
begin
  // The links learn that the value changed: they take it at once with Track, else when the rating loses the focus
  if Observers.IsObserving(TObserverMapping.EditLinkID) then
  begin
    TLinkObservers.EditLinkModified(Observers);
    TLinkObservers.EditLinkTrackUpdate(Observers);
  end;

  if Observers.IsObserving(TObserverMapping.ControlValueID) then
  begin
    TLinkObservers.ControlValueModified(Observers);
    TLinkObservers.ControlValueTrackUpdate(Observers);
  end;
end;

procedure TS4YRating.Paint;
var
  LFraction: Single;
  LHovering: Boolean;
  LIndex: Integer;
  LLeft: Single;
  LPitch: Single;
  LRect: TRectF;
  LShown: Single;
  LSize: Single;
  LState: TCanvasSaveState;
  LTop: Single;
begin
  inherited;

  LSize := ActualStarSize;
  LPitch := LSize + FSpacing;
  LLeft := ContentLeft;
  LTop := (Height - LSize) / 2;

  // The preview of the mouse, in the color of the hover, until the mouse leaves or the button goes down
  LHovering := (FHoverValue >= 0) and not FPressed;

  if LHovering then
  begin
    LShown := FHoverValue;
  end
  else
  begin
    LShown := FDisplayValue;
  end;

  Canvas.Fill.Kind := TBrushKind.Solid;

  for LIndex := 0 to FMaxValue - 1 do
  begin
    LRect := TRectF.Create(LLeft + LIndex * LPitch, LTop, LLeft + LIndex * LPitch + LSize, LTop + LSize);
    FPaintPath.Assign(FStarPath);
    FPaintPath.FitToRect(LRect);

    // The whole star in the color of the empty one, then the filled part over it, cut in proportion to the value
    if FEmptyColor <> TAlphaColors.Null then
    begin
      Canvas.Fill.Color := FEmptyColor;
    end
    else
    begin
      Canvas.Fill.Color := FStyleEmptyColor;
    end;

    Canvas.FillPath(FPaintPath, AbsoluteOpacity);

    LFraction := EnsureRange(LShown - LIndex, 0, 1);

    if LFraction > 0 then
    begin
      if LHovering then
      begin
        Canvas.Fill.Color := FStyleHoverColor;
      end
      else if FFilledColor <> TAlphaColors.Null then
      begin
        Canvas.Fill.Color := FFilledColor;
      end
      else
      begin
        Canvas.Fill.Color := FStyleFilledColor;
      end;

      LState := Canvas.SaveState;
      try
        Canvas.IntersectClipRect(TRectF.Create(LRect.Left, LRect.Top - 1, LRect.Left + LRect.Width * LFraction,
          LRect.Bottom + 1));
        Canvas.FillPath(FPaintPath, AbsoluteOpacity);
      finally
        Canvas.RestoreState(LState);
      end;
    end;
  end;
end;

procedure TS4YRating.SetAllowClear(const Value: Boolean);
begin
  FAllowClear := Value;
end;

procedure TS4YRating.SetDisplayValue(const Value: Single);
begin
  FDisplayValue := Value;
  Repaint;
end;

procedure TS4YRating.SetAnimationDuration(const Value: Integer);
begin
  FAnimationDuration := Max(Value, 0);
end;

procedure TS4YRating.SetAutoSize(const Value: Boolean);
begin
  if FAutoSize = Value then
  begin
    Exit;
  end;

  FAutoSize := Value;
  UpdateSize;
  Repaint;
end;

procedure TS4YRating.SetData(const Value: TValue);
begin
  if Value.IsOrdinal then
  begin
    Self.Value := Value.AsOrdinal;
  end
  else if Value.IsType<Single> then
  begin
    Self.Value := Value.AsType<Single>;
  end
  else if Value.IsType<Double> then
  begin
    Self.Value := Value.AsType<Double>;
  end
  else
  begin
    Self.Value := 0;
  end;
end;

procedure TS4YRating.SetEmptyColor(const Value: TAlphaColor);
begin
  FEmptyColor := Value;
  Repaint;
end;

procedure TS4YRating.SetFilledColor(const Value: TAlphaColor);
begin
  FFilledColor := Value;
  Repaint;
end;

procedure TS4YRating.SetMaxValue(const Value: Integer);
begin
  FMaxValue := EnsureRange(Value, 1, C_MAX_VALUE_LIMIT);

  // A value above the new maximum goes back to it
  if FValue > FMaxValue then
  begin
    ApplyValue(FMaxValue, False);
  end;

  UpdateSize;
  Repaint;
end;

procedure TS4YRating.SetReadOnly(const Value: Boolean);
begin
  if FReadOnly = Value then
  begin
    Exit;
  end;

  FReadOnly := Value;
  CanFocus := not Value;

  if Value then
  begin
    Cursor := crDefault;
    FHoverValue := -1;
  end
  else
  begin
    Cursor := crHandPoint;
  end;

  UpdateFocusEffect;
  Repaint;
end;

procedure TS4YRating.SetSpacing(const Value: Single);
begin
  FSpacing := Max(Value, 0);
  UpdateSize;
  Repaint;
end;

procedure TS4YRating.SetStarSize(const Value: Single);
begin
  FStarSize := Max(Value, 0);
  UpdateSize;
  Repaint;
end;

procedure TS4YRating.SetStep(const Value: Single);
begin
  FStep := Max(Value, 0);
end;

procedure TS4YRating.SetValue(const Value: Single);
begin
  // From the code: never rounded to the step, and animated
  ApplyValue(Value, True);
end;

function TS4YRating.TotalWidth: Single;
begin
  Result := FMaxValue * ActualStarSize + (FMaxValue - 1) * FSpacing;
end;

procedure TS4YRating.UpdateFocusEffect;
begin
  if FFocusEffect <> nil then
  begin
    FFocusEffect.Visible := IsFocused and not FReadOnly;
  end;
end;

procedure TS4YRating.UpdateSize;
begin
  if not FAutoSize or (csLoading in ComponentState) or (csDestroying in ComponentState) then
  begin
    Exit;
  end;

  // The Align decides which sides the control can set: the parent sets the others
  case Align of
    TAlignLayout.None:
      Size.Size := TSizeF.Create(TotalWidth, ActualStarSize);
    TAlignLayout.Top, TAlignLayout.Bottom, TAlignLayout.MostTop, TAlignLayout.MostBottom:
      Height := ActualStarSize;
    TAlignLayout.Left, TAlignLayout.Right, TAlignLayout.MostLeft, TAlignLayout.MostRight:
      Width := TotalWidth;
  end;
end;

procedure TS4YRating.UserValue(const AValue: Single);
begin
  ChangeByUser(AValue, True);
end;

function TS4YRating.ValueAt(const AX: Single): Single;
var
  LFraction: Single;
  LIndex: Integer;
  LOffset: Single;
  LPitch: Single;
  LSize: Single;
  LX: Single;
begin
  LSize := ActualStarSize;
  LPitch := LSize + FSpacing;
  LX := AX - ContentLeft;

  if LX < 0 then
  begin
    Result := 0;
    Exit;
  end;

  LIndex := Floor(LX / LPitch);

  if LIndex >= FMaxValue then
  begin
    Result := FMaxValue;
    Exit;
  end;

  // The place inside the star, from 0 to 1: the gap after the star counts as its end
  LOffset := LX - LIndex * LPitch;
  LFraction := Min(LOffset / LSize, 1);

  // The next step at or after the pointer: with a step of 0.5 the left half of a star is the half star
  if FStep > 0 then
  begin
    LFraction := Min(Max(Ceil(LFraction / FStep - C_TOLERANCE), 1) * FStep, 1);
  end;

  Result := EnsureRange(LIndex + LFraction, 0, FMaxValue);
end;

initialization
  // The value of the rating is the one that the links take and give, as the Value of a track bar
  RegisterObservableMember(TArray<TClass>.Create(TS4YRating), 'Value', C_FRAMEWORK_EXTENSION);

finalization
  UnRegisterObservableMember(TArray<TClass>.Create(TS4YRating));

end.
