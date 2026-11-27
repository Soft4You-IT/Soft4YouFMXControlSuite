unit Soft4You.FMX.Controls.Card;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YCard - card with a header, a content area and a footer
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
  FMX.Objects,
  FMX.Types;

type
  TS4YCard = class;

  /// <summary>
  /// An item of the lists of controls of a <c>TS4YCard</c>: it names a control that the card places in a part (the start or the end of the header, the footer).
  /// </summary>
  TS4YCardControlItem = class(TCollectionItem)
  strict private
    FControl: TControl;

    procedure SetControl(const Value: TControl);
  public
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;
  published
    /// <summary>The control placed in the part. It becomes a child of the card, with <c>Align</c> None, and it is removed from the other parts. When the control is freed the item is removed.</summary>
    property Control: TControl read FControl write SetControl;
  end;

  /// <summary>
  /// The list of the controls of a part of a <c>TS4YCard</c>, in the order in which they are placed.
  /// </summary>
  TS4YCardControls = class(TOwnedCollection)
  strict private
    function GetCard: TS4YCard;
    function GetItem(Index: Integer): TS4YCardControlItem;
    procedure SetItem(Index: Integer; const Value: TS4YCardControlItem);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(const ACard: TS4YCard);

    /// <summary>Adds an item for the control, which the card places in the part.</summary>
    function Add(const AControl: TControl): TS4YCardControlItem;
    /// <summary>Removes the item of the control, if it has one.</summary>
    procedure Remove(const AControl: TControl);
    /// <summary>The position of the item of the control, or -1.</summary>
    function IndexOfControl(const AControl: TControl): Integer;

    property Card: TS4YCard read GetCard;
    property Items[Index: Integer]: TS4YCardControlItem read GetItem write SetItem; default;
  end;

  /// <summary>
  /// A card: a container with an optional header (title, subtitle and controls at its start and at its end), a content area, an optional footer and a shadow.
  /// </summary>
  /// <remarks>
  /// The controls put on the card go into the content area. <c>HeaderStartControls</c> (for example an avatar), <c>HeaderEndControls</c> (for example a menu button) and <c>FooterControls</c> name the controls that the card places in the header and in the footer: each part has its own area inside the card, which the card sets and hides with the part (the footer area with ShowFooter = False), so the controls of a hidden part do not stay on the content.
  /// The content area and the areas of the parts clip their controls: what goes beyond them is not drawn. The clip is rectangular, so it does not follow the rounded corners of the card.
  /// The header is shown when it has a title, a subtitle, a control or the menu button. The footer is shown when ShowFooter is True. The shadow is drawn by the style, from the elevation 0 (flat, only the border) to 3.
  /// With Clickable = True the card works as a button: it has the focus, a hover and a pressed state, and Enter or Space click it.
  /// The default style is <c>S4YCardStyle</c> and the parts that it can have are background, shadow1..shadow3, title, subtitle, headerseparator, footerseparator, menubutton (with menubuttonhover and menubuttonpressed inside), hover, pressed and focus.
  /// </remarks>
  TS4YCard = class(TStyledControl, IFreeNotification)
  public const
    C_DEFAULT_CONTROL_SPACING = 8;
    C_DEFAULT_ELEVATION = 1;
    C_MAX_ELEVATION = 3;
  strict private
    FBackground: TRectangle;
    FBackgroundColor: TAlphaColor;
    FBorderColor: TAlphaColor;
    FClickable: Boolean;
    FContent: TContent;
    FContentPadding: TBounds;
    FControlSpacing: Single;
    FCornerRadius: Single;
    FElevation: Integer;
    FFocusEffect: TControl;
    FFooterArea: TContent;
    FFooterControls: TS4YCardControls;
    FFooterPadding: TBounds;
    FFooterSeparator: TControl;
    FFreedControl: TControl;
    FHeaderEndArea: TContent;
    FHeaderEndControls: TS4YCardControls;
    FHeaderPadding: TBounds;
    FHeaderSeparator: TControl;
    FHeaderStartArea: TContent;
    FHeaderStartControls: TS4YCardControls;
    FHoverEffect: TControl;
    FIsDestroyingParts: Boolean;
    FIsHovering: Boolean;
    FIsRealigning: Boolean;
    FMenuButton: TControl;
    FMenuButtonHover: TControl;
    FMenuButtonPressed: TControl;
    FMenuButtonSize: TSizeF;
    FOnMenuButtonClick: TNotifyEvent;
    FPressedEffect: TControl;
    FShadows: array[1..C_MAX_ELEVATION] of TControl;
    FShowFooter: Boolean;
    FShowMenuButton: Boolean;
    FSubtitle: string;
    FSubtitleText: TText;
    FTitle: string;
    FTitleText: TText;

    function AreaOf(const AControls: TS4YCardControls): TContent;
    function ControlsHeight(const AControls: TS4YCardControls): Single;
    function ControlsWidth(const AControls: TS4YCardControls): Single;
    function HasHeader: Boolean;
    function IsContentPaddingStored: Boolean;
    function IsFooterPaddingStored: Boolean;
    function IsHeaderPaddingStored: Boolean;
    function IsPartArea(const AObject: TFmxObject): Boolean;
    function TextHeight(const AText: TText; const AString: string; const AWidth: Single): Single;
    procedure ApplyColors;
    procedure ApplyCornerRadius;
    procedure ApplyElevation;
    procedure LayoutParts;
    procedure MenuButtonClick(Sender: TObject);
    procedure MenuButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
    procedure MenuButtonMouseEnter(Sender: TObject);
    procedure MenuButtonMouseLeave(Sender: TObject);
    procedure MenuButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
    procedure PaddingChangedHandler(Sender: TObject);
    procedure PlaceControls(const AControls: TS4YCardControls; const AStartX, ACenterY: Single; const AFromEnd: Boolean);
    procedure SetBackgroundColor(const Value: TAlphaColor);
    procedure SetBorderColor(const Value: TAlphaColor);
    procedure SetClickable(const Value: Boolean);
    procedure SetContentPadding(const Value: TBounds);
    procedure SetControlSpacing(const Value: Single);
    procedure SetCornerRadius(const Value: Single);
    procedure SetElevation(const Value: Integer);
    procedure SetFooterControls(const Value: TS4YCardControls);
    procedure SetFooterPadding(const Value: TBounds);
    procedure SetHeaderEndControls(const Value: TS4YCardControls);
    procedure SetHeaderPadding(const Value: TBounds);
    procedure SetHeaderStartControls(const Value: TS4YCardControls);
    procedure SetShowFooter(const Value: Boolean);
    procedure SetShowMenuButton(const Value: Boolean);
    procedure SetSubtitle(const Value: string);
    procedure SetTitle(const Value: string);
    procedure UpdateMenuButtonEffects(const APressed: Boolean);
    procedure UpdateStateEffects;
    { IFreeNotification }
    procedure ControlFreed(AObject: TObject);
    procedure IFreeNotification.FreeNotification = ControlFreed;
  private
    // Called by the items of the lists of controls (a strict private member is not visible to them)
    procedure AcceptPartControl(const AItem: TS4YCardControlItem; const AControl: TControl);
    procedure PartsChanged;
    procedure ReleasePartControl(const AControl: TControl);
  protected
    /// <summary>Finds the parts of the style and applies the settings of the card to them.</summary>
    procedure ApplyStyle; override;
    /// <summary>Puts the objects that are added to the card into the content area, except the style and the content itself.</summary>
    procedure DoAddObject(const AObject: TFmxObject); override;
    /// <summary>Sets the focus effect when the card gets the focus.</summary>
    procedure DoEnter; override;
    /// <summary>Removes the focus effect.</summary>
    procedure DoExit; override;
    /// <summary>Shows the hover effect of a clickable card.</summary>
    procedure DoMouseEnter; override;
    /// <summary>Hides the hover effect.</summary>
    procedure DoMouseLeave; override;
    /// <summary>Places the title, the subtitle, the separators and the controls of the parts, and gives the content area the room that is left.</summary>
    procedure DoRealign; override;
    /// <summary>Releases the parts of the style.</summary>
    procedure FreeStyle; override;
    /// <summary>The default size of a new card: 320 x 160.</summary>
    function GetDefaultSize: TSizeF; override;
    /// <summary>Returns the style of the card: the one named by StyleLookup or, when it is empty or not found, the one named S4YCardStyle in the style book or in the active style; else the default style linked into the package.</summary>
    function GetStyleObject: TFmxObject; override;
    /// <summary>Enter and Space click a clickable card.</summary>
    procedure KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState); override;
    /// <summary>Gives the controls named in the parts their place.</summary>
    procedure Loaded; override;
    /// <summary>Shows the pressed effect of a clickable card.</summary>
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    /// <summary>Hides the pressed effect.</summary>
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
  public
    /// <summary>Creates the card with the default settings.</summary>
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    /// <summary>The point under the menu button, at its left edge, in screen coordinates: the place where to open a popup menu from OnMenuButtonClick. It is (0, 0) when the style has no menu button.</summary>
    function MenuButtonPopupPoint: TPointF;
  published
    property Align;
    property Anchors;
    /// <summary>Color of the background. Null, the default, is the color of the style.</summary>
    property BackgroundColor: TAlphaColor read FBackgroundColor write SetBackgroundColor default TAlphaColors.Null;
    /// <summary>Color of the border. Null, the default, is the color of the style.</summary>
    property BorderColor: TAlphaColor read FBorderColor write SetBorderColor default TAlphaColors.Null;
    /// <summary>True makes the card work as a button: it takes the focus, shows the hover (not on a phone) and the pressed state, and Enter or Space click it. The default is False.</summary>
    property Clickable: Boolean read FClickable write SetClickable default False;
    /// <summary>Space between the content area and the edges of the card, the header and the footer. The default is 16, 12, 16, 16.</summary>
    property ContentPadding: TBounds read FContentPadding write SetContentPadding stored IsContentPaddingStored;
    /// <summary>Space between the controls of a part. The default is 8.</summary>
    property ControlSpacing: Single read FControlSpacing write SetControlSpacing;
    /// <summary>Radius of the corners. A negative value, the default, is the radius of the style.</summary>
    property CornerRadius: Single read FCornerRadius write SetCornerRadius;
    /// <summary>Height of the shadow, from 0 (flat, only the border) to 3. The default is 1.</summary>
    property Elevation: Integer read FElevation write SetElevation default C_DEFAULT_ELEVATION;
    property Enabled;
    /// <summary>The controls placed in the footer, at its end, in this order. They need ShowFooter to be True.</summary>
    property FooterControls: TS4YCardControls read FFooterControls write SetFooterControls;
    /// <summary>Space around the footer. The default is 16, 12, 16, 12.</summary>
    property FooterPadding: TBounds read FFooterPadding write SetFooterPadding stored IsFooterPaddingStored;
    /// <summary>The controls placed at the end of the header, in this order, for example the button of a menu.</summary>
    property HeaderEndControls: TS4YCardControls read FHeaderEndControls write SetHeaderEndControls;
    /// <summary>Space around the header. The default is 16, 12, 16, 12.</summary>
    property HeaderPadding: TBounds read FHeaderPadding write SetHeaderPadding stored IsHeaderPaddingStored;
    /// <summary>The controls placed at the start of the header, in this order, for example an avatar.</summary>
    property HeaderStartControls: TS4YCardControls read FHeaderStartControls write SetHeaderStartControls;
    property Height;
    property HitTest;
    property Margins;
    property Opacity;
    property PopupMenu;
    property Position;
    property RotationAngle;
    property RotationCenter;
    property Scale;
    /// <summary>True shows the footer, an area under the content for the controls of FooterControls. The default is False.</summary>
    property ShowFooter: Boolean read FShowFooter write SetShowFooter default False;
    /// <summary>True shows the menu button, the three dots at the end of the header, which is drawn by the style. The default is False. Its click fires OnMenuButtonClick.</summary>
    property ShowMenuButton: Boolean read FShowMenuButton write SetShowMenuButton default False;
    property Size;
    property StyleLookup;
    /// <summary>Second line of the header, under the title.</summary>
    property Subtitle: string read FSubtitle write SetSubtitle;
    property TabOrder;
    property TabStop;
    /// <summary>First line of the header. The header is shown when it has a title, a subtitle or a control.</summary>
    property Title: string read FTitle write SetTitle;
    property Visible;
    property Width;

    property OnClick;
    property OnDblClick;
    /// <summary>Fires when the user clicks or taps the menu button. MenuButtonPopupPoint gives the place where to open a popup menu.</summary>
    property OnMenuButtonClick: TNotifyEvent read FOnMenuButtonClick write FOnMenuButtonClick;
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

  FMX.Graphics,
  FMX.Styles,
  FMX.TextLayout;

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
  C_DEFAULT_PADDING_HORIZONTAL = 16;
  C_DEFAULT_PADDING_VERTICAL = 12;
  C_DEFAULT_CONTENT_PADDING_BOTTOM = 16;
  C_MINIMUM_FOOTER_HEIGHT = 32;
  C_DEFAULT_FONT_SIZE = 14;
  C_TEXT_LINE_FACTOR = 1.4;
  C_TEXT_MAX_HEIGHT = 10000;
  C_TEXT_GAP = 2;
  C_STYLE_BACKGROUND = 'background';                 // Not localize
  C_STYLE_FOCUS = 'focus';                           // Not localize
  C_STYLE_FOOTER_SEPARATOR = 'footerseparator';      // Not localize
  C_STYLE_HEADER_SEPARATOR = 'headerseparator';      // Not localize
  C_STYLE_HOVER = 'hover';                           // Not localize
  C_STYLE_MENU_BUTTON = 'menubutton';                // Not localize
  C_STYLE_MENU_BUTTON_HOVER = 'menubuttonhover';     // Not localize
  C_STYLE_MENU_BUTTON_PRESSED = 'menubuttonpressed'; // Not localize
  C_STYLE_PRESSED = 'pressed';                       // Not localize
  C_STYLE_SHADOW = 'shadow';                         // Not localize
  C_STYLE_SUBTITLE = 'subtitle';                     // Not localize
  C_STYLE_TITLE = 'title';                           // Not localize
  C_HAS_HOVER = {$IF DEFINED(IOS) OR DEFINED(ANDROID)}False{$ELSE}True{$ENDIF};

