unit Soft4You.FMX.Controls.Popover.View;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  The view of the popover: a box with an arrow, a header and an area for the content
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.Types,

  FMX.Controls,
  FMX.Layouts,
  FMX.Objects,
  FMX.Types,

  Soft4You.FMX.Controls.Tooltip.Types;

type
  /// <summary>
  /// The view of a popover: a box with an arrow, an optional header (a title and a close button) and an area where the content of the popover is shown, drawn by the style <c>S4YPopoverStyle</c>.
  /// </summary>
  /// <remarks>
  /// The view is internal: the popover creates it. The parts of the style are background (a <c>TCalloutRectangle</c>: it draws the box and the arrow, its padding is the space around the content), header (its height is the one of the header), title, closebutton (with closeicon inside) and separator (the line under the header).
  /// </remarks>
  TS4YPopoverView = class(TStyledControl)
  strict private
    FArrowLength: Single;
    FArrowWidth: Single;
    FBackground: TCalloutRectangle;
    FBodySize: TSizeF;
    FCloseButton: TControl;
    FCloseIcon: TPath;
    FContentHost: TLayout;
    FContentSize: TSizeF;
    FHeader: TControl;
    FHeaderHeight: Single;
    FHeaderVisible: Boolean;
    FOnCloseClick: TNotifyEvent;
    FSeparator: TControl;
    FShowArrow: Boolean;
    FTitle: string;
    FTitlePart: TText;

    function ActualArrowLength: Single;
    procedure CloseButtonClick(Sender: TObject);
    function ContentPadding: TRectF;
    function TextWidth(const APart: TText; const AString: string): Single;
  protected
    procedure ApplyStyle; override;
    procedure FreeStyle; override;
    function GetDefaultStyleLookupName: string; override;
    function GetStyleObject: TFmxObject; override;
  public
    constructor Create(AOwner: TComponent); override;

    /// <summary>How far from the corners of the box the point of the arrow stays: the rounded corner plus half the base of the arrow.</summary>
    function ArrowInset: Single;
    /// <summary>Puts the view with its top left corner at <c>ATopLeft</c>, on the side <c>ASide</c> of the control that it points to, with the point of the arrow at <c>AArrowOffset</c> from the start of the edge that has the arrow, and arranges the parts.</summary>
    procedure Place(const ASide: TS4YTooltipPlacement; const AArrowOffset: Single; const ATopLeft: TPointF);
    /// <summary>Sets the header (a title and a close button; with neither, there is no header), the size of the content and the arrow, and measures the box.</summary>
    procedure Setup(const ATitle: string; const AShowCloseButton: Boolean; const AContentSize: TSizeF;
      const AShowArrow: Boolean);
    /// <summary>The size of the view with the arrow on the side of the box that faces the control, when the view is on the side <c>ASide</c> of it.</summary>
    function SizeFor(const ASide: TS4YTooltipPlacement): TSizeF;

    /// <summary>The area where the content is shown: the content is a child of it.</summary>
    property ContentHost: TLayout read FContentHost;
    /// <summary>The user clicked the close button.</summary>
    property OnCloseClick: TNotifyEvent read FOnCloseClick write FOnCloseClick;
  end;

implementation

uses
  System.Math,
  System.SysUtils,
  System.UITypes,

  FMX.Graphics,
  FMX.Styles,
  FMX.TextLayout;

{$IF DEFINED(IOS)}
{$R Soft4You.FMX.Controls.Popover.ios.res}
{$ELSEIF DEFINED(MACOS)}
{$R Soft4You.FMX.Controls.Popover.mac.res}
{$ELSEIF DEFINED(ANDROID)}
{$R Soft4You.FMX.Controls.Popover.android.res}
{$ELSEIF DEFINED(MSWINDOWS)}
{$R Soft4You.FMX.Controls.Popover.win.res}
{$ENDIF}

