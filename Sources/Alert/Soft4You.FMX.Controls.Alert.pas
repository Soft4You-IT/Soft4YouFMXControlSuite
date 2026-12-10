unit Soft4You.FMX.Controls.Alert;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YAlert - a message inside the page, with an icon, a title, an action and a close button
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

  FMX.Ani,
  FMX.Controls,
  FMX.Objects,
  FMX.Types,

  Soft4You.FMX.Controls.Alert.Types;

type
  /// <summary>
  /// An alert: a message inside the page, with an icon and a color for its kind, a title, an action button and a close button. It stays until the user or the code closes it.
  /// </summary>
  /// <remarks>
  /// Unlike a toast or a snackbar, the alert is a control of the form: usually with Align Top, it moves the content below when it appears and when it closes. The height follows the text (<c>AutoHeight</c>).
  /// <c>Close</c> and the close button fire <c>OnClose</c>, which can keep the alert; then the height goes to zero with an animation (<c>AnimationDuration</c>) and the alert becomes invisible. Setting Visible to True shows it again with its height.
  /// The parts of the style <c>S4YAlertStyle</c> are background (a rectangle: its fill is the base of the tonal variant), icon, title, message, actionbutton (with actiontext inside), closebutton (with closeicon inside), and the hidden parts of the kinds: infocolor, successcolor, warningcolor and dangercolor (a rectangle whose fill is the color) and infoicon, successicon, warningicon and dangericon (a path whose data is the icon).
  /// </remarks>
  TS4YAlert = class(TStyledControl)
  public const
    C_DEFAULT_ANIMATION_DURATION = 200;
  strict private
    FActionButtonPart: TControl;
    FActionPosition: TS4YAlertActionPosition;
    FActionText: string;
    FActionTextPart: TText;
    FAnimation: TFloatAnimation;
    FAnimationDuration: Integer;
    FAutoHeight: Boolean;
    FBackgroundPart: TRectangle;
    FClosable: Boolean;
    FCloseButtonPart: TControl;
    FCloseIconPart: TPath;
    FClosing: Boolean;
    FHeightBeforeClose: Single;
    FIconPart: TPath;
    FKind: TS4YAlertKind;
    FMessagePart: TText;
    FOnAction: TNotifyEvent;
    FOnClose: TS4YAlertCloseEvent;
    FShowIcon: Boolean;
    FStyleBackgroundColor: TAlphaColor;
    FStyleCloseIconColor: TAlphaColor;
    FStyleMessageColor: TAlphaColor;
    FStyleTitleColor: TAlphaColor;
    FText: string;
    FTitle: string;
    FTitlePart: TText;
    FUpdatingLayout: Boolean;
    FVariant: TS4YAlertVariant;

    procedure ActionClick(Sender: TObject);
    procedure AnimationFinish(Sender: TObject);
    procedure ApplyAppearance;
    function ArrangeParts: Single;
    procedure CloseClick(Sender: TObject);
    function KindColor: TAlphaColor;
    function LineHeight(const APart: TText): Single;
    procedure SetActionPosition(const Value: TS4YAlertActionPosition);
    procedure SetActionText(const Value: string);
    procedure SetAnimationDuration(const Value: Integer);
    procedure SetAutoHeight(const Value: Boolean);
    procedure SetClosable(const Value: Boolean);
    procedure SetKind(const Value: TS4YAlertKind);
    procedure SetShowIcon(const Value: Boolean);
    procedure SetText(const Value: string);
    procedure SetTitle(const Value: string);
    procedure SetVariant(const Value: TS4YAlertVariant);
    function TextHeight(const APart: TText; const AString: string; const AWidth: Single): Single;
    function TextWidth(const APart: TText; const AString: string): Single;
    procedure UpdateLayout;
  protected
    procedure ApplyStyle; override;
    procedure DoAction; virtual;
    procedure FreeStyle; override;
    function GetDefaultSize: TSizeF; override;
    function GetStyleObject: TFmxObject; override;
    procedure Loaded; override;
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;

    /// <summary>Closes the alert: fires OnClose, which can keep it, then the height goes to zero with an animation and the alert becomes invisible.</summary>
    procedure Close;

    /// <summary>True while the animation of the closing runs.</summary>
    property Closing: Boolean read FClosing;
  published
    /// <summary>Where the action button is: at the right of the text, below it, or apAuto (the default), below only when the alert is narrow.</summary>
    property ActionPosition: TS4YAlertActionPosition read FActionPosition write SetActionPosition default apAuto;
    /// <summary>The text of the action button. Empty, the default: no action button.</summary>
    property ActionText: string read FActionText write SetActionText;
    property Align;
    property Anchors;
    /// <summary>The milliseconds that the height takes to go to zero when the alert closes. Zero: it disappears at once. The default is 200.</summary>
    property AnimationDuration: Integer read FAnimationDuration write SetAnimationDuration default C_DEFAULT_ANIMATION_DURATION;
    /// <summary>True: the height follows the title, the message and the action, with Align None, Top or Bottom. The default is True.</summary>
    property AutoHeight: Boolean read FAutoHeight write SetAutoHeight default True;
    /// <summary>True: a close button, a cross, is shown at the right; the user closes the alert with it. The default is False.</summary>
    property Closable: Boolean read FClosable write SetClosable default False;
    property Enabled;
    property Height;
    property HitTest;
    /// <summary>What the alert says: it gives the icon and the color. The default is akInformation.</summary>
    property Kind: TS4YAlertKind read FKind write SetKind default akInformation;
    property Margins;
    property Opacity;
    property PopupMenu;
    property Position;
    /// <summary>True: the icon of the kind is shown at the left. The default is True.</summary>
    property ShowIcon: Boolean read FShowIcon write SetShowIcon default True;
    property Size;
    property StyleLookup;
    /// <summary>The message. It wraps on more lines.</summary>
    property Text: string read FText write SetText;
    /// <summary>The title, in bold above the message. Empty, the default: only the message.</summary>
    property Title: string read FTitle write SetTitle;
    /// <summary>How the alert is painted: avTonal (the default), a light tint of the color of the kind, or avFilled, the background in that color.</summary>
    property Variant: TS4YAlertVariant read FVariant write SetVariant default avTonal;
    property Visible;
    property Width;

    /// <summary>Fires when the user presses the action button.</summary>
    property OnAction: TNotifyEvent read FOnAction write FOnAction;
    property OnClick;
    /// <summary>Fires when the alert is about to close, by the close button or by Close; CanClose can keep it.</summary>
    property OnClose: TS4YAlertCloseEvent read FOnClose write FOnClose;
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

  FMX.Graphics,
  FMX.Styles,
  FMX.TextLayout,
  FMX.Utils;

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
  C_ACTION_PADDING = 8;
  C_AUTO_HEIGHT_ALIGNS = [TAlignLayout.None, TAlignLayout.Top, TAlignLayout.Bottom, TAlignLayout.MostTop,
    TAlignLayout.MostBottom];
  C_CLOSE_BUTTON_EDGE = 6;
  C_DEFAULT_BACKGROUND_COLOR = $FFFFFFFF;
  C_DEFAULT_CLOSE_ICON_COLOR = $FF605E5C;
  C_DEFAULT_HEIGHT = 48;
  C_DEFAULT_MESSAGE_COLOR = $FF424242;
  C_DEFAULT_TITLE_COLOR = $FF1A1A1A;
  C_DEFAULT_WIDTH = 360;
  C_FILLED_FOREGROUND_COLOR = $FFFFFFFF;
  C_ICON_SPACING = 12;
  C_LINE_SAMPLE = 'Ag';                              // Not localize
  C_MAX_TEXT_SIZE = 10000;
  C_MILLISECONDS_PER_SECOND = 1000;
  C_MINIMUM_TEXT_WIDTH = 240;
  C_PADDING_HORIZONTAL = 14;
  C_PADDING_VERTICAL = 12;
  C_STYLE_ACTION_BUTTON = 'actionbutton';            // Not localize
  C_STYLE_ACTION_TEXT = 'actiontext';                // Not localize
  C_STYLE_BACKGROUND = 'background';                 // Not localize
  C_STYLE_CLOSE_BUTTON = 'closebutton';              // Not localize
  C_STYLE_CLOSE_ICON = 'closeicon';                  // Not localize
  C_STYLE_ICON = 'icon';                             // Not localize
  C_STYLE_MESSAGE = 'message';                       // Not localize
  C_STYLE_TITLE = 'title';                           // Not localize
  C_TITLE_SPACING = 2;
  C_TOLERANCE = 0.5;
  // The tint of the tonal variant: how much of the color of the kind goes over the background of the style, in the
  // fill and in the border
  C_TONAL_BORDER_WEIGHT = 0.4;
  C_TONAL_FILL_WEIGHT = 0.08;
  // The icons of the kinds and the cross of the close button, as paths on a 24 x 24 square (Material icons: info, check
  // circle, warning, error and close). A style can give other icons with the hidden parts infoicon, successicon, warningicon
  // and dangericon, and another cross in the part closeicon.
  C_KIND_ICON_PATHS: array[TS4YAlertKind] of string = (
    'M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zM13,17h-2v-6h2v6zM13,9h-2L11,7h2v2z',
    'M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zM10,17l-5,-5 1.41,-1.41L10,14.17l7.59,-7.59L19,8l-9,9z',
    'M1,21h22L12,2 1,21zM13,18h-2v-2h2v2zM13,14h-2v-4h2v4z',
    'M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zM13,17h-2v-2h2v2zM13,13h-2L11,7h2v6z');
  C_CLOSE_ICON_PATH = 'M19,6.41L17.59,5 12,10.59 6.41,5 5,6.41 10.59,12 5,17.59 6.41,19 12,13.41 17.59,19 19,17.59 13.41,12z';
  C_KIND_COLORS: array[TS4YAlertKind] of TAlphaColor = ($FF2196F3, $FF4CAF50, $FFFF9800, $FFF44336);
  C_KIND_COLOR_PARTS: array[TS4YAlertKind] of string = ('infocolor', 'successcolor', 'warningcolor', 'dangercolor'); // Not localize
  C_KIND_ICON_PARTS: array[TS4YAlertKind] of string = ('infoicon', 'successicon', 'warningicon', 'dangericon');     // Not localize