type
  TContentClass = class of TContent;

  // The content area of the card: it tells the card when a control comes or goes, so that the card shows or hides
  // what depends on the content (the line under the header)
  TS4YCardContent = class(TContent)
  strict private
    FCard: TS4YCard;
  protected
    procedure DoAddObject(const AObject: TFmxObject); override;
    procedure DoRemoveObject(const AObject: TFmxObject); override;
  public
    property Card: TS4YCard read FCard write FCard;
  end;

{ TS4YCardContent }

function CreateArea(const ACard: TS4YCard; const AClass: TContentClass): TContent;
begin
  // As the content of a TExpander: it cannot be hit, it is not stored (its controls are the children of the card in
  // the form file) and it clips its controls
  Result := AClass.Create(ACard);
  Result.Stored := False;
  Result.Locked := True;
  Result.HitTest := False;
  Result.ClipChildren := True;
end;

procedure TS4YCardContent.DoAddObject(const AObject: TFmxObject);
begin
  inherited;

  if FCard <> nil then
  begin
    FCard.PartsChanged;
  end;
end;

procedure TS4YCardContent.DoRemoveObject(const AObject: TFmxObject);
begin
  inherited;

  if FCard <> nil then
  begin
    FCard.PartsChanged;
  end;
end;

{ TS4YCardControlItem }

