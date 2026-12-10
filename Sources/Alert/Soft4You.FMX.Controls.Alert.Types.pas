unit Soft4You.FMX.Controls.Alert.Types;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YAlert - simple types of the alert
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

type
  /// <summary>
  /// What an alert says, which gives it its icon and its color.
  /// </summary>
  /// <remarks>
  /// akInformation: blue, a neutral message, the default.
  /// akSuccess, akWarning, akDanger: green, orange and red in the default styles.
  /// The colors come from the style, the parts named infocolor, successcolor, warningcolor and dangercolor, and the icons from the parts infoicon, successicon, warningicon and dangericon.
  /// </remarks>
  TS4YAlertKind = (
    akInformation,
    akSuccess,
    akWarning,
    akDanger
  );

  /// <summary>
  /// How an alert is painted.
  /// </summary>
  /// <remarks>
  /// avTonal: a light tint of the color of the kind, with a border and the icon in that color, the default.
  /// avFilled: the background in the color of the kind, with white text and icon.
  /// </remarks>
  TS4YAlertVariant = (
    avTonal,
    avFilled
  );

  /// <summary>
  /// Where the action button of an alert is.
  /// </summary>
  /// <remarks>
  /// apAuto: at the right of the text when there is room, below the text when the alert is narrow, as on a phone, the default.
  /// apRight, apBelow: always at the right of the text, always below it.
  /// </remarks>
  TS4YAlertActionPosition = (
    apAuto,
    apRight,
    apBelow
  );

  /// <summary>
  /// Event fired when an alert is about to close.
  /// </summary>
  /// <param name="Sender">The alert.</param>
  /// <param name="CanClose">True; set it to False to keep the alert, which closes otherwise.</param>
  TS4YAlertCloseEvent = procedure(Sender: TObject; var CanClose: Boolean) of object;

implementation

end.
