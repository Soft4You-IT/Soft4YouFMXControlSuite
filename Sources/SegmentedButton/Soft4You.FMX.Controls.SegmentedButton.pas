unit Soft4You.FMX.Controls.SegmentedButton;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YSegmentedButton - a row of segments for choosing one or more options
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.ImageList,
  System.Rtti,
  System.Types,
  System.UITypes,

  FMX.Ani,
  FMX.Controls,
  FMX.Graphics,
  FMX.ImgList,
  FMX.TextLayout,
  FMX.Types,

  Soft4You.FMX.Controls.SegmentedButton.Types;

type
  /// <summary>
  /// An item of a segmented button: the text, the icon and the count of a segment.
  /// </summary>
  TS4YSegmentedButtonItem = class(TCollectionItem)
  private
    FBadge: string;
    FEnabled: Boolean;
    FHint: string;
    FImageIndex: TImageIndex;
    FSelected: Boolean;
    FTag: NativeInt;
    FText: string;

    procedure SetBadge(const Value: string);
    procedure SetEnabled(const Value: Boolean);
    procedure SetImageIndex(const Value: TImageIndex);
    procedure SetSelected(const Value: Boolean);
    procedure SetText(const Value: string);
  protected
    /// <summary>Returns the text of the item, shown by the editor of the collection in the IDE.</summary>
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;

    /// <summary>Copies all the properties from another TS4YSegmentedButtonItem.</summary>
    procedure Assign(Source: TPersistent); override;
  published
    /// <summary>A short text after the text, in a lighter color, such as a count ("Open 9"). Empty, the default: no badge.</summary>
    property Badge: string read FBadge write SetBadge;
    /// <summary>False: the item is grayed out, and the user cannot choose it with the mouse, the finger or the keyboard. The code can. The default is True.</summary>
    property Enabled: Boolean read FEnabled write SetEnabled default True;
    /// <summary>The hint shown when the mouse rests on the item. Empty, the default: the Hint of the segmented button.</summary>
    property Hint: string read FHint write FHint;
    /// <summary>The icon of the item in the Images of the segmented button, before the text. -1, the default: no icon.</summary>
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    /// <summary>True when the item is chosen. Choosing it, in sbmSingle, un-chooses the others. The default is False.</summary>
    property Selected: Boolean read FSelected write SetSelected default False;
    /// <summary>A value free for the application. The segmented button does not use it.</summary>
    property Tag: NativeInt read FTag write FTag default 0;
    /// <summary>The text of the segment. It can be empty, for a segment with only an icon.</summary>
    property Text: string read FText write SetText;
  end;

  /// <summary>
  /// The items of a segmented button, in their order from left to right.
  /// </summary>
  TS4YSegmentedButtonItems = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TS4YSegmentedButtonItem;
    procedure SetItem(Index: Integer; const Value: TS4YSegmentedButtonItem);
  protected
    /// <summary>Lays out and redraws the segmented button when the items change.</summary>
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AOwner: TPersistent);

    /// <summary>Adds an item at the end and returns it.</summary>
    function Add: TS4YSegmentedButtonItem; overload;
    /// <summary>Adds an item with AText, and with ABadge when it is not empty, at the end and returns it.</summary>
    function Add(const AText: string; const ABadge: string = ''): TS4YSegmentedButtonItem; overload;

    /// <summary>The items, from left to right.</summary>
    property Items[Index: Integer]: TS4YSegmentedButtonItem read GetItem write SetItem; default;
  end;

  /// <summary>
  /// A segmented button: a row of segments, joined together, for choosing one option (as a group of radio buttons) or more options (as a group of check boxes).
  /// </summary>
  /// <remarks>
  /// The segments are the Items: each one has a text, an icon of Images, a badge (a short text such as a count) and can be disabled. With sbmSingle ItemIndex is the chosen item and the thumb slides to it (AnimationDuration); with sbmMultiple each touch turns an item on or off, Selected[Index].
  /// The segments are as wide as the widest one, or each as wide as its content (SegmentWidth); with AutoSize the control follows them, with Align Top or Client, as on a phone, they divide the width.
  /// The user chooses with the mouse, the finger and the keyboard: one stop of Tab for the whole control, the arrows, Home and End move among the enabled items (in sbmSingle they choose at once), Space chooses or turns on and off.
  /// ItemIndex can be bound with the LiveBindings, as the one of a list: the changes of the user are sent to the link at once when it has Track, else when the control loses the focus.
  /// The look comes from the style S4YSegmentedButtonStyle: the parts track, thumb, border, text, icon, focus and the colors accentcolor, tintcolor, hovercolor, selectedtextcolor, accenttextcolor, tinttextcolor and disabledtextcolor.
  /// </remarks>
  TS4YSegmentedButton = class(TStyledControl)
  public const
    C_DEFAULT_ANIMATION_DURATION = 200;
  strict private
    FAnimation: TFloatAnimation;
    FAnimationDuration: Integer;
    FAutoSize: Boolean;
    FContentValid: Boolean;
    FContentWidths: TArray<Single>;
    FFocusIndex: Integer;
    FHintChanged: Boolean;
    FHoverIndex: Integer;
    FImageLink: TImageLink;
    FItems: TS4YSegmentedButtonItems;
    FOnChange: TNotifyEvent;
    FPressedIndex: Integer;
    FSegmentWidth: TS4YSegmentedButtonSegmentWidth;
    FSelectionMode: TS4YSegmentedButtonSelectionMode;
    FStyleAccentColor: TAlphaColor;
    FStyleAccentTextColor: TAlphaColor;
    FStyleBorderColor: TAlphaColor;
    FStyleBorderThickness: Single;
    FStyleCornerRadius: Single;
    FStyleDisabledTextColor: TAlphaColor;
    FStyleFocusColor: TAlphaColor;
    FStyleFocusThickness: Single;
    FStyleFont: TFont;
    FStyleHeight: Single;
    FStyleHoverColor: TAlphaColor;
    FStyleIconSize: Single;
    FStyleInset: Single;
    FStylePadding: Single;
    FStyleSelectedTextColor: TAlphaColor;
    FStyleTextColor: TAlphaColor;
    FStyleThumbColor: TAlphaColor;
    FStyleThumbStrokeColor: TAlphaColor;
    FStyleTintColor: TAlphaColor;
    FStyleTintTextColor: TAlphaColor;
    FStyleTrackColor: TAlphaColor;
    FTextLayout: TTextLayout;
    FThumbPosition: Single;
    FVariant: TS4YSegmentedButtonVariant;

    function ActivateByUser(const AIndex: Integer): Boolean;
    function ApplyItemIndex(const AIndex: Integer; Animate: Boolean): Boolean;
    function ApplySelected(const AIndex: Integer; Selected: Boolean): Boolean;
    function CanChangeByUser: Boolean;
    function CornerRadius: Single;
    procedure DrawSegmentContent(const AIndex: Integer; const ASegmentRect: TRectF);
    function GetImages: TCustomImageList;
    function GetItemIndex: Integer;
    function GetSelected(Index: Integer): Boolean;
    function HasIcon(const AIndex: Integer): Boolean;
    procedure ImageLinkChange(Sender: TObject);
    function IsAnimationDurationStored: Boolean;
    function IsLinkReadOnly: Boolean;
    function IsValidIndex(const AIndex: Integer): Boolean;
    procedure MeasureContent;
    procedure MoveThumb(const AFromIndex, AToIndex: Integer; Animate: Boolean);
    function NaturalWidth: Single;
    function NextEnabledIndex(const AFromIndex, ADirection: Integer): Integer;
    procedure NotifyLinks;
    function SegmentAt(const AX, AY: Single): Integer;
    function SegmentRects: TArray<TRectF>;
    procedure SetAnimationDuration(const Value: Integer);
    procedure SetAutoSize(const Value: Boolean);
    procedure SetImages(const Value: TCustomImageList);
    procedure SetItemIndex(const Value: Integer);
    procedure SetItems(const Value: TS4YSegmentedButtonItems);
    procedure SetSegmentWidth(const Value: TS4YSegmentedButtonSegmentWidth);
    procedure SetSelected(Index: Integer; const Value: Boolean);
    procedure SetSelectionMode(const Value: TS4YSegmentedButtonSelectionMode);
    procedure SetThumbPosition(const Value: Single);
    procedure SetVariant(const Value: TS4YSegmentedButtonVariant);
    function TextColor(const AIndex: Integer; const ACoverage: Single): TAlphaColor;
    function TextWidth(const AText: string): Single;
    function ThumbCoverage(const AIndex: Integer): Single;
    function ThumbRect(const ARects: TArray<TRectF>): TRectF;
    procedure UpdateHover(const AIndex: Integer);
    procedure UpdateSize;
  private
    procedure ItemsChanged;
    procedure ItemSelectedChanged(const AIndex: Integer; Selected: Boolean);
  protected
    procedure ApplyStyle; override;
    function CanObserve(const ID: Integer): Boolean; override;
    procedure DoChange; virtual;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure DoMouseLeave; override;
    function GetData: TValue; override;
    function GetDefaultSize: TSizeF; override;
    function GetHintString: string; override;
    function GetStyleObject: TFmxObject; override;
    function HasHint: Boolean; override;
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

    /// <summary>The number of the chosen items.</summary>
    function SelectedCount: Integer;

    /// <summary>True when the item at the position Index is chosen. Choosing it, in sbmSingle, un-chooses the others.</summary>
    property Selected[Index: Integer]: Boolean read GetSelected write SetSelected;
    /// <summary>The place of the thumb, as a position in Items: it has decimals while the thumb slides from an item to another.</summary>
    property ThumbPosition: Single read FThumbPosition write SetThumbPosition;
  published
    property Align;
    /// <summary>The milliseconds that the thumb takes to slide to the chosen item. Zero: no animation. The default is 200.</summary>
    property AnimationDuration: Integer read FAnimationDuration write SetAnimationDuration stored IsAnimationDurationStored;
    property Anchors;
    /// <summary>True: the size follows the segments (the width, and the height with Align None, Top or Bottom as far as the Align allows). The default is True.</summary>
    property AutoSize: Boolean read FAutoSize write SetAutoSize default True;
    property Enabled;
    property Height;
    property Hint;
    property HitTest;
    /// <summary>The image list of the icons of the items (ImageIndex of each item).</summary>
    property Images: TCustomImageList read GetImages write SetImages;
    /// <summary>Position in Items of the chosen item, or of the first chosen one in sbmMultiple; -1 when no item is chosen. Setting it chooses that item and un-chooses the others.</summary>
    property ItemIndex: Integer read GetItemIndex write SetItemIndex stored False default -1;
    /// <summary>The items, from left to right: the text, the icon, the badge and the state of each segment.</summary>
    property Items: TS4YSegmentedButtonItems read FItems write SetItems;
    property Margins;
    property Opacity;
    property PopupMenu;
    property Position;
    property RotationAngle;
    property RotationCenter;
    property Scale;
    /// <summary>How wide the segments are: all as wide as the widest one (sbwEqual, the default) or each as wide as its content (sbwContent).</summary>
    property SegmentWidth: TS4YSegmentedButtonSegmentWidth read FSegmentWidth write SetSegmentWidth default sbwEqual;
    /// <summary>How many items the user can choose: one (sbmSingle, the default) or any number (sbmMultiple).</summary>
    property SelectionMode: TS4YSegmentedButtonSelectionMode read FSelectionMode write SetSelectionMode default sbmSingle;
    property ShowHint;
    property Size;
    property StyleLookup;
    property TabOrder;
    property TabStop;
    /// <summary>How the segmented button is painted: a track with a thumb (sbvTonal, the default) or a border with the chosen item filled (sbvOutlined).</summary>
    property Variant: TS4YSegmentedButtonVariant read FVariant write SetVariant default sbvTonal;
    property Visible;
    property Width;

    /// <summary>Fires when the chosen items change, by the user or by the code.</summary>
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

  FMX.Objects,
  FMX.Styles,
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
  // The values used when the style has no part for them: the ones of the Windows style
  C_BADGE_OPACITY = 0.7;
  C_CONTENT_GAP = 6;
  C_DEFAULT_ACCENT_COLOR = $FF0F6CBD;
  C_DEFAULT_ACCENT_TEXT_COLOR = $FFFFFFFF;
  C_DEFAULT_BORDER_COLOR = $FFD1D1D1;
  C_DEFAULT_BORDER_THICKNESS = 1;
  C_DEFAULT_CORNER_RADIUS = 4;
  C_DEFAULT_DISABLED_TEXT_COLOR = $FFBDBDBD;
  C_DEFAULT_FOCUS_COLOR = $FF0F6CBD;
  C_DEFAULT_FOCUS_THICKNESS = 2;
  C_DEFAULT_FONT_SIZE = 14;
  C_DEFAULT_HEIGHT = 32;
  C_DEFAULT_HOVER_COLOR = $0F000000;
  C_DEFAULT_ICON_SIZE = 16;
  C_DEFAULT_INSET = 2;
  C_DEFAULT_PADDING = 12;
  C_DEFAULT_SELECTED_TEXT_COLOR = $FF242424;
  C_DEFAULT_TEXT_COLOR = $FF424242;
  C_DEFAULT_THUMB_COLOR = $FFFFFFFF;
  C_DEFAULT_THUMB_STROKE_COLOR = $FFD1D1D1;
  C_DEFAULT_TINT_COLOR = $FFCFE4FA;
  C_DEFAULT_TINT_TEXT_COLOR = $FF0F548C;
  C_DEFAULT_TRACK_COLOR = $FFF0F0F0;
  C_DEFAULT_WIDTH = 240;
  C_EMPTY_WIDTH = 64;
  C_FRAMEWORK_EXTENSION = 'FMX';                          // Not localize
  C_MILLISECONDS_PER_SECOND = 1000;
  C_STYLE_ACCENT_COLOR = 'accentcolor';                   // Not localize
  C_STYLE_ACCENT_TEXT_COLOR = 'accenttextcolor';          // Not localize
  C_STYLE_BORDER = 'border';                              // Not localize
  C_STYLE_DISABLED_TEXT_COLOR = 'disabledtextcolor';      // Not localize
  C_STYLE_FOCUS = 'focus';                                // Not localize
  C_STYLE_HOVER_COLOR = 'hovercolor';                     // Not localize
  C_STYLE_ICON = 'icon';                                  // Not localize
  C_STYLE_SELECTED_TEXT_COLOR = 'selectedtextcolor';      // Not localize
  C_STYLE_TEXT = 'text';                                  // Not localize
  C_STYLE_THUMB = 'thumb';                                // Not localize
  C_STYLE_TINT_COLOR = 'tintcolor';                       // Not localize
  C_STYLE_TINT_TEXT_COLOR = 'tinttextcolor';              // Not localize
  C_STYLE_TRACK = 'track';                                // Not localize
  C_THUMB_POSITION_PROPERTY = 'ThumbPosition';            // Not localize
  C_TOLERANCE = 0.001;