procedure TS4YCardControlItem.Assign(Source: TPersistent);
begin
  if Source is TS4YCardControlItem then
  begin
    Control := TS4YCardControlItem(Source).Control;
  end
  else
  begin
    inherited Assign(Source);
  end;
end;

destructor TS4YCardControlItem.Destroy;
begin
  // The card forgets the control
  Control := nil;

  inherited;
end;

procedure TS4YCardControlItem.SetControl(const Value: TControl);
var
  LCard: TS4YCard;
  LPrevious: TControl;
begin
  if FControl = Value then
  begin
    Exit;
  end;

  LPrevious := FControl;
  FControl := Value;
  LCard := nil;

  if Collection <> nil then
  begin
    LCard := TS4YCardControls(Collection).Card;
  end;

  if LCard = nil then
  begin
    Exit;
  end;

  if LPrevious <> nil then
  begin
    LCard.ReleasePartControl(LPrevious);
  end;

  if FControl <> nil then
  begin
    LCard.AcceptPartControl(Self, FControl);
  end;

  LCard.PartsChanged;
end;

{ TS4YCardControls }

function TS4YCardControls.Add(const AControl: TControl): TS4YCardControlItem;
begin
  Result := TS4YCardControlItem(inherited Add);
  Result.Control := AControl;
end;

constructor TS4YCardControls.Create(const ACard: TS4YCard);
begin
  inherited Create(ACard, TS4YCardControlItem);
end;

function TS4YCardControls.GetCard: TS4YCard;
begin
  Result := TS4YCard(GetOwner);
end;

function TS4YCardControls.GetItem(Index: Integer): TS4YCardControlItem;
begin
  Result := TS4YCardControlItem(inherited GetItem(Index));
end;

function TS4YCardControls.IndexOfControl(const AControl: TControl): Integer;
var
  LIndex: Integer;
