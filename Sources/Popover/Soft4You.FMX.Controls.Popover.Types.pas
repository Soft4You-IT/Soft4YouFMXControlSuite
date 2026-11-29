unit Soft4You.FMX.Controls.Popover.Types;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  Types of the popover
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

type
  /// <summary>Why a popover closes.</summary>
  TS4YPopoverCloseReason = (
    /// <summary>The code called <c>Close</c> (or <c>ClosePopover</c> of the frame, or <c>Toggle</c>).</summary>
    pcrCode,
    /// <summary>The user clicked outside the popover.</summary>
    pcrOutsideClick,
    /// <summary>The user pressed Esc.</summary>
    pcrEscape,
    /// <summary>The user clicked the close button of the header.</summary>
    pcrCloseButton,
    /// <summary>Another popover opened: only one is open at a time.</summary>
    pcrAnotherOpened);

implementation

end.