{ TS4YSegmentedButtonItem }

constructor TS4YSegmentedButtonItem.Create(Collection: TCollection);
begin
  inherited;

  FEnabled := True;
  FImageIndex := -1;
end;

procedure TS4YSegmentedButtonItem.Assign(Source: TPersistent);
var
  LSource: TS4YSegmentedButtonItem;
begin
  if Source is TS4YSegmentedButtonItem then
  begin
    LSource := TS4YSegmentedButtonItem(Source);
    FBadge := LSource.Badge;
    FEnabled := LSource.Enabled;
    FHint := LSource.Hint;
    FImageIndex := LSource.ImageIndex;
    FSelected := LSource.Selected;
    FTag := LSource.Tag;
    FText := LSource.Text;
    Changed(False);
  end
  else
  begin
    inherited;
  end;
end;

function TS4YSegmentedButtonItem.GetDisplayName: string;
begin
  if FText <> '' then
  begin
    Result := FText;
  end
  else
  begin
    Result := inherited GetDisplayName;
  end;
end;

procedure TS4YSegmentedButtonItem.SetBadge(const Value: string);
begin
  if FBadge = Value then
  begin
    Exit;
  end;

  FBadge := Value;
  Changed(False);
end;

procedure TS4YSegmentedButtonItem.SetEnabled(const Value: Boolean);
begin
  if FEnabled = Value then
  begin
    Exit;
  end;

  FEnabled := Value;
  Changed(False);