begin
  Result := -1;

  for LIndex := 0 to Count - 1 do
  begin
    if Items[LIndex].Control = AControl then
    begin
      Result := LIndex;
      Exit;
    end;
  end;
end;

procedure TS4YCardControls.Remove(const AControl: TControl);
var
  LIndex: Integer;
begin
  LIndex := IndexOfControl(AControl);

  if LIndex >= 0 then
  begin
    Delete(LIndex);
  end;
end;

procedure TS4YCardControls.SetItem(Index: Integer; const Value: TS4YCardControlItem);
begin
  inherited SetItem(Index, Value);
end;

procedure TS4YCardControls.Update(Item: TCollectionItem);
begin
  inherited;

  if Card <> nil then
  begin
    Card.PartsChanged;
  end;
end;

{ TS4YCard }

procedure TS4YCard.AcceptPartControl(const AItem: TS4YCardControlItem; const AControl: TControl);
var
  LArea: TContent;
  LControls: TS4YCardControls;
  LIndex: Integer;
begin
  if (AControl = Self) or (AControl = FContent) or IsPartArea(AControl) then
  begin
    AItem.Control := nil;
    Exit;
  end;

  // A control belongs to one part only: the other items that name it are removed
  for LControls in [FHeaderStartControls, FHeaderEndControls, FFooterControls] do
  begin
    for LIndex := LControls.Count - 1 downto 0 do
    begin
      if (LControls[LIndex] <> AItem) and (LControls[LIndex].Control = AControl) then
      begin
        LControls.Delete(LIndex);
      end;
    end;
  end;

  // The notification is added once only: the list of the control does not discard the duplicates
  AControl.RemoveFreeNotify(Self);
  AControl.AddFreeNotify(Self);

  if csLoading in ComponentState then
  begin
    Exit;
  end;

  // The control is a child of the area of its part
  LArea := AreaOf(TS4YCardControls(AItem.Collection));

  if (LArea <> nil) and (AControl.Parent <> LArea) then
  begin
    LArea.AddObject(AControl);
  end;

  AControl.Align := TAlignLayout.None;
end;

function TS4YCard.AreaOf(const AControls: TS4YCardControls): TContent;
begin
  Result := nil;

  if AControls = FHeaderStartControls then
  begin
    Result := FHeaderStartArea;
  end
  else if AControls = FHeaderEndControls then
  begin
    Result := FHeaderEndArea;
  end
  else if AControls = FFooterControls then
  begin
    Result := FFooterArea;
  end;
end;

procedure TS4YCard.ApplyColors;
begin
  if FBackground = nil then
  begin
    Exit;
  end;

  if FBackgroundColor <> TAlphaColors.Null then
  begin
    FBackground.Fill.Color := FBackgroundColor;
  end;

  if FBorderColor <> TAlphaColors.Null then
  begin
    FBackground.Stroke.Color := FBorderColor;
  end;
end;

procedure TS4YCard.ApplyCornerRadius;

  procedure SetRadius(const AObject: TFmxObject);
  begin
    if AObject is TRectangle then
    begin
      TRectangle(AObject).XRadius := FCornerRadius;
      TRectangle(AObject).YRadius := FCornerRadius;
    end;
  end;

var
  LChild: Integer;
  LIndex: Integer;
begin
  if FCornerRadius < 0 then
  begin
    Exit;
  end;

  SetRadius(FBackground);
  SetRadius(FHoverEffect);
  SetRadius(FPressedEffect);
  SetRadius(FFocusEffect);

  for LIndex := 1 to C_MAX_ELEVATION do
  begin
    if FShadows[LIndex] <> nil then
    begin
      for LChild := 0 to FShadows[LIndex].ChildrenCount - 1 do
      begin
        SetRadius(FShadows[LIndex].Children[LChild]);
      end;
    end;
  end;
end;

procedure TS4YCard.ApplyElevation;
var
  LIndex: Integer;
begin
  for LIndex := 1 to C_MAX_ELEVATION do
  begin
    if FShadows[LIndex] <> nil then
    begin
      FShadows[LIndex].Visible := LIndex = FElevation;
    end;
  end;
end;

procedure TS4YCard.ApplyStyle;
var
  LIndex: Integer;
begin
  inherited;

  FindStyleResource<TRectangle>(C_STYLE_BACKGROUND, FBackground);
  FindStyleResource<TText>(C_STYLE_TITLE, FTitleText);
  FindStyleResource<TText>(C_STYLE_SUBTITLE, FSubtitleText);
  FindStyleResource<TControl>(C_STYLE_HEADER_SEPARATOR, FHeaderSeparator);
  FindStyleResource<TControl>(C_STYLE_FOOTER_SEPARATOR, FFooterSeparator);
  FindStyleResource<TControl>(C_STYLE_HOVER, FHoverEffect);
  FindStyleResource<TControl>(C_STYLE_PRESSED, FPressedEffect);
  FindStyleResource<TControl>(C_STYLE_FOCUS, FFocusEffect);
  FindStyleResource<TControl>(C_STYLE_MENU_BUTTON, FMenuButton);
  FindStyleResource<TControl>(C_STYLE_MENU_BUTTON_HOVER, FMenuButtonHover);
  FindStyleResource<TControl>(C_STYLE_MENU_BUTTON_PRESSED, FMenuButtonPressed);

  if FMenuButton <> nil then
  begin
    // The size of the button in the style: the layout sets it again whether the button is shown or not
    FMenuButtonSize := TSizeF.Create(FMenuButton.Width, FMenuButton.Height);
    FMenuButton.HitTest := True;
    FMenuButton.OnClick := MenuButtonClick;
    FMenuButton.OnMouseDown := MenuButtonMouseDown;
    FMenuButton.OnMouseEnter := MenuButtonMouseEnter;
    FMenuButton.OnMouseLeave := MenuButtonMouseLeave;
    FMenuButton.OnMouseUp := MenuButtonMouseUp;
  end;

  for LIndex := 1 to C_MAX_ELEVATION do
  begin
    FindStyleResource<TControl>(C_STYLE_SHADOW + IntToStr(LIndex), FShadows[LIndex]);
  end;

  ApplyColors;
  ApplyCornerRadius;
  ApplyElevation;
  UpdateStateEffects;
  Realign;