const
  C_CLOSE_ICON_PATH = 'M19,6.41L17.59,5 12,10.59 6.41,5 5,6.41 10.59,12 5,17.59 6.41,19 12,13.41 17.59,19 19,17.59 13.41,12z';
  C_DEFAULT_ARROW_LENGTH = 8;
  C_DEFAULT_ARROW_WIDTH = 16;
  C_DEFAULT_CLOSE_SIZE = 28;
  C_DEFAULT_HEADER_HEIGHT = 40;
  C_DEFAULT_PADDING = 12;
  C_MAXIMUM_TEXT_WIDTH = 10000;
  C_STYLE_BACKGROUND = 'background';                 // Not localize
  C_STYLE_CLOSE_BUTTON = 'closebutton';              // Not localize
  C_STYLE_CLOSE_ICON = 'closeicon';                  // Not localize
  C_STYLE_HEADER = 'header';                         // Not localize
  C_STYLE_NAME = 'S4YPopoverStyle';                  // Not localize
  C_STYLE_SEPARATOR = 'separator';                   // Not localize
  C_STYLE_TITLE = 'title';                           // Not localize
  C_TITLE_GAP = 8;

{ TS4YPopoverView }

function TS4YPopoverView.ActualArrowLength: Single;
begin
  if FShowArrow then
  begin
    Result := FArrowLength;
  end
  else
  begin
    Result := 0;
  end;
end;

function TS4YPopoverView.ArrowInset: Single;
begin
  Result := FArrowWidth / 2;

  if FBackground <> nil then
  begin
    Result := Result + Max(FBackground.XRadius, FBackground.YRadius);
  end;
end;

procedure TS4YPopoverView.ApplyStyle;
begin
  inherited;

  FindStyleResource<TCalloutRectangle>(C_STYLE_BACKGROUND, FBackground);
  FindStyleResource<TControl>(C_STYLE_HEADER, FHeader);
  FindStyleResource<TText>(C_STYLE_TITLE, FTitlePart);
  FindStyleResource<TControl>(C_STYLE_CLOSE_BUTTON, FCloseButton);
  FindStyleResource<TPath>(C_STYLE_CLOSE_ICON, FCloseIcon);
  FindStyleResource<TControl>(C_STYLE_SEPARATOR, FSeparator);

  FArrowLength := C_DEFAULT_ARROW_LENGTH;
  FArrowWidth := C_DEFAULT_ARROW_WIDTH;
  FHeaderHeight := C_DEFAULT_HEADER_HEIGHT;

  // The size of the arrow is the one that the style gives to the callout, the height of the header the one of its part
  if FBackground <> nil then
  begin
    FArrowLength := FBackground.CalloutLength;
    FArrowWidth := FBackground.CalloutWidth;
  end;

  if FHeader <> nil then
  begin
    FHeader.HitTest := False;
    FHeaderHeight := FHeader.Height;
  end;

  if FTitlePart <> nil then
  begin
    FTitlePart.HitTest := False;
  end;

  if FCloseButton <> nil then
  begin
    FCloseButton.HitTest := True;
    FCloseButton.OnClick := CloseButtonClick;
  end;

  // The cross of the unit when the style has no data for it
  if (FCloseIcon <> nil) and (FCloseIcon.Data.Count = 0) then
  begin
    FCloseIcon.Data.Data := C_CLOSE_ICON_PATH;
  end;
end;

procedure TS4YPopoverView.CloseButtonClick(Sender: TObject);
begin
  if Assigned(FOnCloseClick) then
  begin
    FOnCloseClick(Self);
  end;
end;

function TS4YPopoverView.ContentPadding: TRectF;
begin
  if FBackground <> nil then
  begin
    Result := FBackground.Padding.Rect;
  end
  else
  begin
    Result := TRectF.Create(C_DEFAULT_PADDING, C_DEFAULT_PADDING, C_DEFAULT_PADDING, C_DEFAULT_PADDING);
  end;
end;

