unit Soft4You.FMX.Controls.Types;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  Types shared by more controls of the suite
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

{
  Types that serve more controls of the suite.

  TS4YSizeConstraints: size limits of a control (minimum and maximum width and
  height), grouped in a persistent property like Margins and Padding.
  0 = no limit.
}

interface

uses
  System.Classes,
  System.Math;

type
  /// <summary>
  /// Size limits of a control: minimum and maximum width and height, like min-width, max-width, min-height and max-height in CSS.
  /// </summary>
  /// <remarks>
  /// A limit of 0 means no limit.
  /// </remarks>
  TS4YSizeConstraints = class(TPersistent)
  strict private
    FMaxHeight: Single;
    FMaxWidth: Single;
    FMinHeight: Single;
    FMinWidth: Single;
    FOnChange: TNotifyEvent;

    function IsMaxHeightStored: Boolean;
    function IsMaxWidthStored: Boolean;
    function IsMinHeightStored: Boolean;
    function IsMinWidthStored: Boolean;
    procedure DoChange;
    procedure SetMaxHeight(Value: Single);
    procedure SetMaxWidth(Value: Single);
    procedure SetMinHeight(Value: Single);
    procedure SetMinWidth(Value: Single);
  public
    /// <summary>Copies the limits from another TS4YSizeConstraints; OnChange fires only if a value changes.</summary>
    procedure Assign(Source: TPersistent); override;

    /// <summary>Brings a height within the limits: the maximum first, then the minimum, so that when the limits contradict each other the minimum wins, as in CSS.</summary>
    function ConstrainHeight(const AHeight: Single): Single;

    /// <summary>Brings a width within the limits: the maximum first, then the minimum, so that when the limits contradict each other the minimum wins, as in CSS.</summary>
    function ConstrainWidth(const AWidth: Single): Single;

    /// <summary>True if no limit is set.</summary>
    function IsEmpty: Boolean;

    /// <summary>Fires when a limit changes.</summary>
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  published
    /// <summary>Largest height of the control, in pixels. 0 means no limit.</summary>
    property MaxHeight: Single read FMaxHeight write SetMaxHeight stored IsMaxHeightStored;
    /// <summary>Largest width of the control, in pixels. 0 means no limit.</summary>
    property MaxWidth: Single read FMaxWidth write SetMaxWidth stored IsMaxWidthStored;
    /// <summary>Smallest height of the control, in pixels. 0 means no limit.</summary>
    property MinHeight: Single read FMinHeight write SetMinHeight stored IsMinHeightStored;
    /// <summary>Smallest width of the control, in pixels. 0 means no limit.</summary>
    property MinWidth: Single read FMinWidth write SetMinWidth stored IsMinWidthStored;
  end;

implementation

{ TS4YSizeConstraints }

procedure TS4YSizeConstraints.Assign(Source: TPersistent);
var
  LSource: TS4YSizeConstraints;
begin
  if Source is TS4YSizeConstraints then
  begin
    LSource := TS4YSizeConstraints(Source);

    if (FMaxHeight <> LSource.FMaxHeight) or (FMaxWidth <> LSource.FMaxWidth) or
      (FMinHeight <> LSource.FMinHeight) or (FMinWidth <> LSource.FMinWidth) then
    begin
      FMaxHeight := LSource.FMaxHeight;
      FMaxWidth := LSource.FMaxWidth;
      FMinHeight := LSource.FMinHeight;
      FMinWidth := LSource.FMinWidth;
      DoChange;
    end;
  end
  else
  begin
    inherited Assign(Source);
  end;
end;

procedure TS4YSizeConstraints.DoChange;
begin
  if Assigned(FOnChange) then
  begin
    FOnChange(Self);
  end;
end;

function TS4YSizeConstraints.ConstrainHeight(const AHeight: Single): Single;
begin
  Result := AHeight;

  if FMaxHeight > 0 then
    Result := Min(Result, FMaxHeight);

  if FMinHeight > 0 then
    Result := Max(Result, FMinHeight);
end;

function TS4YSizeConstraints.ConstrainWidth(const AWidth: Single): Single;
begin
  Result := AWidth;

  if FMaxWidth > 0 then
    Result := Min(Result, FMaxWidth);

  if FMinWidth > 0 then
    Result := Max(Result, FMinWidth);
end;

function TS4YSizeConstraints.IsEmpty: Boolean;
begin
  Result := (FMaxHeight = 0) and (FMaxWidth = 0) and (FMinHeight = 0) and (FMinWidth = 0);
end;

function TS4YSizeConstraints.IsMaxHeightStored: Boolean;
begin
  Result := FMaxHeight <> 0;
end;

function TS4YSizeConstraints.IsMaxWidthStored: Boolean;
begin
  Result := FMaxWidth <> 0;
end;

function TS4YSizeConstraints.IsMinHeightStored: Boolean;
begin
  Result := FMinHeight <> 0;
end;

function TS4YSizeConstraints.IsMinWidthStored: Boolean;
begin
  Result := FMinWidth <> 0;
end;

procedure TS4YSizeConstraints.SetMaxHeight(Value: Single);
begin
  Value := Max(0, Value);

  if FMaxHeight <> Value then
  begin
    FMaxHeight := Value;
    DoChange;
  end;
end;

procedure TS4YSizeConstraints.SetMaxWidth(Value: Single);
begin
  Value := Max(0, Value);

  if FMaxWidth <> Value then
  begin
    FMaxWidth := Value;
    DoChange;
  end;
end;

procedure TS4YSizeConstraints.SetMinHeight(Value: Single);
begin
  Value := Max(0, Value);

  if FMinHeight <> Value then
  begin
    FMinHeight := Value;
    DoChange;
  end;
end;

procedure TS4YSizeConstraints.SetMinWidth(Value: Single);
begin
  Value := Max(0, Value);

  if FMinWidth <> Value then
  begin
    FMinWidth := Value;
    DoChange;
  end;
end;

end.
