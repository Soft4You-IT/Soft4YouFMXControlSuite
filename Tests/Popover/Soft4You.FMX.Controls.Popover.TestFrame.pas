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

  Soft4You.FMX.Controls.Popover,
  Soft4You.FMX.Controls.Popover.Types;

type
  // A frame of an application: an ordinary frame that implements the interface, and its controls are in the .fmx
  TTestFrame = class(TFrame, IS4YPopoverContent)
    InnerButton: TButton;
  strict private
    FPopover: TS4YPopover;
  public
    procedure ClosePopover;
    procedure PopoverClosed(const AReason: TS4YPopoverCloseReason);
    procedure PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
    procedure PopoverShown(const APopover: TS4YPopover);

    property Popover: TS4YPopover read FPopover;
  end;

implementation

{$R *.fmx}

procedure TTestFrame.ClosePopover;
begin
  FPopover.Close;
end;

procedure TTestFrame.PopoverClosed(const AReason: TS4YPopoverCloseReason);
begin
end;

procedure TTestFrame.PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
begin
end;

procedure TTestFrame.PopoverShown(const APopover: TS4YPopover);
begin
  FPopover := APopover;
end;

end.