{ TS4YAlert }

constructor TS4YAlert.Create(AOwner: TComponent);
begin
  inherited;

  FAnimationDuration := C_DEFAULT_ANIMATION_DURATION;
  FAutoHeight := True;
  FShowIcon := True;
  FStyleBackgroundColor := C_DEFAULT_BACKGROUND_COLOR;
  FStyleCloseIconColor := C_DEFAULT_CLOSE_ICON_COLOR;
  FStyleMessageColor := C_DEFAULT_MESSAGE_COLOR;
  FStyleTitleColor := C_DEFAULT_TITLE_COLOR;

  // The content does not go out of the alert while its height goes to zero
  ClipChildren := True;
end;

procedure TS4YAlert.ActionClick(Sender: TObject);
begin
  DoAction;
end;

procedure TS4YAlert.AnimationFinish(Sender: TObject);
begin
  // Invisible first, then the height comes back for when the alert is shown again
  Visible := False;
  Height := FHeightBeforeClose;
  FClosing := False;
end;

procedure TS4YAlert.ApplyAppearance;
var
  LActionColor: TAlphaColor;
  LCloseIconColor: TAlphaColor;
  LColor: TAlphaColor;
  LIconColor: TAlphaColor;
  LIconPart: TPath;
  LMessageColor: TAlphaColor;
  LTitleColor: TAlphaColor;