end;

procedure TS4YSegmentedButtonItem.SetImageIndex(const Value: TImageIndex);
begin
  if FImageIndex = Value then
  begin
    Exit;
  end;

  FImageIndex := Value;
  Changed(False);
end;

procedure TS4YSegmentedButtonItem.SetSelected(const Value: Boolean);
var
  LOwner: TPersistent;
begin
  LOwner := nil;

  if Collection is TS4YSegmentedButtonItems then
  begin
    LOwner := TS4YSegmentedButtonItems(Collection).Owner;
  end;

  // The segmented button keeps the rule of sbmSingle and fires OnChange; while the form is read the value is only kept
  if (LOwner is TS4YSegmentedButton) and not (csLoading in TS4YSegmentedButton(LOwner).ComponentState) then
  begin
    TS4YSegmentedButton(LOwner).ItemSelectedChanged(Index, Value);
  end
  else
  begin
    FSelected := Value;
  end;
end;

procedure TS4YSegmentedButtonItem.SetText(const Value: string);
begin
  if FText = Value then
  begin
    Exit;
  end;

  FText := Value;
  Changed(False);
end;

{ TS4YSegmentedButtonItems }

constructor TS4YSegmentedButtonItems.Create(AOwner: TPersistent);
begin
  inherited Create(AOwner, TS4YSegmentedButtonItem);
end;

function TS4YSegmentedButtonItems.Add: TS4YSegmentedButtonItem;
begin
  Result := TS4YSegmentedButtonItem(inherited Add);
end;

function TS4YSegmentedButtonItems.Add(const AText: string; const ABadge: string): TS4YSegmentedButtonItem;
begin
  BeginUpdate;
  try
    Result := Add;
    Result.Text := AText;
    Result.Badge := ABadge;
  finally
    EndUpdate;
  end;
end;

function TS4YSegmentedButtonItems.GetItem(Index: Integer): TS4YSegmentedButtonItem;
begin
  Result := TS4YSegmentedButtonItem(inherited GetItem(Index));
end;

procedure TS4YSegmentedButtonItems.SetItem(Index: Integer; const Value: TS4YSegmentedButtonItem);
begin
  inherited SetItem(Index, Value);
end;

procedure TS4YSegmentedButtonItems.Update(Item: TCollectionItem);
begin
  inherited;

  if Owner is TS4YSegmentedButton then
  begin
    TS4YSegmentedButton(Owner).ItemsChanged;
  end;
end;

{ TS4YSegmentedButton }

constructor TS4YSegmentedButton.Create(AOwner: TComponent);
begin
  inherited;

  FAnimationDuration := C_DEFAULT_ANIMATION_DURATION;
  FAutoSize := True;
  FFocusIndex := -1;
  FHoverIndex := -1;
  FPressedIndex := -1;
  FThumbPosition := -1;

  FStyleAccentColor := C_DEFAULT_ACCENT_COLOR;
  FStyleAccentTextColor := C_DEFAULT_ACCENT_TEXT_COLOR;
  FStyleBorderColor := C_DEFAULT_BORDER_COLOR;
  FStyleBorderThickness := C_DEFAULT_BORDER_THICKNESS;
  FStyleCornerRadius := C_DEFAULT_CORNER_RADIUS;
  FStyleDisabledTextColor := C_DEFAULT_DISABLED_TEXT_COLOR;
  FStyleFocusColor := C_DEFAULT_FOCUS_COLOR;
  FStyleFocusThickness := C_DEFAULT_FOCUS_THICKNESS;
  FStyleHeight := C_DEFAULT_HEIGHT;
  FStyleHoverColor := C_DEFAULT_HOVER_COLOR;
  FStyleIconSize := C_DEFAULT_ICON_SIZE;
  FStyleInset := C_DEFAULT_INSET;
  FStylePadding := C_DEFAULT_PADDING;
  FStyleSelectedTextColor := C_DEFAULT_SELECTED_TEXT_COLOR;
  FStyleTextColor := C_DEFAULT_TEXT_COLOR;
  FStyleThumbColor := C_DEFAULT_THUMB_COLOR;
  FStyleThumbStrokeColor := C_DEFAULT_THUMB_STROKE_COLOR;
  FStyleTintColor := C_DEFAULT_TINT_COLOR;
  FStyleTintTextColor := C_DEFAULT_TINT_TEXT_COLOR;
  FStyleTrackColor := C_DEFAULT_TRACK_COLOR;

  FStyleFont := TFont.Create;
  FStyleFont.Size := C_DEFAULT_FONT_SIZE;

  FTextLayout := TTextLayoutManager.DefaultTextLayout.Create;

  FImageLink := TImageLink.Create;
  FImageLink.IgnoreIndex := True;
  FImageLink.OnChange := ImageLinkChange;

  FItems := TS4YSegmentedButtonItems.Create(Self);

  CanFocus := True;
  Cursor := crHandPoint;
  HitTest := True;
end;

destructor TS4YSegmentedButton.Destroy;
begin
  FreeAndNil(FItems);
  FreeAndNil(FImageLink);
  FreeAndNil(FTextLayout);
  FreeAndNil(FStyleFont);

  inherited;
end;

function TS4YSegmentedButton.ActivateByUser(const AIndex: Integer): Boolean;
begin
  Result := False;

  if not IsValidIndex(AIndex) or not FItems[AIndex].Enabled or not CanChangeByUser then
  begin
    Exit;
  end;

  if FSelectionMode = sbmSingle then
  begin
    Result := ApplyItemIndex(AIndex, True);
  end
  else
  begin
    Result := ApplySelected(AIndex, not FItems[AIndex].Selected);
  end;

  if Result then
  begin
    NotifyLinks;
  end;
end;

function TS4YSegmentedButton.ApplyItemIndex(const AIndex: Integer; Animate: Boolean): Boolean;
var
  LIndex: Integer;
  LOldIndex: Integer;
