unit Soft4You.FMX.Controls.Skeleton.Engine;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YSkeleton - the clock shared by the skeletons and the cover that draws the shapes
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.Generics.Collections,
  System.UITypes,

  FMX.Controls,
  FMX.Graphics,
  FMX.Types,

  Soft4You.FMX.Controls.Skeleton.Types;

type
  TS4YSkeletonCover = class;

  /// <summary>
  /// The event of the clock that a cover tells its owner: the number of the tick, to do something every few ticks.
  /// </summary>
  TS4YSkeletonTickEvent = procedure(const ACover: TS4YSkeletonCover; const ACount: Integer) of object;

  /// <summary>
  /// The clock shared by all the skeletons: one timer that makes the covers repaint, so that the band of light of every skeleton is at the same place. It runs only while a cover is registered.
  /// </summary>
  TS4YSkeletonClock = class
  strict private
    FCovers: TList<TS4YSkeletonCover>;
    FStamp: Int64;
    FTicks: Integer;
    FTimer: TTimer;

    procedure TimerTick(Sender: TObject);
  public
    constructor Create;
    destructor Destroy; override;

    /// <summary>The cover is repainted at every tick, until it is unregistered.</summary>
    procedure Register(const ACover: TS4YSkeletonCover);
    /// <summary>The cover is not repainted any more. The timer stops with the last cover.</summary>
    procedure Unregister(const ACover: TS4YSkeletonCover);

    /// <summary>The milliseconds since the clock was made: the animations take their phase from it, so that they are in step.</summary>
    function ElapsedMilliseconds: Int64;
    /// <summary>How many covers are registered.</summary>
    function Count: Integer;
  end;

  /// <summary>
  /// The control that a skeleton puts over its target: it paints a background and the shapes, with the animation. The controls under it are not touched.
  /// </summary>
  TS4YSkeletonCover = class(TControl)
  strict private
    FAnimation: TS4YSkeletonAnimation;
    FBackgroundColor: TAlphaColor;
    FBackgroundOpacity: Single;
    FBaseColor: TAlphaColor;
    FDirection: TS4YSkeletonDirection;
    FDuration: Integer;
    FHighlightBrush: TBrush;
    FHighlightColor: TAlphaColor;
    FOnTick: TS4YSkeletonTickEvent;
    FShapes: TArray<TS4YSkeletonShape>;
    FSolidBrush: TBrush;

    procedure FadeFinished(Sender: TObject);
    function MixColors(const AFirst, ASecond: TAlphaColor; const AAmount: Single): TAlphaColor;
    procedure PaintShape(const AShape: TS4YSkeletonShape; const ABrush: TBrush; const AOpacity: Single);
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    /// <summary>Sets the look: the animation and its time, the colors and the opacity of the background.</summary>
    procedure Configure(const AAnimation: TS4YSkeletonAnimation; const ADirection: TS4YSkeletonDirection;
      const ADuration: Integer; const ABaseColor, AHighlightColor, ABackgroundColor: TAlphaColor;
      const ABackgroundOpacity: Single);
    /// <summary>Fades the cover in or out. Out: the cover frees itself at the end; without duration it is freed at once, and the caller must not use it again.</summary>
    procedure Fade(const AIn: Boolean; const ADuration: Integer);
    /// <summary>Sets the shapes to paint.</summary>
    procedure SetShapes(const AShapes: TArray<TS4YSkeletonShape>);
    /// <summary>Called by the clock at every tick.</summary>
    procedure Tick(const ACount: Integer);

    /// <summary>How the shapes move.</summary>
    property Animation: TS4YSkeletonAnimation read FAnimation;
    /// <summary>The color of the shapes.</summary>
    property BaseColor: TAlphaColor read FBaseColor;
    /// <summary>The color of the band of light.</summary>
    property HighlightColor: TAlphaColor read FHighlightColor;
    /// <summary>The shapes that the cover paints.</summary>
    property Shapes: TArray<TS4YSkeletonShape> read FShapes;
    /// <summary>Called at every tick of the clock: the owner follows its target and checks whether its layout has changed.</summary>
    property OnTick: TS4YSkeletonTickEvent read FOnTick write FOnTick;
  end;

/// <summary>The clock shared by the skeletons, made the first time it is needed.</summary>
function SkeletonClock: TS4YSkeletonClock;

implementation

uses
  System.Diagnostics,
  System.Math,
  System.SysUtils,
  System.Types,

  FMX.Ani;

const
  C_BAND_WIDTH_FACTOR = 0.6;
  C_MILLISECONDS_PER_SECOND = 1000;
  C_TIMER_INTERVAL = 33;

var
  GClock: TS4YSkeletonClock;

function SkeletonClock: TS4YSkeletonClock;
begin
  if GClock = nil then
  begin
    GClock := TS4YSkeletonClock.Create;
  end;

  Result := GClock;
end;

{ TS4YSkeletonClock }

