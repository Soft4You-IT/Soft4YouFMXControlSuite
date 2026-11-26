unit Soft4You.FMX.Controls.Layouts;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YLayout and TS4YFlowLayout - layouts that take the size of their content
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
  FMX.Types,
  Soft4You.FMX.Controls.Types;

type
  /// <summary>
  /// A <c>TLayout</c> that can take the size of its content and that has limits on its size.
  /// </summary>
  /// <remarks>
  /// With <c>AutoSize</c> the layout takes the size of its children on the axis that its <c>Align</c> leaves free: the height
  /// with <c>Top</c>, <c>Bottom</c>, <c>MostTop</c>, <c>MostBottom</c>, <c>Horizontal</c> and <c>VertCenter</c>, the width with
  /// <c>Left</c>, <c>Right</c>, <c>MostLeft</c>, <c>MostRight</c>, <c>Vertical</c> and <c>HorzCenter</c>, both with <c>None</c>
  /// and <c>Center</c>. A child whose <c>Align</c> fills that axis (a <c>Client</c> child, for example) does not count, since its
  /// size would follow the layout; a layout without children that count keeps its size. A child with <c>Align = None</c>
  /// that changes its size does not tell the layout: the code that changes it calls <c>UpdateLayout</c>.
  /// </remarks>
  TS4YLayout = class(TLayout)
  strict private
    FAutoSize: Boolean;
    FFitting: Boolean;
    FSizeConstraints: TS4YSizeConstraints;

    procedure SetAutoSize(const Value: Boolean);
    procedure SetSizeConstraints(const Value: TS4YSizeConstraints);
    procedure SizeConstraintsChanged(Sender: TObject);
  protected
    procedure DoAddObject(const AObject: TFmxObject); override;
    procedure DoRealign; override;
    procedure DoRemoveObject(const AObject: TFmxObject); override;
    function DoSetSize(const ASize: TControlSize; const NewPlatformDefault: Boolean; ANewWidth, ANewHeight: Single;
      var ALastWidth, ALastHeight: Single): Boolean; override;
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    /// <summary>Lays out the children again and, with AutoSize, takes the size of the content. Call it after changing the size of a child that has no Align.</summary>
    procedure UpdateLayout;
  published
    /// <summary>When True the layout takes the size of its children on the axis that its Align leaves free. The size that is set on that axis is replaced by the one of the content. The default is False.</summary>
    property AutoSize: Boolean read FAutoSize write SetAutoSize default False;
    /// <summary>Smallest and largest width and height of the layout, also with AutoSize. 0 means no limit; when a minimum is larger than the maximum, the minimum wins.</summary>
    property SizeConstraints: TS4YSizeConstraints read FSizeConstraints write SetSizeConstraints;
  end;

  /// <summary>
  /// A <c>TFlowLayout</c> whose height follows its lines of controls.
  /// </summary>
  /// <remarks>
  /// The controls are laid out as the ones of a <c>TFlowLayout</c> (gaps, justification, direction, <c>TFlowLayoutBreak</c>); with
  /// <c>AutoSize</c>, the default, the height of the layout is the one of its lines, so that what is below it moves when the
  /// controls wrap. The height that is set is replaced by it. <c>AutoSize</c> works when the layout has an <c>Align</c> that
  /// leaves the height free (<c>None</c>, <c>Top</c>, <c>Bottom</c>, ...). A child that changes its size without <c>Align</c>
  /// is followed by a call to <c>UpdateLayout</c>.
  /// </remarks>
  TS4YFlowLayout = class(TFlowLayout)
  strict private
    FAutoSize: Boolean;
    FFitting: Boolean;

    procedure SetAutoSize(const Value: Boolean);
  protected
    procedure DoRealign; override;
    procedure Loaded; override;
  public
    constructor Create(AOwner: TComponent); override;

    /// <summary>Lays out the controls again and, with AutoSize, takes the height of the lines. Call it after changing the size of a control that has no Align.</summary>
    procedure UpdateLayout;
  published
    /// <summary>When True, the default, the height of the layout is the one of its lines of controls. The height that is set is replaced by it.</summary>
    property AutoSize: Boolean read FAutoSize write SetAutoSize default True;
  end;