begin
  Result := False;
  LIndex := AIndex;

  if not IsValidIndex(LIndex) then
  begin
    LIndex := -1;
  end;

  LOldIndex := GetItemIndex;

  for var I := 0 to FItems.Count - 1 do
  begin
    if FItems[I].FSelected <> (I = LIndex) then
    begin
      FItems[I].FSelected := I = LIndex;
      Result := True;
    end;
  end;

  if not Result then
  begin
    Exit;
  end;

  if LIndex >= 0 then
  begin
    FFocusIndex := LIndex;
  end;

  MoveThumb(LOldIndex, LIndex, Animate);
  DoChange;
end;

function TS4YSegmentedButton.ApplySelected(const AIndex: Integer; Selected: Boolean): Boolean;
begin
  Result := False;

  if not IsValidIndex(AIndex) then
  begin
    Exit;
  end;

  // In sbmSingle choosing an item is choosing its position, and un-choosing the chosen item leaves none
  if FSelectionMode = sbmSingle then
  begin
    if Selected then
    begin
      Result := ApplyItemIndex(AIndex, True);
    end
    else if FItems[AIndex].FSelected then
    begin
      Result := ApplyItemIndex(-1, False);
    end;

    Exit;
  end;

  if FItems[AIndex].FSelected = Selected then
  begin
    Exit;
  end;

  FItems[AIndex].FSelected := Selected;
  FFocusIndex := AIndex;
  Result := True;
  Repaint;
  DoChange;
end;

procedure TS4YSegmentedButton.ApplyStyle;
var
  LColorPart: TRectangle;
  LDefaultFont: TFont;
  LPart: TRectangle;
  LTextPart: TText;

  function StyleColor(const AName: string; const ADefault: TAlphaColor): TAlphaColor;
  begin
    LColorPart := nil;
    FindStyleResource<TRectangle>(AName, LColorPart);

    if LColorPart <> nil then
    begin
      Result := LColorPart.Fill.Color;
    end
    else
    begin
      Result := ADefault;
    end;
  end;

begin
  inherited;

  FStyleAccentColor := StyleColor(C_STYLE_ACCENT_COLOR, C_DEFAULT_ACCENT_COLOR);
  FStyleAccentTextColor := StyleColor(C_STYLE_ACCENT_TEXT_COLOR, C_DEFAULT_ACCENT_TEXT_COLOR);
  FStyleDisabledTextColor := StyleColor(C_STYLE_DISABLED_TEXT_COLOR, C_DEFAULT_DISABLED_TEXT_COLOR);
  FStyleHoverColor := StyleColor(C_STYLE_HOVER_COLOR, C_DEFAULT_HOVER_COLOR);
  FStyleSelectedTextColor := StyleColor(C_STYLE_SELECTED_TEXT_COLOR, C_DEFAULT_SELECTED_TEXT_COLOR);
  FStyleTintColor := StyleColor(C_STYLE_TINT_COLOR, C_DEFAULT_TINT_COLOR);
  FStyleTintTextColor := StyleColor(C_STYLE_TINT_TEXT_COLOR, C_DEFAULT_TINT_TEXT_COLOR);

  // The track gives its color, the radius of the corners and the height of the control
  FStyleTrackColor := C_DEFAULT_TRACK_COLOR;
  FStyleCornerRadius := C_DEFAULT_CORNER_RADIUS;
  FStyleHeight := C_DEFAULT_HEIGHT;
  LPart := nil;
  FindStyleResource<TRectangle>(C_STYLE_TRACK, LPart);

  if LPart <> nil then
  begin
    FStyleTrackColor := LPart.Fill.Color;
    FStyleCornerRadius := LPart.XRadius;
    FStyleHeight := LPart.Height;
  end;

  // The thumb gives its fill, its border and, in Margins.Left, the space around it inside the track
  FStyleThumbColor := C_DEFAULT_THUMB_COLOR;
  FStyleThumbStrokeColor := C_DEFAULT_THUMB_STROKE_COLOR;
  FStyleInset := C_DEFAULT_INSET;
  LPart := nil;
  FindStyleResource<TRectangle>(C_STYLE_THUMB, LPart);

  if LPart <> nil then
  begin
    FStyleThumbColor := LPart.Fill.Color;
    FStyleInset := LPart.Margins.Left;

    if LPart.Stroke.Kind = TBrushKind.None then
    begin
      FStyleThumbStrokeColor := TAlphaColors.Null;
    end
    else
    begin
      FStyleThumbStrokeColor := LPart.Stroke.Color;
    end;
  end;

  FStyleBorderColor := C_DEFAULT_BORDER_COLOR;
  FStyleBorderThickness := C_DEFAULT_BORDER_THICKNESS;
  LPart := nil;
  FindStyleResource<TRectangle>(C_STYLE_BORDER, LPart);

  if LPart <> nil then
  begin
    FStyleBorderColor := LPart.Stroke.Color;
    FStyleBorderThickness := LPart.Stroke.Thickness;
  end;

  FStyleFocusColor := C_DEFAULT_FOCUS_COLOR;
  FStyleFocusThickness := C_DEFAULT_FOCUS_THICKNESS;
  LPart := nil;
  FindStyleResource<TRectangle>(C_STYLE_FOCUS, LPart);

  if LPart <> nil then
  begin
    FStyleFocusColor := LPart.Stroke.Color;
    FStyleFocusThickness := LPart.Stroke.Thickness;
  end;

  FStyleIconSize := C_DEFAULT_ICON_SIZE;
  LPart := nil;
  FindStyleResource<TRectangle>(C_STYLE_ICON, LPart);

  if LPart <> nil then
  begin
    FStyleIconSize := LPart.Width;
  end;

  // The text gives the font, the color of the items not chosen and, in Margins.Left, the space at the sides of a segment
  LDefaultFont := TFont.Create;
  try
    LDefaultFont.Size := C_DEFAULT_FONT_SIZE;
    FStyleFont.Assign(LDefaultFont);
  finally
    LDefaultFont.Free;
  end;

  FStyleTextColor := C_DEFAULT_TEXT_COLOR;
  FStylePadding := C_DEFAULT_PADDING;
  LTextPart := nil;
  FindStyleResource<TText>(C_STYLE_TEXT, LTextPart);

  if LTextPart <> nil then
  begin
    FStyleFont.Assign(LTextPart.TextSettings.Font);
    FStyleTextColor := LTextPart.TextSettings.FontColor;
    FStylePadding := LTextPart.Margins.Left;
  end;

  FContentValid := False;
  UpdateSize;
  Repaint;
end;

function TS4YSegmentedButton.CanChangeByUser: Boolean;
begin
  Result := True;

  // A dataset that is not in edit mode, or that cannot be edited, does not take the change: the choice stays
  if Observers.IsObserving(TObserverMapping.EditLinkID) then
  begin
    Result := not TLinkObservers.EditLinkIsReadOnly(Observers) and TLinkObservers.EditLinkEdit(Observers);
  end;
end;

function TS4YSegmentedButton.CanObserve(const ID: Integer): Boolean;
begin
  // The link that gives the position (ControlValue), the one of a dataset (EditLink): as the ItemIndex of a list
  Result := (ID = TObserverMapping.EditLinkID) or (ID = TObserverMapping.ControlValueID);
end;

function TS4YSegmentedButton.CornerRadius: Single;
begin
  Result := Max(Min(FStyleCornerRadius, Min(Width, Height) / 2), 0);
end;

procedure TS4YSegmentedButton.DoChange;
begin
  if Assigned(FOnChange) then
  begin
    FOnChange(Self);
  end;
