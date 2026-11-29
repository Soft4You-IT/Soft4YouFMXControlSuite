unit Soft4You.FMX.Controls.Tooltip.Layer;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  The layer over a form where the tooltip and the popover are shown
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,

  FMX.Layouts,
  FMX.Types;

type
  /// <summary>
  /// A layer over the whole form, in front of its controls, that the mouse goes through: what is shown in it is not cut by the panels and the scroll boxes of the form. There is one for each form, shared by the tooltip and the popover.
  /// </summary>
  TS4YOverlayLayer = class(TLayout)
  public
    /// <summary>The layer of the form: it is made at the first call. Every call brings it in front of the other controls of the form.</summary>
    class function ForForm(const AForm: TFmxObject): TS4YOverlayLayer; static;

    constructor Create(AOwner: TComponent); override;
  end;

implementation

{ TS4YOverlayLayer }

constructor TS4YOverlayLayer.Create(AOwner: TComponent);
begin
  inherited;

  // Contents: the layer covers the whole form, whatever the controls aligned in it
  Align := TAlignLayout.Contents;
  HitTest := False;
  Stored := False;
end;

class function TS4YOverlayLayer.ForForm(const AForm: TFmxObject): TS4YOverlayLayer;
var
  I: Integer;
begin
  Result := nil;

  for I := 0 to AForm.ChildrenCount - 1 do
  begin
    if AForm.Children[I] is TS4YOverlayLayer then
    begin
      Result := TS4YOverlayLayer(AForm.Children[I]);
    end;
  end;

  if Result = nil then
  begin
    Result := TS4YOverlayLayer.Create(AForm);
    Result.Parent := AForm;
  end;

  Result.BringToFront;
end;

end.