constructor TS4YPopoverView.Create(AOwner: TComponent);
begin
  inherited;

  FArrowLength := C_DEFAULT_ARROW_LENGTH;
  FArrowWidth := C_DEFAULT_ARROW_WIDTH;
  FHeaderHeight := C_DEFAULT_HEADER_HEIGHT;
  FShowArrow := True;
  HitTest := True;
  Visible := False;

  // Over the parts of the style; the controls of the content are inside it, and it does not take the mouse itself
  FContentHost := TLayout.Create(Self);
  FContentHost.Stored := False;
  FContentHost.HitTest := False;
  FContentHost.Parent := Self;
end;

procedure TS4YPopoverView.FreeStyle;
begin
  FBackground := nil;
  FCloseButton := nil;
  FCloseIcon := nil;
  FHeader := nil;
  FSeparator := nil;
  FTitlePart := nil;

  inherited;
end;

function TS4YPopoverView.GetDefaultStyleLookupName: string;
begin
  Result := C_STYLE_NAME;
end;

function TS4YPopoverView.GetStyleObject: TFmxObject;
begin
  // The style named by StyleLookup or, when it is empty, S4YPopoverStyle, in the style book or in the
  // active style; else the default style linked into the package.
  Result := LookupStyleObject(Self, GetStyleContext, Scene, StyleLookup, GetDefaultStyleLookupName, '', True);

  if not Assigned(Result) then
  begin
    Result := TStyleStreaming.LoadFromResource(HInstance, GetDefaultStyleLookupName, RT_RCDATA);
  end;
end;

procedure TS4YPopoverView.Place(const ASide: TS4YTooltipPlacement; const AArrowOffset: Single;
  const ATopLeft: TPointF);
var
  LArrow: Single;
  LBodyLeft: Single;
  LBodyTop: Single;
  LCloseHeight: Single;
  LCloseWidth: Single;
  LHeaderHeight: Single;
  LPadding: TRectF;
  LSeparatorHeight: Single;
  LSize: TSizeF;
begin
  LSize := SizeFor(ASide);
  LArrow := ActualArrowLength;
  LPadding := ContentPadding;
  SetBounds(ATopLeft.X, ATopLeft.Y, LSize.Width, LSize.Height);

  // The arrow is on the side of the box that faces the control: a view below it has the arrow on the top, and the
  // box starts after it
  LBodyLeft := 0;
  LBodyTop := 0;

  if FBackground <> nil then
  begin
    FBackground.SetBounds(0, 0, LSize.Width, LSize.Height);
    FBackground.CalloutLength := LArrow;
    FBackground.CalloutWidth := FArrowWidth;
    FBackground.CalloutOffset := Max(AArrowOffset - FArrowWidth / 2, 0.5);

    case ASide of
      tplTop:
        FBackground.CalloutPosition := TCalloutPosition.Bottom;
      tplLeft:
        FBackground.CalloutPosition := TCalloutPosition.Right;
      tplRight:
        FBackground.CalloutPosition := TCalloutPosition.Left;
    else
      FBackground.CalloutPosition := TCalloutPosition.Top;
    end;
  end;

  if ASide = tplRight then
  begin
    LBodyLeft := LArrow;
  end
  else if not (ASide in [tplTop, tplLeft]) then
  begin
    LBodyTop := LArrow;
  end;

  LHeaderHeight := 0;

  if FHeaderVisible then
  begin
    LHeaderHeight := FHeaderHeight;
  end;

  if FHeader <> nil then
  begin
    FHeader.Visible := FHeaderVisible;
    FHeader.SetBounds(LBodyLeft, LBodyTop, FBodySize.Width, LHeaderHeight);
  end;

  LCloseWidth := C_DEFAULT_CLOSE_SIZE;
  LCloseHeight := C_DEFAULT_CLOSE_SIZE;

  if FCloseButton <> nil then
  begin
    LCloseWidth := FCloseButton.Width;
    LCloseHeight := FCloseButton.Height;
  end;

  if FTitlePart <> nil then
  begin
    FTitlePart.Text := FTitle;
    FTitlePart.Visible := FHeaderVisible and (FTitle <> '');
    FTitlePart.SetBounds(LBodyLeft + LPadding.Left, LBodyTop, Max(FBodySize.Width - LPadding.Left - LPadding.Right -
      LCloseWidth - C_TITLE_GAP, 1), LHeaderHeight);
  end;

  if FCloseButton <> nil then
  begin
    FCloseButton.SetBounds(LBodyLeft + FBodySize.Width - LPadding.Right - LCloseWidth + C_TITLE_GAP / 2,
      LBodyTop + (LHeaderHeight - LCloseHeight) / 2, LCloseWidth, LCloseHeight);
  end;

  if FSeparator <> nil then
  begin
    LSeparatorHeight := FSeparator.Height;
    FSeparator.SetBounds(LBodyLeft, LBodyTop + LHeaderHeight - LSeparatorHeight, FBodySize.Width, LSeparatorHeight);
  end;

  FContentHost.SetBounds(LBodyLeft + LPadding.Left, LBodyTop + LHeaderHeight + LPadding.Top, FContentSize.Width,
    FContentSize.Height);
