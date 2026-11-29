unit Soft4You.FMX.Controls.Popover.TestFrame;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  The frame that the tests of the popover show
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,

  FMX.Controls,
  FMX.Forms,
  FMX.StdCtrls,
  FMX.Types,

  Soft4You.FMX.Controls.Popover;

type
  // A frame of an application: it descends from the base of the popover, and its controls are in the .fmx
  TTestFrame = class(TS4YPopoverFrame)
    InnerButton: TButton;
  end;

implementation

{$R *.fmx}

end.