begin
  LColor := KindColor;

  if FVariant = avFilled then
  begin
    LActionColor := C_FILLED_FOREGROUND_COLOR;
    LCloseIconColor := C_FILLED_FOREGROUND_COLOR;
    LIconColor := C_FILLED_FOREGROUND_COLOR;
    LMessageColor := C_FILLED_FOREGROUND_COLOR;
    LTitleColor := C_FILLED_FOREGROUND_COLOR;
  end
  else
  begin
    LActionColor := LColor;
    LCloseIconColor := FStyleCloseIconColor;
    LIconColor := LColor;
    LMessageColor := FStyleMessageColor;
    LTitleColor := FStyleTitleColor;
  end;

  if FBackgroundPart <> nil then
  begin
    if FVariant = avFilled then
    begin
      FBackgroundPart.Fill.Color := LColor;
      FBackgroundPart.Stroke.Color := LColor;
    end
    else
    begin
      FBackgroundPart.Fill.Color := InterpolateColor(FStyleBackgroundColor, LColor, C_TONAL_FILL_WEIGHT);
      FBackgroundPart.Stroke.Color := InterpolateColor(FStyleBackgroundColor, LColor, C_TONAL_BORDER_WEIGHT);
    end;
  end;

  if FIconPart <> nil then
  begin
    // The icon of the style when it has one for the kind, else the one of the unit
    LIconPart := nil;
    FindStyleResource<TPath>(C_KIND_ICON_PARTS[FKind], LIconPart);

    if (LIconPart <> nil) and (LIconPart.Data.Count > 0) then
    begin
      FIconPart.Data.Assign(LIconPart.Data);
    end
    else
    begin
      FIconPart.Data.Data := C_KIND_ICON_PATHS[FKind];
    end;

    FIconPart.Fill.Color := LIconColor;
  end;

  if FTitlePart <> nil then
  begin
    FTitlePart.TextSettings.FontColor := LTitleColor;
  end;

  if FMessagePart <> nil then
  begin
    FMessagePart.TextSettings.FontColor := LMessageColor;
  end;

  if FActionTextPart <> nil then
  begin
    FActionTextPart.TextSettings.FontColor := LActionColor;
  end;

  if FCloseIconPart <> nil then
  begin
    FCloseIconPart.Fill.Color := LCloseIconColor;
  end;