implementation

uses
  System.Math,
  System.SysUtils;

type
  TAlignLayoutSet = set of TAlignLayout;

const
  // The Align values that give the parent the choice of the size on an axis
  C_ALIGN_FREE_HEIGHT: TAlignLayoutSet = [TAlignLayout.None, TAlignLayout.Top, TAlignLayout.Bottom, TAlignLayout.MostTop,
    TAlignLayout.MostBottom, TAlignLayout.Horizontal, TAlignLayout.VertCenter, TAlignLayout.Center];
  C_ALIGN_FREE_WIDTH: TAlignLayoutSet = [TAlignLayout.None, TAlignLayout.Left, TAlignLayout.Right, TAlignLayout.MostLeft,
    TAlignLayout.MostRight, TAlignLayout.Vertical, TAlignLayout.HorzCenter, TAlignLayout.Center];
  // The Align values of a child that fills the layout on an axis: its size follows the one of the layout
  C_ALIGN_FILLS_HEIGHT: TAlignLayoutSet = [TAlignLayout.Client, TAlignLayout.Contents, TAlignLayout.Fit, TAlignLayout.FitLeft,
    TAlignLayout.FitRight, TAlignLayout.Scale, TAlignLayout.Left, TAlignLayout.Right, TAlignLayout.MostLeft,
    TAlignLayout.MostRight, TAlignLayout.Vertical, TAlignLayout.HorzCenter];
  C_ALIGN_FILLS_WIDTH: TAlignLayoutSet = [TAlignLayout.Client, TAlignLayout.Contents, TAlignLayout.Fit, TAlignLayout.FitLeft,
    TAlignLayout.FitRight, TAlignLayout.Scale, TAlignLayout.Top, TAlignLayout.Bottom, TAlignLayout.MostTop,
    TAlignLayout.MostBottom, TAlignLayout.Horizontal, TAlignLayout.VertCenter];

// Measures the content of a layout on an axis: the far edge of the lowest (or rightmost) child that counts, with the
// margin of the child and the padding of the layout. False when no child counts.
function MeasureContent(const ALayout: TControl; const AHeight: Boolean; out AExtent: Single): Boolean;
var
  LChild: TControl;
  LChildExtent: Single;
  LFills: TAlignLayoutSet;
begin
  Result := False;
  AExtent := 0;

  if ALayout.Controls = nil then
    Exit;

  if AHeight then
    LFills := C_ALIGN_FILLS_HEIGHT
  else
    LFills := C_ALIGN_FILLS_WIDTH;

  for LChild in ALayout.Controls do
  begin
    if LChild.Visible and not (LChild.Align in LFills) and
      not ((csDesigning in ALayout.ComponentState) and Supports(LChild, IDesignerControl)) then
    begin
      if AHeight then
        LChildExtent := LChild.Position.Y + LChild.Height + LChild.Margins.Bottom
      else
        LChildExtent := LChild.Position.X + LChild.Width + LChild.Margins.Right;

      AExtent := Max(AExtent, LChildExtent);
      Result := True;
    end;
  end;

  if Result then
  begin
    if AHeight then
      AExtent := AExtent + ALayout.Padding.Bottom
    else
      AExtent := AExtent + ALayout.Padding.Right;
  end;
end;

{ TS4YLayout }

constructor TS4YLayout.Create(AOwner: TComponent);
begin
  inherited;

  FSizeConstraints := TS4YSizeConstraints.Create;
  FSizeConstraints.OnChange := SizeConstraintsChanged;
end;

destructor TS4YLayout.Destroy;
begin
  FSizeConstraints.Free;

  inherited;
end;

procedure TS4YLayout.DoAddObject(const AObject: TFmxObject);
begin
  inherited;

  if FAutoSize then
    Realign;
end;

