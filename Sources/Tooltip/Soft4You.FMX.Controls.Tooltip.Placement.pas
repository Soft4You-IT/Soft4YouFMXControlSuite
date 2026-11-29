unit Soft4You.FMX.Controls.Tooltip.Placement;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  Where a tooltip or a popover goes, given the control that it points to
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Types,

  Soft4You.FMX.Controls.Tooltip.Types;

type
  /// <summary>Where to put a tooltip: its rectangle, the side of the anchor where it sits and where its arrow points.</summary>
  TS4YTooltipPlacementResult = record
    /// <summary>The distance of the point of the arrow from the start of the edge of the tooltip that faces the anchor (the left edge for a tooltip above or below, the top edge for one on the sides).</summary>
    ArrowOffset: Single;
    /// <summary>The rectangle of the tooltip, in the coordinates of the bounds.</summary>
    Bounds: TRectF;
    /// <summary>The side of the anchor where the tooltip is: never <c>tplAuto</c>.</summary>
    Side: TS4YTooltipPlacement;
  end;

  /// <summary>Calculates where a tooltip is shown: no components, only rectangles.</summary>
  TS4YTooltipPlacer = class
  strict private
    class function Candidates(const APlacement: TS4YTooltipPlacement): TArray<TS4YTooltipPlacement>; static;
    class function Overflow(const AAnchor: TRectF; const ASize: TSizeF; const ABounds: TRectF; const AGap: Single;
      const ASide: TS4YTooltipPlacement): Single; static;
    class function Inside(const AStart, ASize, ALow, AHigh: Single): Single; static;
  public
    /// <summary>Puts a tooltip of size <c>ASize</c> (the arrow included) against <c>AAnchor</c>, inside <c>ABounds</c>. The preferred side is used if the tooltip fits there; else the opposite side, else the other two; if it fits nowhere, the side where it overflows the least. The tooltip is centered on the anchor and moved inside the bounds, and the arrow keeps pointing at the center of the anchor, at least <c>AArrowInset</c> away from the corners.</summary>
    class function Calculate(const AAnchor: TRectF; const ASize: TSizeF; const ABounds: TRectF;
      const APlacement: TS4YTooltipPlacement; const AGap, AArrowInset: Single): TS4YTooltipPlacementResult; static;
  end;

implementation

uses
  System.Math;

{ TS4YTooltipPlacer }

class function TS4YTooltipPlacer.Calculate(const AAnchor: TRectF; const ASize: TSizeF; const ABounds: TRectF;
  const APlacement: TS4YTooltipPlacement; const AGap, AArrowInset: Single): TS4YTooltipPlacementResult;
var
  LCandidates: TArray<TS4YTooltipPlacement>;
  LCenter: Single;
  LCrossSize: Single;
  LCrossStart: Single;
  LLeft: Single;
  LLeast: Single;
  LOverflow: Single;
  LTop: Single;
  I: Integer;
begin
  LCandidates := Candidates(APlacement);
  Result.Side := LCandidates[0];
  LLeast := Overflow(AAnchor, ASize, ABounds, AGap, Result.Side);

  // The first side where the tooltip fits; if there is none, the side where it overflows the least
  for I := 1 to High(LCandidates) do
  begin
    if LLeast <= 0 then
    begin
      Break;
    end;

    LOverflow := Overflow(AAnchor, ASize, ABounds, AGap, LCandidates[I]);

    if LOverflow < LLeast then
    begin
      LLeast := LOverflow;
      Result.Side := LCandidates[I];
    end;
  end;

  if Result.Side in [tplTop, tplBottom] then
  begin
    LCenter := (AAnchor.Left + AAnchor.Right) / 2;
    LLeft := LCenter - ASize.Width / 2;

    if Result.Side = tplBottom then
    begin
      LTop := AAnchor.Bottom + AGap;
    end
    else
    begin
      LTop := AAnchor.Top - AGap - ASize.Height;
    end;

    LLeft := Inside(LLeft, ASize.Width, ABounds.Left, ABounds.Right);
    LTop := Inside(LTop, ASize.Height, ABounds.Top, ABounds.Bottom);
    LCrossStart := LLeft;
    LCrossSize := ASize.Width;
  end
  else
  begin
    LCenter := (AAnchor.Top + AAnchor.Bottom) / 2;
    LTop := LCenter - ASize.Height / 2;

    if Result.Side = tplRight then
    begin
      LLeft := AAnchor.Right + AGap;
    end
    else
    begin
      LLeft := AAnchor.Left - AGap - ASize.Width;
    end;

    LLeft := Inside(LLeft, ASize.Width, ABounds.Left, ABounds.Right);
    LTop := Inside(LTop, ASize.Height, ABounds.Top, ABounds.Bottom);
    LCrossStart := LTop;
    LCrossSize := ASize.Height;
  end;

  Result.Bounds := TRectF.Create(LLeft, LTop, LLeft + ASize.Width, LTop + ASize.Height);

  // The arrow points at the center of the anchor, but not into the rounded corners of the tooltip
  if LCrossSize < 2 * AArrowInset then
  begin
    Result.ArrowOffset := LCrossSize / 2;
  end
  else
  begin
    Result.ArrowOffset := EnsureRange(LCenter - LCrossStart, AArrowInset, LCrossSize - AArrowInset);
  end;
end;

class function TS4YTooltipPlacer.Candidates(const APlacement: TS4YTooltipPlacement): TArray<TS4YTooltipPlacement>;
begin
  case APlacement of
    tplTop:
      Result := [tplTop, tplBottom, tplRight, tplLeft];
    tplRight:
      Result := [tplRight, tplLeft, tplBottom, tplTop];
    tplLeft:
      Result := [tplLeft, tplRight, tplBottom, tplTop];
  else
    Result := [tplBottom, tplTop, tplRight, tplLeft];
  end;
end;

class function TS4YTooltipPlacer.Inside(const AStart, ASize, ALow, AHigh: Single): Single;
begin
  // Moves the start so that the segment is between low and high; one that does not fit starts at low
  if ASize >= AHigh - ALow then
  begin
    Result := ALow;
  end
  else
  begin
    Result := EnsureRange(AStart, ALow, AHigh - ASize);
  end;
end;

class function TS4YTooltipPlacer.Overflow(const AAnchor: TRectF; const ASize: TSizeF; const ABounds: TRectF;
  const AGap: Single; const ASide: TS4YTooltipPlacement): Single;
begin
  // How much of the tooltip is left out on that side: zero or less means that it fits
  case ASide of
    tplTop:
      Result := ASize.Height - (AAnchor.Top - ABounds.Top - AGap);
    tplLeft:
      Result := ASize.Width - (AAnchor.Left - ABounds.Left - AGap);
    tplRight:
      Result := ASize.Width - (ABounds.Right - AAnchor.Right - AGap);
  else
    Result := ASize.Height - (ABounds.Bottom - AAnchor.Bottom - AGap);
  end;
end;

end.