end;

procedure TS4YCard.ControlFreed(AObject: TObject);
var
  LControls: TS4YCardControls;
begin
  if not (AObject is TControl) then
  begin
    Exit;
  end;

  // The control tells it is being freed: its items go, and the card does not touch it again
  FFreedControl := TControl(AObject);
  try
    for LControls in [FHeaderStartControls, FHeaderEndControls, FFooterControls] do
    begin
      LControls.Remove(FFreedControl);
    end;
  finally
    FFreedControl := nil;
  end;
end;

function TS4YCard.ControlsHeight(const AControls: TS4YCardControls): Single;
var
  LControl: TControl;
  LIndex: Integer;
begin
  Result := 0;

  for LIndex := 0 to AControls.Count - 1 do
  begin
    LControl := AControls[LIndex].Control;

    if (LControl <> nil) and LControl.Visible then
    begin
      Result := Max(Result, LControl.Height + LControl.Margins.Top + LControl.Margins.Bottom);
    end;
  end;
end;

function TS4YCard.ControlsWidth(const AControls: TS4YCardControls): Single;
var
  LControl: TControl;
  LCount: Integer;
  LIndex: Integer;
begin
  Result := 0;
  LCount := 0;

  for LIndex := 0 to AControls.Count - 1 do
  begin
    LControl := AControls[LIndex].Control;

    if (LControl <> nil) and LControl.Visible then
    begin
      Result := Result + LControl.Width + LControl.Margins.Left + LControl.Margins.Right;
      Inc(LCount);
    end;
  end;

  if LCount > 1 then
  begin
    Result := Result + (LCount - 1) * FControlSpacing;
  end;
end;

constructor TS4YCard.Create(AOwner: TComponent);
begin
  inherited;

  FBackgroundColor := TAlphaColors.Null;
  FBorderColor := TAlphaColors.Null;
  FControlSpacing := C_DEFAULT_CONTROL_SPACING;
  FCornerRadius := -1;
  FElevation := C_DEFAULT_ELEVATION;

  FHeaderPadding := TBounds.Create(TRectF.Create(C_DEFAULT_PADDING_HORIZONTAL, C_DEFAULT_PADDING_VERTICAL,
    C_DEFAULT_PADDING_HORIZONTAL, C_DEFAULT_PADDING_VERTICAL));
  FHeaderPadding.DefaultValue := FHeaderPadding.Rect;
  FHeaderPadding.OnChange := PaddingChangedHandler;

  FContentPadding := TBounds.Create(TRectF.Create(C_DEFAULT_PADDING_HORIZONTAL, C_DEFAULT_PADDING_VERTICAL,
    C_DEFAULT_PADDING_HORIZONTAL, C_DEFAULT_CONTENT_PADDING_BOTTOM));
  FContentPadding.DefaultValue := FContentPadding.Rect;
  FContentPadding.OnChange := PaddingChangedHandler;

  FFooterPadding := TBounds.Create(TRectF.Create(C_DEFAULT_PADDING_HORIZONTAL, C_DEFAULT_PADDING_VERTICAL,
    C_DEFAULT_PADDING_HORIZONTAL, C_DEFAULT_PADDING_VERTICAL));
  FFooterPadding.DefaultValue := FFooterPadding.Rect;
  FFooterPadding.OnChange := PaddingChangedHandler;

  FHeaderStartControls := TS4YCardControls.Create(Self);
  FHeaderEndControls := TS4YCardControls.Create(Self);
  FFooterControls := TS4YCardControls.Create(Self);

  // As the content of a TExpander: the controls put on the card are added to it, and it covers the card
  // The fields are set before the areas become children, so that DoAddObject knows them
  FContent := CreateArea(Self, TS4YCardContent);
  TS4YCardContent(FContent).Card := Self;
  FContent.Parent := Self;

  // The areas of the parts, over the content
  FHeaderStartArea := CreateArea(Self, TContent);
  FHeaderStartArea.Parent := Self;
  FHeaderEndArea := CreateArea(Self, TContent);
  FHeaderEndArea.Parent := Self;
  FFooterArea := CreateArea(Self, TContent);
  FFooterArea.Parent := Self;
end;

destructor TS4YCard.Destroy;
begin
  // The items release the controls while they are still alive
  FIsDestroyingParts := True;
  FreeAndNil(FHeaderStartControls);
  FreeAndNil(FHeaderEndControls);
  FreeAndNil(FFooterControls);
  FreeAndNil(FHeaderPadding);
  FreeAndNil(FContentPadding);
  FreeAndNil(FFooterPadding);

  inherited;
end;

procedure TS4YCard.DoAddObject(const AObject: TFmxObject);
begin
  if (FContent <> nil) and (AObject <> FContent) and not IsPartArea(AObject) and (AObject <> ResourceLink) then
  begin
    FContent.AddObject(AObject);
  end
  else
  begin
    inherited;
  end;
end;

procedure TS4YCard.DoEnter;
begin
  inherited;

  UpdateStateEffects;
end;

procedure TS4YCard.DoExit;
begin
  inherited;

  UpdateStateEffects;
end;

procedure TS4YCard.DoMouseEnter;
begin
  inherited;

  FIsHovering := True;
  UpdateStateEffects;
end;

procedure TS4YCard.DoMouseLeave;
begin
  inherited;

  FIsHovering := False;
  UpdateStateEffects;
end;

