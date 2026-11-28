unit Soft4You.FMX.Controls.Snackbar.Types;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YSnackbar - simple types of the snackbar
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

type
  /// <summary>
  /// What a snackbar says, which gives it its icon and its color.
  /// </summary>
  /// <remarks>
  /// sbkInformation: blue, a neutral message, the default.
  /// sbkSuccess, sbkWarning, sbkDanger: green, orange and red in the default styles.
  /// The colors come from the style, the parts named infocolor, successcolor, warningcolor and dangercolor, and the icons from the parts infoicon, successicon, warningicon and dangericon.
  /// </remarks>
  TS4YSnackbarKind = (
    sbkInformation,
    sbkSuccess,
    sbkWarning,
    sbkDanger
  );

  /// <summary>
  /// Whether the snackbar has the button that closes it.
  /// </summary>
  /// <remarks>
  /// sbcAuto: shown on a desktop, hidden on a phone, where the swipe and the tap close the snackbar, the default.
  /// sbcShow, sbcHide: always shown, never shown.
  /// </remarks>
  TS4YSnackbarCloseButton = (
    sbcAuto,
    sbcShow,
    sbcHide
  );

implementation

end.