end;

procedure TS4YAlert.ApplyStyle;
begin
  inherited;

  FindStyleResource<TRectangle>(C_STYLE_BACKGROUND, FBackgroundPart);
  FindStyleResource<TPath>(C_STYLE_ICON, FIconPart);
  FindStyleResource<TText>(C_STYLE_TITLE, FTitlePart);
  FindStyleResource<TText>(C_STYLE_MESSAGE, FMessagePart);
  FindStyleResource<TControl>(C_STYLE_ACTION_BUTTON, FActionButtonPart);
  FindStyleResource<TText>(C_STYLE_ACTION_TEXT, FActionTextPart);
  FindStyleResource<TControl>(C_STYLE_CLOSE_BUTTON, FCloseButtonPart);
  FindStyleResource<TPath>(C_STYLE_CLOSE_ICON, FCloseIconPart);

  // The colors of the style, read before the kind and the variant change them
  if FBackgroundPart <> nil then
  begin
    FStyleBackgroundColor := FBackgroundPart.Fill.Color;
  end;

  if FTitlePart <> nil then
  begin
    FStyleTitleColor := FTitlePart.TextSettings.FontColor;
  end;

  if FMessagePart <> nil then
  begin
    FStyleMessageColor := FMessagePart.TextSettings.FontColor;
  end;

  if FCloseIconPart <> nil then
  begin
    FStyleCloseIconColor := FCloseIconPart.Fill.Color;

    if FCloseIconPart.Data.Count = 0 then
    begin
      FCloseIconPart.Data.Data := C_CLOSE_ICON_PATH;
    end;
  end;

  if FActionButtonPart <> nil then
  begin
    FActionButtonPart.HitTest := True;
    FActionButtonPart.OnClick := ActionClick;
  end;

  if FCloseButtonPart <> nil then
  begin
    FCloseButtonPart.HitTest := True;
    FCloseButtonPart.OnClick := CloseClick;
  end;

  ApplyAppearance;
  UpdateLayout;