procedure TS4YCard.DoRealign;
begin
  if FIsRealigning or FIsDestroyingParts then
  begin
    Exit;
  end;

  FIsRealigning := True;
  try
    inherited;

    if not (csLoading in ComponentState) then
    begin
      LayoutParts;
    end;
  finally
    FIsRealigning := False;
  end;
end;

procedure TS4YCard.FreeStyle;
var
  LIndex: Integer;
begin
  FBackground := nil;
  FFocusEffect := nil;
  FFooterSeparator := nil;
  FHeaderSeparator := nil;
  FHoverEffect := nil;
  FMenuButton := nil;
  FMenuButtonHover := nil;
  FMenuButtonPressed := nil;
  FPressedEffect := nil;
  FSubtitleText := nil;
  FTitleText := nil;

  for LIndex := 1 to C_MAX_ELEVATION do
  begin
    FShadows[LIndex] := nil;
  end;

  inherited;
end;

function TS4YCard.GetDefaultSize: TSizeF;
begin
  Result := TSizeF.Create(320, 160);
end;

function TS4YCard.GetStyleObject: TFmxObject;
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

function TS4YCard.HasHeader: Boolean;
begin
  Result := (FTitle <> '') or (FSubtitle <> '') or (FHeaderStartControls.Count > 0) or (FHeaderEndControls.Count > 0) or
    FShowMenuButton;
end;

function TS4YCard.IsContentPaddingStored: Boolean;
begin
  Result := not (FContentPadding.Rect = FContentPadding.DefaultValue);
end;

function TS4YCard.IsFooterPaddingStored: Boolean;
begin
  Result := not (FFooterPadding.Rect = FFooterPadding.DefaultValue);
end;

function TS4YCard.IsHeaderPaddingStored: Boolean;
begin
  Result := not (FHeaderPadding.Rect = FHeaderPadding.DefaultValue);
end;

function TS4YCard.IsPartArea(const AObject: TFmxObject): Boolean;
begin
  Result := (AObject <> nil) and ((AObject = FHeaderStartArea) or (AObject = FHeaderEndArea) or (AObject = FFooterArea));
end;

procedure TS4YCard.KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState);
begin
  if FClickable and ((Key = vkReturn) or (KeyChar = ' ')) then
  begin
    Click;
    Key := 0;
    KeyChar := #0;
  end
  else
  begin
    inherited;
  end;
end;

procedure TS4YCard.LayoutParts;
var
  LCenterY: Single;
  LContentHeight: Single;
  LEndRight: Single;
  LEndWidth: Single;
  LFooterContentHeight: Single;
  LFooterHeight: Single;
  LHasHeader: Boolean;
  LHeaderHeight: Single;
  LMenuHeight: Single;
  LMenuWidth: Single;
  LStartWidth: Single;
  LSubtitleHeight: Single;
  LTextHeight: Single;
  LTextLeft: Single;
  LTextRight: Single;
  LTextTop: Single;
  LTitleHeight: Single;
begin
  LHasHeader := HasHeader;
  LStartWidth := ControlsWidth(FHeaderStartControls);
  LEndWidth := ControlsWidth(FHeaderEndControls);

  // The menu button is at the end of the header, and the end controls are on its left
  LMenuWidth := 0;
  LMenuHeight := 0;

  if FShowMenuButton and (FMenuButton <> nil) then
  begin
    LMenuWidth := FMenuButtonSize.Width;
    LMenuHeight := FMenuButtonSize.Height;
  end;

  LEndRight := Width - FHeaderPadding.Right - LMenuWidth;

  if (LMenuWidth > 0) and (LEndWidth > 0) then
  begin
    LEndRight := LEndRight - FControlSpacing;
  end;

  // The room of the texts, between the controls of the header: the height of a text depends on it when it wraps
  LTextLeft := FHeaderPadding.Left + LStartWidth;

  if LStartWidth > 0 then
  begin
    LTextLeft := LTextLeft + FControlSpacing;
  end;

  LTextRight := LEndRight - LEndWidth;

  if (LEndWidth > 0) or (LMenuWidth > 0) then
  begin
    LTextRight := LTextRight - FControlSpacing;
  end;

  LTitleHeight := 0;
  LSubtitleHeight := 0;

  if FTitle <> '' then
  begin
    LTitleHeight := TextHeight(FTitleText, FTitle, Max(0, LTextRight - LTextLeft));
  end;

  if FSubtitle <> '' then
  begin
    LSubtitleHeight := TextHeight(FSubtitleText, FSubtitle, Max(0, LTextRight - LTextLeft));
  end;

  LTextHeight := LTitleHeight + LSubtitleHeight;

  if (LTitleHeight > 0) and (LSubtitleHeight > 0) then
  begin
    LTextHeight := LTextHeight + C_TEXT_GAP;
  end;

  LContentHeight := Max(Max(LTextHeight, LMenuHeight),
    Max(ControlsHeight(FHeaderStartControls), ControlsHeight(FHeaderEndControls)));
  LHeaderHeight := 0;

  if LHasHeader then
  begin
    LHeaderHeight := FHeaderPadding.Top + LContentHeight + FHeaderPadding.Bottom;
  end;

  LFooterContentHeight := 0;
  LFooterHeight := 0;

  if FShowFooter then
  begin
    LFooterContentHeight := Max(ControlsHeight(FFooterControls), C_MINIMUM_FOOTER_HEIGHT);
    LFooterHeight := FFooterPadding.Top + LFooterContentHeight + FFooterPadding.Bottom;
  end;

  // The content covers the card; its padding leaves the room to the header and to the footer
  FContent.SetBounds(0, 0, Width, Height);
  FContent.Padding.Rect := TRectF.Create(FContentPadding.Left, LHeaderHeight + FContentPadding.Top,
    FContentPadding.Right, LFooterHeight + FContentPadding.Bottom);

  // Header: the areas of its controls, which are shown with it
  FHeaderStartArea.Visible := LHasHeader;
  FHeaderStartArea.SetBounds(FHeaderPadding.Left, FHeaderPadding.Top, LStartWidth, LContentHeight);
  FHeaderEndArea.Visible := LHasHeader;
  FHeaderEndArea.SetBounds(LEndRight - LEndWidth, FHeaderPadding.Top, LEndWidth, LContentHeight);

  if FMenuButton <> nil then
  begin
    FMenuButton.Visible := FShowMenuButton;
    FMenuButton.SetBounds(Width - FHeaderPadding.Right - FMenuButtonSize.Width,
      FHeaderPadding.Top + (LContentHeight - FMenuButtonSize.Height) / 2, FMenuButtonSize.Width,
      FMenuButtonSize.Height);
  end;

  LCenterY := LContentHeight / 2;
  PlaceControls(FHeaderStartControls, 0, LCenterY, False);
  PlaceControls(FHeaderEndControls, LEndWidth, LCenterY, True);

  LTextTop := FHeaderPadding.Top + (LContentHeight - LTextHeight) / 2;

  if FTitleText <> nil then
  begin
    FTitleText.Text := FTitle;
    FTitleText.Visible := FTitle <> '';
    FTitleText.SetBounds(LTextLeft, LTextTop, Max(0, LTextRight - LTextLeft), LTitleHeight);
  end;

  if FSubtitleText <> nil then
  begin
    FSubtitleText.Text := FSubtitle;
    FSubtitleText.Visible := FSubtitle <> '';

    if LTitleHeight > 0 then
    begin
      LTextTop := LTextTop + LTitleHeight + C_TEXT_GAP;
    end;

    FSubtitleText.SetBounds(LTextLeft, LTextTop, Max(0, LTextRight - LTextLeft), LSubtitleHeight);
  end;

  // The line under the header separates it from the content: without content it would lead nowhere
  if FHeaderSeparator <> nil then
  begin
    FHeaderSeparator.Visible := LHasHeader and (FContent.ChildrenCount > 0);
    FHeaderSeparator.SetBounds(0, LHeaderHeight - 1, Width, 1);
  end;

  // Footer
  if FFooterSeparator <> nil then
  begin
    FFooterSeparator.Visible := FShowFooter;
    FFooterSeparator.SetBounds(0, Height - LFooterHeight, Width, 1);
  end;

  // The area of the footer controls is hidden with the footer
  FFooterArea.Visible := FShowFooter;
  FFooterArea.SetBounds(FFooterPadding.Left, Height - LFooterHeight + FFooterPadding.Top,
    Max(0, Width - FFooterPadding.Left - FFooterPadding.Right), LFooterContentHeight);

  if FShowFooter then
  begin
    PlaceControls(FFooterControls, FFooterArea.Width, LFooterContentHeight / 2, True);
  end;