end;

procedure TS4YSegmentedButton.DoEnter;
begin
  inherited;

  // The keyboard starts from the chosen item, else from the first one that can be chosen
  if not IsValidIndex(FFocusIndex) or not FItems[FFocusIndex].Enabled then
  begin
    FFocusIndex := GetItemIndex;
  end;

  if not IsValidIndex(FFocusIndex) or not FItems[FFocusIndex].Enabled then
  begin
    FFocusIndex := NextEnabledIndex(-1, 1);
  end;

  Repaint;
end;

procedure TS4YSegmentedButton.DoExit;
begin
  // A link without Track receives the position here, when the control loses the focus
  if Observers.IsObserving(TObserverMapping.EditLinkID) and TLinkObservers.EditLinkIsModified(Observers) then
  begin
    TLinkObservers.EditLinkUpdate(Observers);
  end;

  if Observers.IsObserving(TObserverMapping.ControlValueID) then
  begin
    TLinkObservers.ControlValueUpdate(Observers);
  end;

  inherited;

  Repaint;
end;

procedure TS4YSegmentedButton.DoMouseLeave;
begin
  inherited;

  UpdateHover(-1);

  // The form has already left the control: its hint closes by itself
  FHintChanged := False;
end;

procedure TS4YSegmentedButton.DrawSegmentContent(const AIndex: Integer; const ASegmentRect: TRectF);
var
  LAvailable: Single;
  LBadgeWidth: Single;
  LColor: TAlphaColor;
  LIconWidth: Single;
  LItem: TS4YSegmentedButtonItem;
  LLeft: Single;
  LTextWidth: Single;
  LTotal: Single;

  procedure RenderText(const AText: string; const ALeft, AWidth: Single; const AOpacity: Single);
  begin
    FTextLayout.BeginUpdate;
    try
      FTextLayout.Font.Assign(FStyleFont);
      FTextLayout.Color := LColor;
      FTextLayout.HorizontalAlign := TTextAlign.Leading;
      FTextLayout.VerticalAlign := TTextAlign.Center;
      FTextLayout.WordWrap := False;
      FTextLayout.Trimming := TTextTrimming.Character;
      FTextLayout.Opacity := AbsoluteOpacity * AOpacity;
      FTextLayout.TopLeft := TPointF.Create(ALeft, ASegmentRect.Top);
      FTextLayout.MaxSize := TPointF.Create(Max(AWidth, 0), ASegmentRect.Height);
      FTextLayout.Text := AText;
    finally
      FTextLayout.EndUpdate;
    end;

    FTextLayout.RenderLayout(Canvas);
  end;

begin
  LItem := FItems[AIndex];
  LColor := TextColor(AIndex, ThumbCoverage(AIndex));
  LIconWidth := 0;
  LTextWidth := 0;
  LBadgeWidth := 0;

  if HasIcon(AIndex) then
  begin
    LIconWidth := FStyleIconSize;
  end;

  if LItem.Text <> '' then
  begin
    LTextWidth := TextWidth(LItem.Text);
  end;

  if LItem.Badge <> '' then
  begin
    LBadgeWidth := TextWidth(LItem.Badge);
  end;

  LTotal := LIconWidth + LTextWidth + LBadgeWidth;

  if (LIconWidth > 0) and (LTextWidth + LBadgeWidth > 0) then
  begin
    LTotal := LTotal + C_CONTENT_GAP;
  end;

  if (LTextWidth > 0) and (LBadgeWidth > 0) then
  begin
    LTotal := LTotal + C_CONTENT_GAP;
  end;

  // A segment narrower than its content shortens the text, which ends with an ellipsis
  LAvailable := ASegmentRect.Width - 2 * FStylePadding;

  if LTotal > LAvailable then
  begin
    LTextWidth := Max(LTextWidth - (LTotal - LAvailable), 0);
    LTotal := LAvailable;
  end;

  LLeft := ASegmentRect.Left + FStylePadding + Max((LAvailable - LTotal) / 2, 0);

  if LIconWidth > 0 then
  begin
    Images.Draw(Canvas, TRectF.Create(LLeft, ASegmentRect.CenterPoint.Y - FStyleIconSize / 2, LLeft + FStyleIconSize,
      ASegmentRect.CenterPoint.Y + FStyleIconSize / 2), LItem.ImageIndex, AbsoluteOpacity);
    LLeft := LLeft + LIconWidth + C_CONTENT_GAP;
  end;

  if LTextWidth > 0 then
  begin
    RenderText(LItem.Text, LLeft, LTextWidth, 1);
    LLeft := LLeft + LTextWidth + C_CONTENT_GAP;
  end;

  if LBadgeWidth > 0 then
  begin
    RenderText(LItem.Badge, LLeft, LBadgeWidth, C_BADGE_OPACITY);
  end;
end;

function TS4YSegmentedButton.GetData: TValue;
begin
  Result := GetItemIndex;
end;

function TS4YSegmentedButton.GetDefaultSize: TSizeF;
begin
  Result := TSizeF.Create(C_DEFAULT_WIDTH, C_DEFAULT_HEIGHT);
end;

function TS4YSegmentedButton.GetHintString: string;
begin
  // The hint of the item under the mouse, else the one of the control
  if IsValidIndex(FHoverIndex) and (FItems[FHoverIndex].Hint <> '') then
  begin
    Result := FItems[FHoverIndex].Hint;
  end
  else
  begin
    Result := inherited GetHintString;
  end;
end;

function TS4YSegmentedButton.GetImages: TCustomImageList;
begin
  Result := TCustomImageList(FImageLink.Images);
end;

function TS4YSegmentedButton.GetItemIndex: Integer;
var
  LIndex: Integer;
begin
  Result := -1;
  LIndex := 0;

  while (Result < 0) and (LIndex < FItems.Count) do
  begin
    if FItems[LIndex].FSelected then
    begin
      Result := LIndex;
    end;

    Inc(LIndex);
  end;
end;

function TS4YSegmentedButton.GetSelected(Index: Integer): Boolean;
begin
  Result := IsValidIndex(Index) and FItems[Index].FSelected;
end;

function TS4YSegmentedButton.GetStyleObject: TFmxObject;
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

function TS4YSegmentedButton.HasHint: Boolean;
begin
  // The form asks for the hint again only when the mouse goes on another control: no hint for one
  // move makes it close the hint of the previous item, the next move shows the one of the new item.
  if FHintChanged then
  begin
    FHintChanged := False;
    Result := False;
  end
  else if IsValidIndex(FHoverIndex) and (FItems[FHoverIndex].Hint <> '') then
  begin
    Result := CanShowHint;
  end
  else
  begin
    Result := inherited HasHint;
  end;
end;

function TS4YSegmentedButton.HasIcon(const AIndex: Integer): Boolean;
begin
  Result := (Images <> nil) and (FItems[AIndex].ImageIndex >= 0) and Images.BitmapExists(FItems[AIndex].ImageIndex);
end;

procedure TS4YSegmentedButton.ImageLinkChange(Sender: TObject);
begin
  FContentValid := False;
  UpdateSize;
  Repaint;
end;

function TS4YSegmentedButton.IsAnimationDurationStored: Boolean;
begin
  Result := FAnimationDuration <> C_DEFAULT_ANIMATION_DURATION;
end;

function TS4YSegmentedButton.IsLinkReadOnly: Boolean;
begin
  Result := Observers.IsObserving(TObserverMapping.EditLinkID) and TLinkObservers.EditLinkIsReadOnly(Observers);
