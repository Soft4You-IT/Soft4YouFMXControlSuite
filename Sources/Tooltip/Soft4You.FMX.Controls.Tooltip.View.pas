unit Soft4You.FMX.Controls.Tooltip.View;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  The view of the tooltip: a box with an arrow, a title and a text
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
  FMX.Objects,
  FMX.Types,

  Soft4You.FMX.Controls.Tooltip.Types;

type
  /// <summary>
  /// The view of a tooltip: a rounded box with an arrow, a title and a text, drawn by the style <c>S4YTooltipStyle</c> (parts background, title and text).
  /// </summary>
  /// <remarks>
  /// The view is internal: the tooltip creates it. The part <c>background</c> of the style is a <c>TCalloutRectangle</c>: it draws the box and the arrow, its padding is the space around the texts, and its callout length and width are the size of the arrow.
  /// </remarks>
  TS4YTooltipView = class(TStyledControl)
  strict private
    FArrowLength: Single;
    FArrowWidth: Single;
    FBackground: TCalloutRectangle;
    FBodySize: TSizeF;
    FContentWidth: Single;
    FMaxWidth: Single;
    FShowArrow: Boolean;
    FText: string;
    FTextHeight: Single;
    FTextPart: TText;
    FTitle: string;
    FTitleHeight: Single;
    FTitlePart: TText;

    function ActualArrowLength: Single;
    function ContentPadding: TRectF;
    function Measure(const APart: TText; const AString: string; const AWidth: Single): TSizeF;
  protected
    procedure ApplyStyle; override;
    procedure FreeStyle; override;
    function GetDefaultStyleLookupName: string; override;
    function GetStyleObject: TFmxObject; override;
  public
    constructor Create(AOwner: TComponent); override;

    /// <summary>How far from the corners of the box the point of the arrow stays: the rounded corner plus half the base of the arrow.</summary>
    function ArrowInset: Single;
    /// <summary>Puts the view with its top left corner at <c>ATopLeft</c>, on the side <c>ASide</c> of the control that it points to, with the point of the arrow at <c>AArrowOffset</c> from the start of the edge that has the arrow.</summary>
    procedure Place(const ASide: TS4YTooltipPlacement; const AArrowOffset: Single; const ATopLeft: TPointF);
    /// <summary>Sets the texts and measures the box: the width never goes over <c>AMaxWidth</c> and the texts wrap.</summary>
    procedure Setup(const ATitle, AText: string; const AMaxWidth: Single; const AShowArrow: Boolean);
    /// <summary>The size of the view with the arrow on the side of the box that faces the control, when the view is on the side <c>ASide</c> of it.</summary>
    function SizeFor(const ASide: TS4YTooltipPlacement): TSizeF;
  end;

implementation

uses
  System.Math,
  System.SysUtils,
  System.UITypes,

  FMX.Styles,
  FMX.TextLayout;

{$IF DEFINED(IOS)}
{$R Soft4You.FMX.Controls.Tooltip.ios.res}
{$ELSEIF DEFINED(MACOS)}
{$R Soft4You.FMX.Controls.Tooltip.mac.res}
{$ELSEIF DEFINED(ANDROID)}
{$R Soft4You.FMX.Controls.Tooltip.android.res}
{$ELSEIF DEFINED(MSWINDOWS)}
{$R Soft4You.FMX.Controls.Tooltip.win.res}
{$ENDIF}

const
  C_DEFAULT_ARROW_LENGTH = 6;
  C_DEFAULT_ARROW_WIDTH = 12;
  C_DEFAULT_PADDING_HORIZONTAL = 10;
  C_DEFAULT_PADDING_VERTICAL = 6;
  C_MAXIMUM_TEXT_HEIGHT = 10000;
  C_MINIMUM_CONTENT_WIDTH = 20;
  C_STYLE_BACKGROUND = 'background';                 // Not localize
  C_STYLE_NAME = 'S4YTooltipStyle';                  // Not localize
  C_STYLE_TEXT = 'text';                             // Not localize
  C_STYLE_TITLE = 'title';                           // Not localize
  C_TITLE_GAP = 2;

{ TS4YTooltipView }

function TS4YTooltipView.ActualArrowLength: Single;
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

function TS4YTooltipView.ArrowInset: Single;
begin
  Result := FArrowWidth / 2;

  if FBackground <> nil then
  begin
    Result := Result + Max(FBackground.XRadius, FBackground.YRadius);
  end;
end;

procedure TS4YTooltipView.ApplyStyle;
begin
  inherited;

  FindStyleResource<TCalloutRectangle>(C_STYLE_BACKGROUND, FBackground);
  FindStyleResource<TText>(C_STYLE_TITLE, FTitlePart);
  FindStyleResource<TText>(C_STYLE_TEXT, FTextPart);

  FArrowLength := C_DEFAULT_ARROW_LENGTH;
  FArrowWidth := C_DEFAULT_ARROW_WIDTH;

  // The size of the arrow is the one that the style gives to the callout
  if FBackground <> nil then
  begin
    FArrowLength := FBackground.CalloutLength;
    FArrowWidth := FBackground.CalloutWidth;
  end;

  if FTitlePart <> nil then
  begin
    FTitlePart.HitTest := False;
    FTitlePart.WordWrap := True;
  end;

  if FTextPart <> nil then
  begin
    FTextPart.HitTest := False;
    FTextPart.WordWrap := True;
  end;
end;