end;

procedure TS4YCard.Loaded;
var
  LArea: TContent;
  LControl: TControl;
  LControls: TS4YCardControls;
  LIndex: Integer;
begin
  inherited;

  // The form file keeps the controls of the parts as children of the card: they are in the content
  // after the loading, and go to the area of their part
  for LControls in [FHeaderStartControls, FHeaderEndControls, FFooterControls] do
  begin
    LArea := AreaOf(LControls);

    for LIndex := 0 to LControls.Count - 1 do
    begin
      LControl := LControls[LIndex].Control;

      if LControl <> nil then
      begin
        LControl.Align := TAlignLayout.None;

        if LControl.Parent <> LArea then
        begin
          LArea.AddObject(LControl);
        end;
      end;
    end;
  end;

  Realign;
end;

procedure TS4YCard.MenuButtonClick(Sender: TObject);
begin
  if Assigned(FOnMenuButtonClick) then
  begin
    FOnMenuButtonClick(Self);
  end;
end;

procedure TS4YCard.MenuButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  UpdateMenuButtonEffects(True);
end;

procedure TS4YCard.MenuButtonMouseEnter(Sender: TObject);
begin
  UpdateMenuButtonEffects(False);
end;

procedure TS4YCard.MenuButtonMouseLeave(Sender: TObject);
begin
  UpdateMenuButtonEffects(False);
end;

procedure TS4YCard.MenuButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  UpdateMenuButtonEffects(False);
end;

function TS4YCard.MenuButtonPopupPoint: TPointF;
begin
  Result := TPointF.Zero;

  if FMenuButton <> nil then
  begin
    Result := FMenuButton.LocalToScreen(TPointF.Create(0, FMenuButton.Height));
  end;
end;

procedure TS4YCard.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  inherited;

  UpdateStateEffects;
end;

procedure TS4YCard.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  inherited;

  UpdateStateEffects;
end;

procedure TS4YCard.PaddingChangedHandler(Sender: TObject);
begin
  PartsChanged;
end;

procedure TS4YCard.PartsChanged;
begin
  if not FIsDestroyingParts and not (csDestroying in ComponentState) and not (csLoading in ComponentState) then
  begin
    Realign;
  end;
end;

procedure TS4YCard.PlaceControls(const AControls: TS4YCardControls; const AStartX, ACenterY: Single;
  const AFromEnd: Boolean);
var
  LControl: TControl;
  LIndex: Integer;
  LX: Single;
begin
  LX := AStartX;

  if AFromEnd then
  begin
    LX := AStartX - ControlsWidth(AControls);
  end;

  for LIndex := 0 to AControls.Count - 1 do
  begin
    LControl := AControls[LIndex].Control;

    if (LControl <> nil) and LControl.Visible then
    begin
      LControl.SetBounds(LX + LControl.Margins.Left, ACenterY - LControl.Height / 2, LControl.Width, LControl.Height);
      LX := LX + LControl.Width + LControl.Margins.Left + LControl.Margins.Right + FControlSpacing;
    end;
  end;
end;

procedure TS4YCard.ReleasePartControl(const AControl: TControl);
var
  LPosition: TPointF;