end;

function TS4YSegmentedButton.IsValidIndex(const AIndex: Integer): Boolean;
begin
  Result := (AIndex >= 0) and (AIndex < FItems.Count);
end;

procedure TS4YSegmentedButton.ItemsChanged;
begin
  if FItems = nil then
  begin
    Exit;
  end;

  // Items added, deleted or moved: the thumb goes at once to the place of the chosen item
  if FAnimation <> nil then
  begin
    FAnimation.Stop;
  end;

  FThumbPosition := GetItemIndex;

  if FFocusIndex >= FItems.Count then
  begin
    FFocusIndex := FItems.Count - 1;
  end;

  if FHoverIndex >= FItems.Count then
  begin
    FHoverIndex := -1;
  end;

  FPressedIndex := -1;
  FContentValid := False;
  UpdateSize;
  Repaint;
end;

procedure TS4YSegmentedButton.ItemSelectedChanged(const AIndex: Integer; Selected: Boolean);
begin
  ApplySelected(AIndex, Selected);
end;

procedure TS4YSegmentedButton.KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState);
var
  LIndex: Integer;
begin
  if IsLinkReadOnly or (FItems.Count = 0) then
  begin
    inherited;
    Exit;
  end;

  if KeyChar = ' ' then
  begin
    ActivateByUser(FFocusIndex);
    Key := 0;
    KeyChar := #0;
    Exit;
  end;

  case Key of
    vkLeft, vkUp:
      LIndex := NextEnabledIndex(FFocusIndex, -1);
    vkRight, vkDown:
      LIndex := NextEnabledIndex(FFocusIndex, 1);
    vkHome:
      LIndex := NextEnabledIndex(-1, 1);
    vkEnd:
      LIndex := NextEnabledIndex(FItems.Count, -1);
  else
    inherited;
    Exit;
  end;

  Key := 0;

  if not IsValidIndex(LIndex) then
  begin
    Exit;
  end;

  // In sbmSingle the arrows choose at once, as in a group of radio buttons; in sbmMultiple they only move the focus
  FFocusIndex := LIndex;

  if FSelectionMode = sbmSingle then
  begin
    ActivateByUser(LIndex);
  end;

  Repaint;
end;

procedure TS4YSegmentedButton.Loaded;
begin
  inherited;

  // A form that chose more items in sbmSingle keeps the first one
  if (FSelectionMode = sbmSingle) and (SelectedCount > 1) then
  begin
    ApplyItemIndex(GetItemIndex, False);
  end;

  FThumbPosition := GetItemIndex;
  FContentValid := False;
  UpdateSize;
end;

procedure TS4YSegmentedButton.MeasureContent;
var
  LItem: TS4YSegmentedButtonItem;
  LParts: Integer;
  LWidth: Single;
begin
  if FContentValid and (Length(FContentWidths) = FItems.Count) then
  begin
    Exit;
  end;

  SetLength(FContentWidths, FItems.Count);

  for var I := 0 to FItems.Count - 1 do
  begin
    LItem := FItems[I];
    LWidth := 0;
    LParts := 0;

    if HasIcon(I) then
    begin
      LWidth := LWidth + FStyleIconSize;
      Inc(LParts);
    end;

    if LItem.Text <> '' then
    begin
      LWidth := LWidth + TextWidth(LItem.Text);
      Inc(LParts);
    end;

    if LItem.Badge <> '' then
    begin
      LWidth := LWidth + TextWidth(LItem.Badge);
      Inc(LParts);
    end;

    if LParts > 1 then
    begin
      LWidth := LWidth + (LParts - 1) * C_CONTENT_GAP;
    end;

    FContentWidths[I] := Ceil(LWidth + 2 * FStylePadding);
  end;

  FContentValid := True;
end;

procedure TS4YSegmentedButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
var
  LIndex: Integer;
begin
  inherited;

  if IsLinkReadOnly or (Button <> TMouseButton.mbLeft) then
  begin
    Exit;
  end;

  LIndex := SegmentAt(X, Y);

  if not IsValidIndex(LIndex) or not FItems[LIndex].Enabled then
  begin
    Exit;
  end;

  // The choice is made when the button goes up on the same segment, as with a button
  FPressedIndex := LIndex;
  FFocusIndex := LIndex;
  Capture;
  Repaint;
end;

procedure TS4YSegmentedButton.MouseMove(Shift: TShiftState; X, Y: Single);
begin
  inherited;

  // The finger has no hover: the light of the segment under it would stay after the touch
  if not (ssTouch in Shift) then
  begin
    UpdateHover(SegmentAt(X, Y));
  end;
end;

procedure TS4YSegmentedButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
var
  LPressedIndex: Integer;
begin
  inherited;

  if FPressedIndex < 0 then
  begin
    Exit;
  end;

  LPressedIndex := FPressedIndex;
  FPressedIndex := -1;
  ReleaseCapture;

  if SegmentAt(X, Y) = LPressedIndex then
  begin
    ActivateByUser(LPressedIndex);
  end;

  Repaint;
end;

procedure TS4YSegmentedButton.MoveThumb(const AFromIndex, AToIndex: Integer; Animate: Boolean);
begin
  if FAnimation <> nil then
  begin
    FAnimation.Stop;
  end;

  // The thumb appears and goes away at once: it slides only from an item to another
  if not Animate or (AFromIndex < 0) or (AToIndex < 0) or (FAnimationDuration <= 0) or (FSelectionMode <> sbmSingle) or
    (csLoading in ComponentState) or (csDesigning in ComponentState) or (Scene = nil) then
  begin
    FThumbPosition := AToIndex;
    Repaint;
    Exit;
  end;

  // The animation drives the property ThumbPosition (without a property it does not start)
  if FAnimation = nil then
  begin
    FAnimation := TFloatAnimation.Create(Self);
    FAnimation.Parent := Self;
    FAnimation.PropertyName := C_THUMB_POSITION_PROPERTY;
    FAnimation.Interpolation := TInterpolationType.Quadratic;
    FAnimation.AnimationType := TAnimationType.Out;
  end;

  // A thumb still sliding starts from where it is
  if FThumbPosition < 0 then
  begin
    FThumbPosition := AFromIndex;
  end;

  FAnimation.StartValue := FThumbPosition;
  FAnimation.StopValue := AToIndex;
  FAnimation.Duration := FAnimationDuration / C_MILLISECONDS_PER_SECOND;
  FAnimation.Start;
end;

function TS4YSegmentedButton.NaturalWidth: Single;
var
  LWidest: Single;
begin
  if FItems.Count = 0 then
  begin
    Result := C_EMPTY_WIDTH;
    Exit;
  end;

  MeasureContent;
  Result := 0;
  LWidest := 0;

  for var I := 0 to FItems.Count - 1 do
  begin
    Result := Result + FContentWidths[I];
    LWidest := Max(LWidest, FContentWidths[I]);
  end;

  if FSegmentWidth = sbwEqual then
  begin
    Result := LWidest * FItems.Count;
  end;
end;

function TS4YSegmentedButton.NextEnabledIndex(const AFromIndex, ADirection: Integer): Integer;
var
  LIndex: Integer;
begin
  LIndex := AFromIndex + ADirection;

  while IsValidIndex(LIndex) and not FItems[LIndex].Enabled do
  begin
    LIndex := LIndex + ADirection;
  end;

  // At the end of the row the focus stays where it is
  if IsValidIndex(LIndex) then
  begin
    Result := LIndex;
  end
  else if IsValidIndex(AFromIndex) then
  begin
    Result := AFromIndex;
  end
  else
  begin
    Result := -1;
  end;