constructor TS4YSkeletonClock.Create;
begin
  inherited;

  FCovers := TList<TS4YSkeletonCover>.Create;
  FStamp := TStopwatch.GetTimeStamp;
  FTimer := TTimer.Create(nil);
  FTimer.Enabled := False;
  FTimer.Interval := C_TIMER_INTERVAL;
  FTimer.OnTimer := TimerTick;
end;

destructor TS4YSkeletonClock.Destroy;
begin
  FTimer.Enabled := False;
  FTimer.Free;
  FCovers.Free;

  inherited;
end;

function TS4YSkeletonClock.Count: Integer;
begin
  Result := FCovers.Count;
end;

function TS4YSkeletonClock.ElapsedMilliseconds: Int64;
begin
  Result := Round((TStopwatch.GetTimeStamp - FStamp) * C_MILLISECONDS_PER_SECOND / TStopwatch.Frequency);
end;

procedure TS4YSkeletonClock.Register(const ACover: TS4YSkeletonCover);
begin
  if FCovers.IndexOf(ACover) < 0 then
  begin
    FCovers.Add(ACover);
  end;

  FTimer.Enabled := True;
end;

procedure TS4YSkeletonClock.TimerTick(Sender: TObject);
var
  LCovers: TArray<TS4YSkeletonCover>;
  LCover: TS4YSkeletonCover;
begin
  Inc(FTicks);

  // A cover can leave the list while it is told (its owner is freed): the loop is on a copy
  LCovers := FCovers.ToArray;

  for LCover in LCovers do
  begin
    if FCovers.IndexOf(LCover) >= 0 then
    begin
      LCover.Tick(FTicks);
    end;
  end;
end;

procedure TS4YSkeletonClock.Unregister(const ACover: TS4YSkeletonCover);
begin
  FCovers.Remove(ACover);

  if FCovers.Count = 0 then
  begin
    FTimer.Enabled := False;
  end;
end;

{ TS4YSkeletonCover }

constructor TS4YSkeletonCover.Create(AOwner: TComponent);
var
  LPoint: TGradientPoint;
begin
  inherited;

  FAnimation := saShimmer;
  FBackgroundColor := TAlphaColors.White;
  FBackgroundOpacity := 1;
  FBaseColor := $FFE3E3E3;
  FDuration := 1500;
  FHighlightColor := $FFF4F4F4;

  FSolidBrush := TBrush.Create(TBrushKind.Solid, FBaseColor);
  FHighlightBrush := TBrush.Create(TBrushKind.Gradient, TAlphaColors.Null);
  FHighlightBrush.Gradient.Style := TGradientStyle.Linear;
  FHighlightBrush.Gradient.StartPosition.Point := TPointF.Create(0, 0);
  FHighlightBrush.Gradient.StopPosition.Point := TPointF.Create(1, 0);
  FHighlightBrush.Gradient.Points.Clear;

  // Transparent, the color of the light, transparent: the band that crosses the shapes
  LPoint := TGradientPoint(FHighlightBrush.Gradient.Points.Add);
  LPoint.Offset := 0;
  LPoint.Color := TAlphaColors.Null;

  LPoint := TGradientPoint(FHighlightBrush.Gradient.Points.Add);
  LPoint.Offset := 0.5;
  LPoint.Color := FHighlightColor;

  LPoint := TGradientPoint(FHighlightBrush.Gradient.Points.Add);
  LPoint.Offset := 1;
  LPoint.Color := TAlphaColors.Null;

  SkeletonClock.Register(Self);
end;

destructor TS4YSkeletonCover.Destroy;
begin
  if GClock <> nil then
  begin
    GClock.Unregister(Self);
  end;

  FHighlightBrush.Free;
  FSolidBrush.Free;

  inherited;
end;

procedure TS4YSkeletonCover.Configure(const AAnimation: TS4YSkeletonAnimation; const ADirection: TS4YSkeletonDirection;
  const ADuration: Integer; const ABaseColor, AHighlightColor, ABackgroundColor: TAlphaColor;
  const ABackgroundOpacity: Single);
begin
  FAnimation := AAnimation;
  FBackgroundColor := ABackgroundColor;
  FBackgroundOpacity := ABackgroundOpacity;
  FBaseColor := ABaseColor;
  FDirection := ADirection;
  FDuration := Max(ADuration, 1);
  FHighlightColor := AHighlightColor;

  FHighlightBrush.Gradient.Points[0].Color := TAlphaColors.Null;
  FHighlightBrush.Gradient.Points[1].Color := AHighlightColor;
  FHighlightBrush.Gradient.Points[2].Color := TAlphaColors.Null;

  Repaint;
end;

procedure TS4YSkeletonCover.Fade(const AIn: Boolean; const ADuration: Integer);
var
  LAnimation: TFloatAnimation;
