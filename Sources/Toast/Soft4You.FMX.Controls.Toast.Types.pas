unit Soft4You.FMX.Controls.Toast.Types;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YToast - simple types of the toast
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

type
  /// <summary>
  /// Where the toasts appear on the form.
  /// </summary>
  /// <remarks>
  /// tpAuto: at the bottom and centered on a phone or a tablet, at the bottom right on a desktop, the default.
  /// tpTop, tpCenter, tpBottom: centered horizontally.
  /// tpTopRight, tpBottomRight: at the right edge, as the notifications of a desktop.
  /// The toasts that are shown together are stacked starting from the edge of the position, going toward the center of the form.
  /// </remarks>
  TS4YToastPosition = (
    tpAuto,
    tpTop,
    tpCenter,
    tpBottom,
    tpTopRight,
    tpBottomRight
  );

  /// <summary>
  /// Why a toast or a snackbar has gone.
  /// </summary>
  /// <remarks>
  /// tcrTimeout: its time was over.
  /// tcrDismissed: the user closed it (a tap or a click, the close button, a swipe).
  /// tcrAction: the user pressed its action.
  /// tcrCommand: the code closed it (<c>Close</c> or <c>CloseAll</c>).
  /// </remarks>
  TS4YToastCloseReason = (
    tcrTimeout,
    tcrDismissed,
    tcrAction,
    tcrCommand
  );

implementation

end.