end;

procedure TS4YSegmentedButton.NotifyLinks;
begin
  // The links learn that the position changed: they take it at once with Track, else when the control loses the focus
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

procedure TS4YSegmentedButton.Paint;
var
  LBounds: TRectF;
  LInnerRadius: Single;
  LRadius: Single;
  LRect: TRectF;
  LRects: TArray<TRectF>;
  LThumbRect: TRectF;

  function CornersOf(const ARect: TRectF): TCorners;
  begin
    // In sbvOutlined a fill rounds only the corners that touch the ends of the control
    Result := [];

    if ARect.Left <= LBounds.Left + 1 then
    begin
      Result := Result + [TCorner.TopLeft, TCorner.BottomLeft];
    end;

    if ARect.Right >= LBounds.Right - 1 then
    begin
      Result := Result + [TCorner.TopRight, TCorner.BottomRight];
    end;
  end;

  procedure FillSegment(const ARect: TRectF; const AColor: TAlphaColor);
  begin
    if TAlphaColorRec(AColor).A = 0 then
    begin
      Exit;
    end;

    Canvas.Fill.Kind := TBrushKind.Solid;
    Canvas.Fill.Color := AColor;

    if FVariant = sbvOutlined then
    begin
      Canvas.FillRect(ARect, LRadius, LRadius, CornersOf(ARect), AbsoluteOpacity);
    end
    else
    begin
      Canvas.FillRect(ARect, LInnerRadius, LInnerRadius, AllCorners, AbsoluteOpacity);
    end;
  end;

  function FillRectOf(const ARect: TRectF): TRectF;
  begin
    // In sbvTonal the fills stay inside the track, in sbvOutlined they reach the border
    if FVariant = sbvOutlined then
    begin
      Result := ARect;
    end
    else
    begin
      Result := ARect;
      Result.Inflate(-FStyleInset, -FStyleInset);
    end;
  end;

begin
  inherited;

  LBounds := LocalRect;
  LRadius := CornerRadius;
  LInnerRadius := Max(LRadius - FStyleInset, 0);
  LRects := SegmentRects;

  // The track: the gray background of sbvTonal; sbvOutlined has the separators between the segments
  if FVariant = sbvTonal then
  begin
    FillSegment(LBounds, FStyleTrackColor);
  end
  else
  begin
    Canvas.Stroke.Kind := TBrushKind.Solid;
    Canvas.Stroke.Color := FStyleBorderColor;
    Canvas.Stroke.Thickness := FStyleBorderThickness;

    for var I := 1 to Length(LRects) - 1 do
    begin
      Canvas.DrawLine(TPointF.Create(Round(LRects[I].Left) + FStyleBorderThickness / 2, LBounds.Top),
        TPointF.Create(Round(LRects[I].Left) + FStyleBorderThickness / 2, LBounds.Bottom), AbsoluteOpacity);
    end;
  end;

  // The chosen items: the thumb that slides in sbmSingle, the tint of each one in sbmMultiple
  if FSelectionMode = sbmMultiple then
  begin
    for var I := 0 to Length(LRects) - 1 do
    begin
      if FItems[I].Selected then
      begin
        FillSegment(FillRectOf(LRects[I]), FStyleTintColor);
      end;
    end;
  end
  else if FThumbPosition >= 0 then
  begin
    LThumbRect := FillRectOf(ThumbRect(LRects));

    if FVariant = sbvOutlined then
    begin
      FillSegment(LThumbRect, FStyleAccentColor);
    end
    else
    begin
      FillSegment(LThumbRect, FStyleThumbColor);

      if FStyleThumbStrokeColor <> TAlphaColors.Null then
      begin
        LThumbRect.Inflate(-0.5, -0.5);
        Canvas.Stroke.Kind := TBrushKind.Solid;
        Canvas.Stroke.Color := FStyleThumbStrokeColor;
        Canvas.Stroke.Thickness := 1;
        Canvas.DrawRect(LThumbRect, LInnerRadius, LInnerRadius, AllCorners, AbsoluteOpacity);
      end;
    end;
  end;

  // The light under the mouse, darker while the button is down; not on the item that the thumb covers
  for var I := 0 to Length(LRects) - 1 do
  begin
    if FItems[I].Enabled and ((I = FHoverIndex) or (I = FPressedIndex)) and
      ((FSelectionMode = sbmMultiple) or not FItems[I].Selected) then
    begin
      FillSegment(FillRectOf(LRects[I]), FStyleHoverColor);

      if (I = FHoverIndex) and (I = FPressedIndex) then
      begin
        FillSegment(FillRectOf(LRects[I]), FStyleHoverColor);
      end;
    end;
  end;

  if FVariant = sbvOutlined then
  begin
    LRect := LBounds;
    LRect.Inflate(-FStyleBorderThickness / 2, -FStyleBorderThickness / 2);
    Canvas.Stroke.Kind := TBrushKind.Solid;
    Canvas.Stroke.Color := FStyleBorderColor;
    Canvas.Stroke.Thickness := FStyleBorderThickness;
    Canvas.DrawRect(LRect, LRadius, LRadius, AllCorners, AbsoluteOpacity);
  end;

  for var I := 0 to Length(LRects) - 1 do
  begin
    DrawSegmentContent(I, LRects[I]);
  end;

  // The focus: a ring around the item that the keyboard moves
  if IsFocused and IsValidIndex(FFocusIndex) then
  begin
    LRect := LRects[FFocusIndex];
    LRect.Inflate(-FStyleFocusThickness / 2, -FStyleFocusThickness / 2);
    Canvas.Stroke.Kind := TBrushKind.Solid;
    Canvas.Stroke.Color := FStyleFocusColor;
    Canvas.Stroke.Thickness := FStyleFocusThickness;

    if FVariant = sbvOutlined then
    begin
      Canvas.DrawRect(LRect, LRadius, LRadius, CornersOf(LRects[FFocusIndex]), AbsoluteOpacity);
    end
    else
    begin
      Canvas.DrawRect(LRect, LRadius, LRadius, AllCorners, AbsoluteOpacity);
    end;
  end;
end;

function TS4YSegmentedButton.SegmentAt(const AX, AY: Single): Integer;
var
  LIndex: Integer;
  LRects: TArray<TRectF>;
begin
  Result := -1;

  if (AY < 0) or (AY > Height) then
  begin
    Exit;
  end;

  LRects := SegmentRects;
  LIndex := 0;

  while (Result < 0) and (LIndex < Length(LRects)) do
  begin
    if (AX >= LRects[LIndex].Left) and (AX < LRects[LIndex].Right) then
    begin
      Result := LIndex;
    end;

    Inc(LIndex);
  end;
end;

function TS4YSegmentedButton.SegmentRects: TArray<TRectF>;
var
  LExtra: Single;
  LLeft: Single;
  LSegmentWidth: Single;
  LTotal: Single;