end;

function TS4YAlert.ArrangeParts: Single;
var
  LActionBelow: Boolean;
  LActionVisible: Boolean;
  LActionWidth: Single;
  LBottom: Single;
  LFirstLine: Single;
  LLeft: Single;
  LPartHeight: Single;
  LRight: Single;
  LTextWidth: Single;
  LTop: Single;
begin
  // Places the parts for the width of the alert and gives the height that they need
  Result := 0;

  if (FTitlePart = nil) or (FMessagePart = nil) then
  begin
    Exit;
  end;

  LLeft := C_PADDING_HORIZONTAL;
  LRight := Width - C_PADDING_HORIZONTAL;

  // The first line of text gives the vertical place of the icon, of the action at the right and of the close button
  if FTitle <> '' then
  begin
    LFirstLine := LineHeight(FTitlePart);
  end
  else
  begin
    LFirstLine := LineHeight(FMessagePart);
  end;

  LBottom := C_PADDING_VERTICAL + LFirstLine;

  if FIconPart <> nil then
  begin
    FIconPart.Visible := FShowIcon;

    if FShowIcon then
    begin
      FIconPart.Position.Point := TPointF.Create(LLeft, C_PADDING_VERTICAL + (LFirstLine - FIconPart.Height) / 2);
      LLeft := LLeft + FIconPart.Width + C_ICON_SPACING;
      LBottom := Max(LBottom, FIconPart.Position.Y + FIconPart.Height);
    end;
  end;

  if FCloseButtonPart <> nil then
  begin
    FCloseButtonPart.Visible := FClosable;

    if FClosable then
    begin
      // The button has room around the cross: it goes near the edge and is itself the space before the text
      FCloseButtonPart.Position.Point := TPointF.Create(Width - C_CLOSE_BUTTON_EDGE - FCloseButtonPart.Width,
        C_PADDING_VERTICAL + (LFirstLine - FCloseButtonPart.Height) / 2);
      LRight := FCloseButtonPart.Position.X;
    end;
  end;

  LActionVisible := (FActionText <> '') and (FActionButtonPart <> nil) and (FActionTextPart <> nil);
  LActionBelow := False;
  LActionWidth := 0;

  if FActionButtonPart <> nil then
  begin
    FActionButtonPart.Visible := LActionVisible;
  end;

  if LActionVisible then
  begin
    FActionTextPart.Text := FActionText;
    LActionWidth := TextWidth(FActionTextPart, FActionText) + 2 * C_ACTION_PADDING;

    case FActionPosition of
      apRight:
        LActionBelow := False;
      apBelow:
        LActionBelow := True;
    else
      LActionBelow := LRight - LLeft - LActionWidth < C_MINIMUM_TEXT_WIDTH;
    end;

    if not LActionBelow then
    begin
      LRight := LRight - LActionWidth;
    end;
  end;

  LTextWidth := Max(LRight - LLeft, 1);
  LTop := C_PADDING_VERTICAL;
  FTitlePart.Visible := FTitle <> '';

  if FTitlePart.Visible then
  begin
    FTitlePart.Text := FTitle;
    LPartHeight := TextHeight(FTitlePart, FTitle, LTextWidth);
    FTitlePart.SetBounds(LLeft, LTop, LTextWidth, LPartHeight);
    LTop := LTop + LPartHeight;

    if FText <> '' then
    begin
      LTop := LTop + C_TITLE_SPACING;
    end;
  end;

  FMessagePart.Visible := FText <> '';

  if FMessagePart.Visible then
  begin
    FMessagePart.Text := FText;
    LPartHeight := TextHeight(FMessagePart, FText, LTextWidth);
    FMessagePart.SetBounds(LLeft, LTop, LTextWidth, LPartHeight);
    LTop := LTop + LPartHeight;
  end;

  LBottom := Max(LBottom, LTop);

  if LActionVisible then
  begin
    if LActionBelow then
    begin
      // Below the text, with its label aligned to the right edge of the text
      FActionButtonPart.SetBounds(LLeft + LTextWidth - LActionWidth + C_ACTION_PADDING, LBottom, LActionWidth,
        FActionButtonPart.Height);
      LBottom := FActionButtonPart.Position.Y + FActionButtonPart.Height;
    end
    else
    begin
      FActionButtonPart.SetBounds(LRight, C_PADDING_VERTICAL + (LFirstLine - FActionButtonPart.Height) / 2, LActionWidth,
        FActionButtonPart.Height);
    end;
  end;

  Result := LBottom + C_PADDING_VERTICAL;
