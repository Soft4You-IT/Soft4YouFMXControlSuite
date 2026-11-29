unit Soft4You.FMX.Controls.Tooltip.Types;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  Types of the tooltip and of the popover
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

type
  /// <summary>The side of the anchor control where the tooltip is shown.</summary>
  TS4YTooltipPlacement = (
    /// <summary>The tooltip chooses: below the control if there is room, else above, else on the sides.</summary>
    tplAuto,
    /// <summary>Above the control.</summary>
    tplTop,
    /// <summary>Below the control.</summary>
    tplBottom,
    /// <summary>On the left of the control.</summary>
    tplLeft,
    /// <summary>On the right of the control.</summary>
    tplRight);

  /// <summary>What the tooltip is placed against.</summary>
  TS4YTooltipAnchor = (
    /// <summary>The rectangle of the control under the mouse.</summary>
    tanControl,
    /// <summary>The point of the mouse cursor.</summary>
    tanCursor);

implementation

end.