begin
  SetLength(Result, FItems.Count);

  if FItems.Count = 0 then
  begin
    Exit;
  end;

  MeasureContent;
  LTotal := 0;

  for var I := 0 to FItems.Count - 1 do
  begin
    LTotal := LTotal + FContentWidths[I];
  end;

  LLeft := 0;
  LExtra := (Width - LTotal) / FItems.Count;

  for var I := 0 to FItems.Count - 1 do
  begin
    // sbwContent: the extra space divided equally, the missing space taken in proportion
    if (FSegmentWidth = sbwEqual) or (LTotal <= 0) then
    begin
      LSegmentWidth := Width / FItems.Count;
    end
    else if LExtra >= 0 then
    begin
      LSegmentWidth := FContentWidths[I] + LExtra;
    end
    else
    begin
      LSegmentWidth := FContentWidths[I] * Width / LTotal;
    end;

    Result[I] := TRectF.Create(LLeft, 0, LLeft + LSegmentWidth, Height);
    LLeft := LLeft + LSegmentWidth;
  end;
end;

function TS4YSegmentedButton.SelectedCount: Integer;
begin
  Result := 0;

  for var I := 0 to FItems.Count - 1 do
  begin
    if FItems[I].FSelected then
    begin
      Inc(Result);
    end;
  end;
end;

procedure TS4YSegmentedButton.SetAnimationDuration(const Value: Integer);
begin
  FAnimationDuration := Max(Value, 0);
end;

procedure TS4YSegmentedButton.SetAutoSize(const Value: Boolean);
begin
  if FAutoSize = Value then
  begin
    Exit;
  end;

  FAutoSize := Value;
  UpdateSize;
  Repaint;
end;

procedure TS4YSegmentedButton.SetData(const Value: TValue);
begin
  if Value.IsOrdinal then
  begin
    ItemIndex := Value.AsOrdinal;
  end
  else
  begin
    ItemIndex := -1;
  end;
end;

procedure TS4YSegmentedButton.SetImages(const Value: TCustomImageList);
begin
  FImageLink.Images := Value;
end;

procedure TS4YSegmentedButton.SetItemIndex(const Value: Integer);
begin
  // From the code: allowed also on a disabled item, and -1 leaves no item chosen
  ApplyItemIndex(Value, True);
end;

procedure TS4YSegmentedButton.SetItems(const Value: TS4YSegmentedButtonItems);
begin
  FItems.Assign(Value);
end;

procedure TS4YSegmentedButton.SetSegmentWidth(const Value: TS4YSegmentedButtonSegmentWidth);
begin
  if FSegmentWidth = Value then
  begin
    Exit;
  end;

  FSegmentWidth := Value;
  UpdateSize;
  Repaint;
end;

procedure TS4YSegmentedButton.SetSelected(Index: Integer; const Value: Boolean);
begin
  ApplySelected(Index, Value);
end;

procedure TS4YSegmentedButton.SetSelectionMode(const Value: TS4YSegmentedButtonSelectionMode);
begin
  if FSelectionMode = Value then
  begin
    Exit;
  end;

  FSelectionMode := Value;

  // Going to sbmSingle the first chosen item stays chosen
  if (Value = sbmSingle) and not (csLoading in ComponentState) and (SelectedCount > 1) then
  begin
    ApplyItemIndex(GetItemIndex, False);
  end;

  FThumbPosition := GetItemIndex;
  Repaint;
end;

procedure TS4YSegmentedButton.SetThumbPosition(const Value: Single);
begin
  FThumbPosition := Value;
  Repaint;
end;

procedure TS4YSegmentedButton.SetVariant(const Value: TS4YSegmentedButtonVariant);
begin
  if FVariant = Value then
  begin
    Exit;
  end;

  FVariant := Value;
  Repaint;
end;

function TS4YSegmentedButton.TextColor(const AIndex: Integer; const ACoverage: Single): TAlphaColor;
begin
  if not FItems[AIndex].Enabled then
  begin
    Result := FStyleDisabledTextColor;
  end
  else if FSelectionMode = sbmMultiple then
  begin
    if FItems[AIndex].Selected then
    begin
      Result := FStyleTintTextColor;
    end
    else
    begin
      Result := FStyleTextColor;
    end;
  end
  else if FVariant = sbvOutlined then
  begin
    // While the thumb slides the text takes the color of the part of the thumb that is under it
    Result := InterpolateColor(FStyleTextColor, FStyleAccentTextColor, ACoverage);
  end
  else
  begin
    Result := InterpolateColor(FStyleTextColor, FStyleSelectedTextColor, ACoverage);
  end;
end;

function TS4YSegmentedButton.TextWidth(const AText: string): Single;
begin
  FTextLayout.BeginUpdate;
  try
    FTextLayout.Font.Assign(FStyleFont);
    FTextLayout.WordWrap := False;
    FTextLayout.Trimming := TTextTrimming.None;
    FTextLayout.MaxSize := TTextLayout.MaxLayoutSize;
    FTextLayout.Text := AText;
  finally
    FTextLayout.EndUpdate;
  end;

  Result := FTextLayout.TextWidth;
end;

function TS4YSegmentedButton.ThumbCoverage(const AIndex: Integer): Single;
begin
  if (FSelectionMode <> sbmSingle) or (FThumbPosition < 0) then
  begin
    Result := 0;
  end
  else
  begin
    Result := EnsureRange(1 - Abs(FThumbPosition - AIndex), 0, 1);
  end;
end;

function TS4YSegmentedButton.ThumbRect(const ARects: TArray<TRectF>): TRectF;
var
  LFraction: Single;
  LIndex: Integer;
  LNext: TRectF;
begin
  LIndex := EnsureRange(Floor(FThumbPosition), 0, Length(ARects) - 1);
  LFraction := FThumbPosition - LIndex;
  Result := ARects[LIndex];

  // Between two items the thumb takes the place and the width in proportion
  if (LFraction > C_TOLERANCE) and (LIndex + 1 < Length(ARects)) then
  begin
    LNext := ARects[LIndex + 1];
    Result.Left := Result.Left + (LNext.Left - Result.Left) * LFraction;
    Result.Right := Result.Right + (LNext.Right - Result.Right) * LFraction;
  end;
end;

procedure TS4YSegmentedButton.UpdateHover(const AIndex: Integer);
var
  LIndex: Integer;
  LPreviousHint: string;
begin
  LIndex := AIndex;

  if IsValidIndex(LIndex) and not FItems[LIndex].Enabled then
  begin
    LIndex := -1;
  end;

  if LIndex = FHoverIndex then
  begin
    Exit;
  end;

  LPreviousHint := GetHintString;
  FHoverIndex := LIndex;

  if GetHintString <> LPreviousHint then
  begin
    FHintChanged := True;
  end;

  if IsValidIndex(LIndex) then
  begin
    Cursor := crHandPoint;
  end
  else
  begin
    Cursor := crDefault;
  end;

  Repaint;
end;

procedure TS4YSegmentedButton.UpdateSize;
begin
  if not FAutoSize or (csLoading in ComponentState) or (csDestroying in ComponentState) then
  begin
    Exit;
  end;

  // The Align decides which sides the control can set: the parent sets the others
  case Align of
    TAlignLayout.None:
      Size.Size := TSizeF.Create(NaturalWidth, FStyleHeight);
    TAlignLayout.Top, TAlignLayout.Bottom, TAlignLayout.MostTop, TAlignLayout.MostBottom:
      Height := FStyleHeight;
    TAlignLayout.Left, TAlignLayout.Right, TAlignLayout.MostLeft, TAlignLayout.MostRight:
      Width := NaturalWidth;
  end;
end;

initialization
  // The position of the chosen item is the one that the links take and give, as the ItemIndex of a list
  RegisterObservableMember(TArray<TClass>.Create(TS4YSegmentedButton), 'ItemIndex', C_FRAMEWORK_EXTENSION);

finalization
  UnRegisterObservableMember(TArray<TClass>.Create(TS4YSegmentedButton));

end.