end;

procedure TS4YAlert.Close;
var
  LCanClose: Boolean;
begin
  if FClosing or not Visible then
  begin
    Exit;
  end;

  LCanClose := True;

  if Assigned(FOnClose) then
  begin
    FOnClose(Self, LCanClose);
  end;

  if not LCanClose then
  begin
    Exit;
  end;

  if (FAnimationDuration <= 0) or (Scene = nil) or (csDesigning in ComponentState) then
  begin
    Visible := False;
    Exit;
  end;

  FClosing := True;
  FHeightBeforeClose := Height;

  // The animation drives the property Height (without a property it does not start)
  if FAnimation = nil then
  begin
    FAnimation := TFloatAnimation.Create(Self);
    FAnimation.Parent := Self;
    FAnimation.PropertyName := 'Height';           // Not localize
    FAnimation.Interpolation := TInterpolationType.Quadratic;
    FAnimation.AnimationType := TAnimationType.InOut;
    FAnimation.OnFinish := AnimationFinish;
  end;

  FAnimation.StartValue := Height;
  FAnimation.StopValue := 0;
  FAnimation.Duration := FAnimationDuration / C_MILLISECONDS_PER_SECOND;
  FAnimation.Start;
end;

procedure TS4YAlert.CloseClick(Sender: TObject);
begin
  Close;
end;

procedure TS4YAlert.DoAction;
begin
  if Assigned(FOnAction) then
  begin
    FOnAction(Self);
  end;
end;

procedure TS4YAlert.FreeStyle;
begin
  FActionButtonPart := nil;
  FActionTextPart := nil;
  FBackgroundPart := nil;
  FCloseButtonPart := nil;
  FCloseIconPart := nil;
  FIconPart := nil;
  FMessagePart := nil;
  FTitlePart := nil;

  inherited;
end;

function TS4YAlert.GetDefaultSize: TSizeF;
begin
  Result := TSizeF.Create(C_DEFAULT_WIDTH, C_DEFAULT_HEIGHT);
end;

function TS4YAlert.GetStyleObject: TFmxObject;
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

function TS4YAlert.KindColor: TAlphaColor;
var
  LColorPart: TRectangle;
begin
  LColorPart := nil;
  FindStyleResource<TRectangle>(C_KIND_COLOR_PARTS[FKind], LColorPart);

  if LColorPart <> nil then
  begin
    Result := LColorPart.Fill.Color;
  end
  else
  begin
    Result := C_KIND_COLORS[FKind];
  end;
end;

function TS4YAlert.LineHeight(const APart: TText): Single;
begin
  Result := TextHeight(APart, C_LINE_SAMPLE, C_MAX_TEXT_SIZE);
end;

procedure TS4YAlert.Loaded;
begin
  inherited;

  UpdateLayout;
end;

procedure TS4YAlert.Resize;
begin
  inherited;

  UpdateLayout;
end;

