unit Soft4You.FMX.Controls.Skeleton.Types;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YSkeleton - simple types of the skeleton
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Types,

  FMX.Controls;

type
  /// <summary>
  /// How the skeleton moves while it is shown.
  /// </summary>
  /// <remarks>
  /// saShimmer: a band of light crosses the shapes, the same for all the shapes and all the skeletons, the default.
  /// saPulse: the shapes go from the base color to the light one and back.
  /// saNone: the shapes do not move.
  /// </remarks>
  TS4YSkeletonAnimation = (
    saShimmer,
    saPulse,
    saNone
  );

  /// <summary>
  /// The direction of the band of light of the shimmer.
  /// </summary>
  TS4YSkeletonDirection = (
    sdLeftToRight,
    sdRightToLeft
  );

  /// <summary>
  /// The shape that the skeleton draws for a control.
  /// </summary>
  /// <remarks>
  /// sskAuto: the skeleton chooses from the class of the control: lines for a label or a text, a circle for a circle, an ellipse or an avatar, a rectangle for the other controls that have no controls inside, the controls inside for a container.
  /// sskRectangle: a rounded rectangle as big as the control.
  /// sskCircle: a circle as wide as the shortest side of the control, in its center.
  /// sskLines: the lines of the text of the control, the last one shorter.
  /// sskChildren: nothing for the control, the shapes of the controls inside it.
  /// sskSkip: nothing for the control and for the controls inside it.
  /// </remarks>
  TS4YSkeletonShapeKind = (
    sskAuto,
    sskRectangle,
    sskCircle,
    sskLines,
    sskChildren,
    sskSkip
  );

  /// <summary>
  /// The unit of the position and the size of a manual shape: pixels, or percent of the size of the control that it is tied to.
  /// </summary>
  TS4YSkeletonUnit = (
    suPixels,
    suPercent
  );

  /// <summary>
  /// A shape that the skeleton draws: a rounded rectangle or a circle, in the coordinates of the skeleton.
  /// </summary>
  TS4YSkeletonShape = record
    /// <summary>The place of the shape.</summary>
    Bounds: TRectF;
    /// <summary>True: the shape is a circle (an ellipse when the bounds are not square).</summary>
    IsCircle: Boolean;
    /// <summary>The radius of the corners of a rectangle.</summary>
    CornerRadius: Single;
    /// <summary>The control that the shape comes from, or nil for a manual shape.</summary>
    Source: TControl;
  end;

implementation

end.