begin
  // A control that is being freed is not touched
  if AControl <> FFreedControl then
  begin
    AControl.RemoveFreeNotify(Self);

    // A control that leaves its part goes back to the content, where it is
    if not FIsDestroyingParts and not (csDestroying in ComponentState) and IsPartArea(AControl.Parent) then
    begin
      LPosition := AControl.Position.Point + TControl(AControl.Parent).Position.Point;
      FContent.AddObject(AControl);
      AControl.Position.Point := LPosition;
    end;
  end;
end;

procedure TS4YCard.SetBackgroundColor(const Value: TAlphaColor);
begin
  if FBackgroundColor = Value then
  begin
    Exit;
  end;

  FBackgroundColor := Value;

  // Null gives back the color of the style, which the style applies
  if Value = TAlphaColors.Null then
  begin
    DoStyleChanged;
    ApplyStyleLookup;
  end
  else
  begin
    ApplyColors;
  end;
end;

procedure TS4YCard.SetBorderColor(const Value: TAlphaColor);
begin
  if FBorderColor = Value then
  begin
    Exit;
  end;

  FBorderColor := Value;

  if Value = TAlphaColors.Null then
  begin
    DoStyleChanged;
    ApplyStyleLookup;
  end
  else
  begin
    ApplyColors;
  end;
end;

procedure TS4YCard.SetClickable(const Value: Boolean);
begin
  if FClickable = Value then
  begin
    Exit;
  end;

  FClickable := Value;
  CanFocus := Value;

  if Value then
  begin
    Cursor := crHandPoint;
  end
  else
  begin
    Cursor := crDefault;
  end;

  UpdateStateEffects;
end;

procedure TS4YCard.SetContentPadding(const Value: TBounds);
begin
  FContentPadding.Assign(Value);
end;

procedure TS4YCard.SetControlSpacing(const Value: Single);
begin
  if FControlSpacing = Value then
  begin
    Exit;
  end;

  FControlSpacing := Value;
  PartsChanged;
end;

procedure TS4YCard.SetCornerRadius(const Value: Single);
begin
  if FCornerRadius = Value then
  begin
    Exit;
  end;

  FCornerRadius := Value;

  // A negative radius gives back the one of the style, which the style applies
  if Value < 0 then
  begin
    DoStyleChanged;
    ApplyStyleLookup;
  end
  else
  begin
    ApplyCornerRadius;
  end;
end;

procedure TS4YCard.SetElevation(const Value: Integer);
var
  LElevation: Integer;
begin
  LElevation := EnsureRange(Value, 0, C_MAX_ELEVATION);

  if FElevation = LElevation then
  begin
    Exit;
  end;

  FElevation := LElevation;
  ApplyElevation;
end;

procedure TS4YCard.SetFooterControls(const Value: TS4YCardControls);
begin
  FFooterControls.Assign(Value);
end;

procedure TS4YCard.SetFooterPadding(const Value: TBounds);
begin
  FFooterPadding.Assign(Value);
end;

procedure TS4YCard.SetHeaderEndControls(const Value: TS4YCardControls);
begin
  FHeaderEndControls.Assign(Value);
end;

procedure TS4YCard.SetHeaderPadding(const Value: TBounds);
begin
  FHeaderPadding.Assign(Value);
end;

procedure TS4YCard.SetHeaderStartControls(const Value: TS4YCardControls);
begin
  FHeaderStartControls.Assign(Value);
end;

procedure TS4YCard.SetShowFooter(const Value: Boolean);
begin
  if FShowFooter = Value then
  begin
    Exit;
  end;

  FShowFooter := Value;
  PartsChanged;
end;

procedure TS4YCard.SetShowMenuButton(const Value: Boolean);
begin
  if FShowMenuButton = Value then
  begin
    Exit;
  end;

  FShowMenuButton := Value;
  PartsChanged;
end;

procedure TS4YCard.SetSubtitle(const Value: string);
begin
  if FSubtitle = Value then
  begin
    Exit;
  end;

  FSubtitle := Value;
  PartsChanged;
end;

procedure TS4YCard.SetTitle(const Value: string);
begin
  if FTitle = Value then
  begin
    Exit;
  end;

  FTitle := Value;
  PartsChanged;
end;

function TS4YCard.TextHeight(const AText: TText; const AString: string; const AWidth: Single): Single;
var
  LLayout: TTextLayout;
begin
  // Without the text of the style there is nothing to measure: a line of the default font size
  if AText = nil then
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
      LLayout.Font.Assign(AText.Font);
      LLayout.WordWrap := AText.WordWrap;
      LLayout.Trimming := AText.Trimming;
      LLayout.MaxSize := TPointF.Create(AWidth, C_TEXT_MAX_HEIGHT);
    finally
      LLayout.EndUpdate;
    end;

    Result := Ceil(LLayout.TextHeight);
  finally
    LLayout.Free;
  end;
end;

procedure TS4YCard.UpdateMenuButtonEffects(const APressed: Boolean);
begin
  if FMenuButton = nil then
  begin
    Exit;
  end;

  // The hover is not shown on a phone, where the finger does not hover
  if FMenuButtonHover <> nil then
  begin
    FMenuButtonHover.Visible := C_HAS_HOVER and FMenuButton.IsMouseOver and not APressed;
  end;

  if FMenuButtonPressed <> nil then
  begin
    FMenuButtonPressed.Visible := APressed;
  end;
end;

procedure TS4YCard.UpdateStateEffects;
begin
  if FHoverEffect <> nil then
  begin
    FHoverEffect.Visible := FClickable and C_HAS_HOVER and FIsHovering and not Pressed;
  end;

  if FPressedEffect <> nil then
  begin
    FPressedEffect.Visible := FClickable and Pressed;
  end;

  if FFocusEffect <> nil then
  begin
    FFocusEffect.Visible := FClickable and IsFocused;
  end;
end;

end.