procedure TS4YAlert.SetActionPosition(const Value: TS4YAlertActionPosition);
begin
  if FActionPosition <> Value then
  begin
    FActionPosition := Value;
    UpdateLayout;
  end;
end;

procedure TS4YAlert.SetActionText(const Value: string);
begin
  if FActionText <> Value then
  begin
    FActionText := Value;
    UpdateLayout;
  end;
end;

procedure TS4YAlert.SetAnimationDuration(const Value: Integer);
begin
  FAnimationDuration := Max(Value, 0);
end;

procedure TS4YAlert.SetAutoHeight(const Value: Boolean);
begin
  if FAutoHeight <> Value then
  begin
    FAutoHeight := Value;
    UpdateLayout;
  end;
end;

procedure TS4YAlert.SetClosable(const Value: Boolean);
begin
  if FClosable <> Value then
  begin
    FClosable := Value;
    UpdateLayout;
  end;
end;

procedure TS4YAlert.SetKind(const Value: TS4YAlertKind);
begin
  if FKind <> Value then
  begin
    FKind := Value;
    ApplyAppearance;
  end;
end;

procedure TS4YAlert.SetShowIcon(const Value: Boolean);
begin
  if FShowIcon <> Value then
  begin
    FShowIcon := Value;
    UpdateLayout;
  end;
end;

procedure TS4YAlert.SetText(const Value: string);
begin
  if FText <> Value then
  begin
    FText := Value;
    UpdateLayout;
  end;
end;

procedure TS4YAlert.SetTitle(const Value: string);
begin
  if FTitle <> Value then
  begin
    FTitle := Value;
    UpdateLayout;
  end;
end;

procedure TS4YAlert.SetVariant(const Value: TS4YAlertVariant);
begin
  if FVariant <> Value then
  begin
    FVariant := Value;
    ApplyAppearance;
  end;
end;

function TS4YAlert.TextHeight(const APart: TText; const AString: string; const AWidth: Single): Single;
var
  LLayout: TTextLayout;
begin
  // The height that the text takes in the width, wrapping on more lines, with the font of the style
  LLayout := TTextLayoutManager.DefaultTextLayout.Create;
  try
    LLayout.BeginUpdate;
    try
      LLayout.Text := AString;
      LLayout.Font.Assign(APart.Font);
      LLayout.WordWrap := True;
      LLayout.MaxSize := TPointF.Create(AWidth, C_MAX_TEXT_SIZE);
    finally
      LLayout.EndUpdate;
    end;

    Result := Ceil(LLayout.TextHeight);
  finally
    LLayout.Free;
  end;
end;

function TS4YAlert.TextWidth(const APart: TText; const AString: string): Single;
var
  LLayout: TTextLayout;
begin
  // The width that the text takes in one line with the font of the style
  LLayout := TTextLayoutManager.DefaultTextLayout.Create;
  try
    LLayout.BeginUpdate;
    try
      LLayout.Text := AString;
      LLayout.Font.Assign(APart.Font);
      LLayout.WordWrap := False;
      LLayout.MaxSize := TPointF.Create(C_MAX_TEXT_SIZE, C_MAX_TEXT_SIZE);
    finally
      LLayout.EndUpdate;
    end;

    Result := Ceil(LLayout.TextWidth);
  finally
    LLayout.Free;
  end;
end;

procedure TS4YAlert.UpdateLayout;
var
  LHeight: Single;
begin
  if FUpdatingLayout or (csLoading in ComponentState) or (csDestroying in ComponentState) then
  begin
    Exit;
  end;

  FUpdatingLayout := True;
  try
    LHeight := ArrangeParts;

    if FAutoHeight and not FClosing and (LHeight > 0) and (Align in C_AUTO_HEIGHT_ALIGNS) and
      not SameValue(Height, LHeight, C_TOLERANCE) then
    begin
      Height := LHeight;
    end;
  finally
    FUpdatingLayout := False;
  end;
end;

end.