end;

procedure TS4YPopoverView.Setup(const ATitle: string; const AShowCloseButton: Boolean; const AContentSize: TSizeF;
  const AShowArrow: Boolean);
var
  LCloseWidth: Single;
  LHeaderHeight: Single;
  LHeaderWidth: Single;
  LPadding: TRectF;
begin
  FTitle := ATitle;
  FContentSize := AContentSize;
  FShowArrow := AShowArrow;
  FHeaderVisible := (ATitle <> '') or AShowCloseButton;

  // The parts of the style are needed to measure
  ApplyStyleLookup;
  LPadding := ContentPadding;
  LHeaderHeight := 0;
  LHeaderWidth := 0;

  if FHeaderVisible then
  begin
    LHeaderHeight := FHeaderHeight;
    LCloseWidth := 0;

    if AShowCloseButton then
    begin
      LCloseWidth := C_DEFAULT_CLOSE_SIZE;

      if FCloseButton <> nil then
      begin
        LCloseWidth := FCloseButton.Width;
      end;
    end;

    // The header is at least as wide as its title and its close button
    if (FTitle <> '') and (FTitlePart <> nil) then
    begin
      LHeaderWidth := LPadding.Left + TextWidth(FTitlePart, FTitle) + C_TITLE_GAP + LCloseWidth + LPadding.Right;
    end
    else
    begin
      LHeaderWidth := LPadding.Left + LCloseWidth + LPadding.Right;
    end;
  end;

  if FCloseButton <> nil then
  begin
    FCloseButton.Visible := FHeaderVisible and AShowCloseButton;
  end;

  FBodySize := TSizeF.Create(Max(AContentSize.Width + LPadding.Left + LPadding.Right, LHeaderWidth),
    LHeaderHeight + LPadding.Top + AContentSize.Height + LPadding.Bottom);
end;

function TS4YPopoverView.SizeFor(const ASide: TS4YTooltipPlacement): TSizeF;
begin
  Result := FBodySize;

  if ASide in [tplLeft, tplRight] then
  begin
    Result.Width := Result.Width + ActualArrowLength;
  end
  else
  begin
    Result.Height := Result.Height + ActualArrowLength;
  end;
end;

function TS4YPopoverView.TextWidth(const APart: TText; const AString: string): Single;
var
  LLayout: TTextLayout;
begin
  // The width that the text takes in one line with the font of the part of the style
  LLayout := TTextLayoutManager.DefaultTextLayout.Create;
  try
    LLayout.BeginUpdate;
    try
      LLayout.Text := AString;
      LLayout.Font.Assign(APart.Font);
      LLayout.WordWrap := False;
      LLayout.MaxSize := TPointF.Create(C_MAXIMUM_TEXT_WIDTH, C_MAXIMUM_TEXT_WIDTH);
    finally
      LLayout.EndUpdate;
    end;

    Result := Ceil(LLayout.TextWidth);
  finally
    LLayout.Free;
  end;
end;

end.