procedure TS4YLayout.DoRealign;
var
  LExtent: Single;
  LHeight: Single;
  LWidth: Single;
begin
  inherited;

  if not FAutoSize or FFitting or (csLoading in ComponentState) then
    Exit;

  FFitting := True;
  try
    LHeight := Height;
    LWidth := Width;

    if (Align in C_ALIGN_FREE_HEIGHT) and MeasureContent(Self, True, LExtent) then
      LHeight := FSizeConstraints.ConstrainHeight(LExtent);

    if (Align in C_ALIGN_FREE_WIDTH) and MeasureContent(Self, False, LExtent) then
      LWidth := FSizeConstraints.ConstrainWidth(LExtent);

    if not SameValue(LHeight, Height) or not SameValue(LWidth, Width) then
      SetBounds(Position.X, Position.Y, LWidth, LHeight);
  finally
    FFitting := False;
  end;
end;

procedure TS4YLayout.DoRemoveObject(const AObject: TFmxObject);
begin
  inherited;

  if FAutoSize then
    Realign;
end;

function TS4YLayout.DoSetSize(const ASize: TControlSize; const NewPlatformDefault: Boolean; ANewWidth,
  ANewHeight: Single; var ALastWidth, ALastHeight: Single): Boolean;
begin
  // The first calls come from the constructors of the ancestors, before the limits exist
  if Assigned(FSizeConstraints) then
  begin
    ANewWidth := FSizeConstraints.ConstrainWidth(ANewWidth);
    ANewHeight := FSizeConstraints.ConstrainHeight(ANewHeight);
  end;

  Result := inherited DoSetSize(ASize, NewPlatformDefault, ANewWidth, ANewHeight, ALastWidth, ALastHeight);
end;

procedure TS4YLayout.Loaded;
begin
  inherited;

  SizeConstraintsChanged(FSizeConstraints);

  if FAutoSize then
    Realign;
end;

procedure TS4YLayout.UpdateLayout;
begin
  Realign;
end;

procedure TS4YLayout.SetAutoSize(const Value: Boolean);
begin
  if FAutoSize = Value then
    Exit;

  FAutoSize := Value;

  if FAutoSize then
    Realign;
end;

procedure TS4YLayout.SetSizeConstraints(const Value: TS4YSizeConstraints);
begin
  FSizeConstraints.Assign(Value);
end;

procedure TS4YLayout.SizeConstraintsChanged(Sender: TObject);
var
  LHeight: Single;
  LWidth: Single;
begin
  if csLoading in ComponentState then
    Exit;

  LHeight := FSizeConstraints.ConstrainHeight(Height);
  LWidth := FSizeConstraints.ConstrainWidth(Width);

  if not SameValue(LHeight, Height) or not SameValue(LWidth, Width) then
    SetBounds(Position.X, Position.Y, LWidth, LHeight);

  if FAutoSize then
    Realign;
end;

{ TS4YFlowLayout }

constructor TS4YFlowLayout.Create(AOwner: TComponent);
begin
  inherited;

  FAutoSize := True;
end;

procedure TS4YFlowLayout.DoRealign;
var
  LExtent: Single;
begin
  inherited;

  if not FAutoSize or FFitting or (csLoading in ComponentState) then
    Exit;

  if not (Align in C_ALIGN_FREE_HEIGHT) then
    Exit;

  FFitting := True;
  try
    if MeasureContent(Self, True, LExtent) and not SameValue(LExtent, Height) then
      SetBounds(Position.X, Position.Y, Width, LExtent);
  finally
    FFitting := False;
  end;
end;

procedure TS4YFlowLayout.Loaded;
begin
  inherited;

  if FAutoSize then
    Realign;
end;

procedure TS4YFlowLayout.SetAutoSize(const Value: Boolean);
begin
  if FAutoSize = Value then
    Exit;

  FAutoSize := Value;

  if FAutoSize then
    Realign;
end;


procedure TS4YFlowLayout.UpdateLayout;
begin
  Realign;
end;

end.