begin
  if ADuration <= 0 then
  begin
    if AIn then
    begin
      Opacity := 1;
    end
    else
    begin
      // Not inside an animation of the cover: it can be freed here, as the last thing
      Free;
    end;

    Exit;
  end;

  // The animation is a child of the cover: it goes with it
  LAnimation := TFloatAnimation.Create(Self);
  LAnimation.Parent := Self;
  LAnimation.PropertyName := 'Opacity';
  LAnimation.StartFromCurrent := True;
  LAnimation.Duration := ADuration / C_MILLISECONDS_PER_SECOND;

  if AIn then
  begin
    LAnimation.StopValue := 1;
  end
  else
  begin
    LAnimation.StopValue := 0;
    LAnimation.OnFinish := FadeFinished;
  end;

  LAnimation.Start;
end;

procedure TS4YSkeletonCover.FadeFinished(Sender: TObject);
begin
  // The cover leaves its parent at once and is freed outside the handler of its own animation
  HitTest := False;
  Parent := nil;
  TThread.ForceQueue(nil,
    procedure
    begin
      Free;
    end);
end;

function TS4YSkeletonCover.MixColors(const AFirst, ASecond: TAlphaColor; const AAmount: Single): TAlphaColor;
var
  LFirst: TAlphaColorRec;
  LResult: TAlphaColorRec;
  LSecond: TAlphaColorRec;
begin
  LFirst := TAlphaColorRec(AFirst);
  LSecond := TAlphaColorRec(ASecond);
  LResult.A := Round(LFirst.A + (LSecond.A - LFirst.A) * AAmount);
  LResult.R := Round(LFirst.R + (LSecond.R - LFirst.R) * AAmount);
  LResult.G := Round(LFirst.G + (LSecond.G - LFirst.G) * AAmount);
  LResult.B := Round(LFirst.B + (LSecond.B - LFirst.B) * AAmount);
  Result := LResult.Color;
end;

procedure TS4YSkeletonCover.Paint;
var
  LBandStart: Single;
  LBandWidth: Single;
  LOpacity: Single;
  LPhase: Single;
  LShape: TS4YSkeletonShape;
begin
  LOpacity := AbsoluteOpacity;

  // The background hides what is under the cover: the controls are not touched
  Canvas.Fill.Kind := TBrushKind.Solid;
  Canvas.Fill.Color := FBackgroundColor;
  Canvas.FillRect(LocalRect, 0, 0, [], LOpacity * FBackgroundOpacity);

  LPhase := (SkeletonClock.ElapsedMilliseconds mod FDuration) / FDuration;

  // The base color of the shapes: with the pulse it goes to the light color and back
  if FAnimation = saPulse then
  begin
    FSolidBrush.Color := MixColors(FBaseColor, FHighlightColor, (1 - Cos(2 * Pi * LPhase)) / 2);
  end
  else
  begin
    FSolidBrush.Color := FBaseColor;
  end;

  for LShape in FShapes do
  begin
    PaintShape(LShape, FSolidBrush, LOpacity);
  end;

  if FAnimation <> saShimmer then
  begin
    Exit;
  end;

  // One band for the whole cover, from outside the left edge to outside the right one: the shapes show the part of it
  // that crosses them, so that it looks like a single light that moves over them
  LBandWidth := Width * C_BAND_WIDTH_FACTOR;
  LBandStart := -LBandWidth + LPhase * (Width + LBandWidth);

  if FDirection = sdRightToLeft then
  begin
    LBandStart := Width - LBandStart - LBandWidth;
  end;

  for LShape in FShapes do
  begin
    if LShape.Bounds.Width > 0 then
    begin
      FHighlightBrush.Gradient.StartPosition.Point := TPointF.Create((LBandStart - LShape.Bounds.Left) / LShape.Bounds.Width, 0);
      FHighlightBrush.Gradient.StopPosition.Point :=
        TPointF.Create((LBandStart + LBandWidth - LShape.Bounds.Left) / LShape.Bounds.Width, 0);
      PaintShape(LShape, FHighlightBrush, LOpacity);
    end;
  end;
end;

procedure TS4YSkeletonCover.PaintShape(const AShape: TS4YSkeletonShape; const ABrush: TBrush; const AOpacity: Single);
begin
  if AShape.IsCircle then
  begin
    Canvas.FillEllipse(AShape.Bounds, AOpacity, ABrush);
  end
  else
  begin
    Canvas.FillRect(AShape.Bounds, AShape.CornerRadius, AShape.CornerRadius, AllCorners, AOpacity, ABrush);
  end;
end;

procedure TS4YSkeletonCover.SetShapes(const AShapes: TArray<TS4YSkeletonShape>);
begin
  FShapes := AShapes;
  Repaint;
end;

procedure TS4YSkeletonCover.Tick(const ACount: Integer);
begin
  if FAnimation <> saNone then
  begin
    Repaint;
  end;

  if Assigned(FOnTick) then
  begin
    FOnTick(Self, ACount);
  end;
end;

initialization

finalization
  FreeAndNil(GClock);

end.