function TS4YTooltipView.ContentPadding: TRectF;
begin
  if FBackground <> nil then
  begin
    Result := FBackground.Padding.Rect;
  end
  else
  begin
    Result := TRectF.Create(C_DEFAULT_PADDING_HORIZONTAL, C_DEFAULT_PADDING_VERTICAL, C_DEFAULT_PADDING_HORIZONTAL,
      C_DEFAULT_PADDING_VERTICAL);
  end;
end;

constructor TS4YTooltipView.Create(AOwner: TComponent);
begin
  inherited;

  FArrowLength := C_DEFAULT_ARROW_LENGTH;
  FArrowWidth := C_DEFAULT_ARROW_WIDTH;
  FShowArrow := True;
  HitTest := False;
  Visible := False;
end;

procedure TS4YTooltipView.FreeStyle;
begin
  FBackground := nil;
  FTextPart := nil;
  FTitlePart := nil;

  inherited;
end;

function TS4YTooltipView.GetDefaultStyleLookupName: string;
begin
  Result := C_STYLE_NAME;
end;

function TS4YTooltipView.GetStyleObject: TFmxObject;
begin
  // The style named by StyleLookup or, when it is empty, S4YTooltipStyle, in the style book or in the
  // active style; else the default style linked into the package.
  Result := LookupStyleObject(Self, GetStyleContext, Scene, StyleLookup, GetDefaultStyleLookupName, '', True);

  if not Assigned(Result) then
  begin
    Result := TStyleStreaming.LoadFromResource(HInstance, GetDefaultStyleLookupName, RT_RCDATA);
  end;
end;

function TS4YTooltipView.Measure(const APart: TText; const AString: string; const AWidth: Single): TSizeF;
var
  LLayout: TTextLayout;
begin
  // The size that the text takes with the font of the part of the style, wrapped in the width
  LLayout := TTextLayoutManager.DefaultTextLayout.Create;
  try
    LLayout.BeginUpdate;
    try
      LLayout.Text := AString;
      LLayout.Font.Assign(APart.Font);
      LLayout.WordWrap := True;
      LLayout.MaxSize := TPointF.Create(AWidth, C_MAXIMUM_TEXT_HEIGHT);
    finally
      LLayout.EndUpdate;
    end;

    Result := TSizeF.Create(Ceil(LLayout.TextWidth), Ceil(LLayout.TextHeight));
  finally
    LLayout.Free;
  end;
end;

procedure TS4YTooltipView.Place(const ASide: TS4YTooltipPlacement; const AArrowOffset: Single; const ATopLeft: TPointF);
var
  LArrow: Single;
  LLeft: Single;
  LPadding: TRectF;
  LSize: TSizeF;
  LTop: Single;
begin
  LSize := SizeFor(ASide);
  LArrow := ActualArrowLength;
  LPadding := ContentPadding;
  SetBounds(ATopLeft.X, ATopLeft.Y, LSize.Width, LSize.Height);

  // The arrow is on the side of the box that faces the control: a tooltip below it has the arrow on the top
  LLeft := LPadding.Left;
  LTop := LPadding.Top;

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
    LLeft := LLeft + LArrow;
  end
  else if not (ASide in [tplTop, tplLeft]) then
  begin
    LTop := LTop + LArrow;
  end;

  if FTitlePart <> nil then
  begin
    FTitlePart.SetBounds(LLeft, LTop, FContentWidth, FTitleHeight);
  end;

  if FTextPart <> nil then
  begin
    if FTitleHeight > 0 then
    begin
      LTop := LTop + FTitleHeight + C_TITLE_GAP;
    end;

    FTextPart.SetBounds(LLeft, LTop, FContentWidth, FTextHeight);
  end;
end;

procedure TS4YTooltipView.Setup(const ATitle, AText: string; const AMaxWidth: Single; const AShowArrow: Boolean);
var
  LPadding: TRectF;
  LTextSize: TSizeF;
  LTitleSize: TSizeF;
begin
  FMaxWidth := AMaxWidth;
  FShowArrow := AShowArrow;
  FText := AText;
  FTitle := ATitle;

  // The parts of the style are needed to measure
  ApplyStyleLookup;
  LPadding := ContentPadding;
  LTitleSize := TSizeF.Create(0, 0);
  LTextSize := TSizeF.Create(0, 0);

  if (FTitle <> '') and (FTitlePart <> nil) then
  begin
    LTitleSize := Measure(FTitlePart, FTitle, Max(FMaxWidth - LPadding.Left - LPadding.Right, C_MINIMUM_CONTENT_WIDTH));
  end;

  if (FText <> '') and (FTextPart <> nil) then
  begin
    LTextSize := Measure(FTextPart, FText, Max(FMaxWidth - LPadding.Left - LPadding.Right, C_MINIMUM_CONTENT_WIDTH));
  end;

  FContentWidth := Max(LTitleSize.Width, LTextSize.Width);
  FTitleHeight := LTitleSize.Height;
  FTextHeight := LTextSize.Height;

  if FTitlePart <> nil then
  begin
    FTitlePart.Text := FTitle;
    FTitlePart.Visible := FTitle <> '';
  end;

  if FTextPart <> nil then
  begin
    FTextPart.Text := FText;
    FTextPart.Visible := FText <> '';
  end;

  FBodySize := TSizeF.Create(FContentWidth + LPadding.Left + LPadding.Right, FTitleHeight + FTextHeight + LPadding.Top +
    LPadding.Bottom);

  if (FTitleHeight > 0) and (FTextHeight > 0) then
  begin
    FBodySize.Height := FBodySize.Height + C_TITLE_GAP;
  end;
end;

function TS4YTooltipView.SizeFor(const ASide: TS4YTooltipPlacement): TSizeF;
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

end.
