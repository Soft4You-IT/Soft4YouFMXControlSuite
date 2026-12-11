unit Soft4You.FMX.Controls.SegmentedButton.Types;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YSegmentedButton - simple types of the segmented button
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

type
  /// <summary>
  /// How many items of a segmented button the user can choose.
  /// </summary>
  /// <remarks>
  /// sbmSingle: one item, as a group of radio buttons, the default. The user cannot leave it without a choice; the code can, with ItemIndex -1.
  /// sbmMultiple: any number of items, each one turned on and off by a touch, as a group of check boxes.
  /// </remarks>
  TS4YSegmentedButtonSelectionMode = (
    sbmSingle,
    sbmMultiple
  );

  /// <summary>
  /// How a segmented button is painted.
  /// </summary>
  /// <remarks>
  /// sbvTonal: a gray track, with a raised thumb under the chosen item, the default.
  /// sbvOutlined: a border with separators, and the chosen item filled with the accent color.
  /// With sbmMultiple the chosen items have a tint, in both variants.
  /// </remarks>
  TS4YSegmentedButtonVariant = (
    sbvTonal,
    sbvOutlined
  );

  /// <summary>
  /// How wide the segments of a segmented button are.
  /// </summary>
  /// <remarks>
  /// sbwEqual: all as wide as the widest content, or the width of the control divided among them, the default.
  /// sbwContent: each one as wide as its content; when the control is wider the extra space is divided equally, when it is narrower they shrink in proportion.
  /// </remarks>
  TS4YSegmentedButtonSegmentWidth = (
    sbwEqual,
    sbwContent
  );

implementation

end.
