unit PopoverDemoInfo;

interface

uses
  System.Classes,
  FMX.Controls,
  FMX.Forms,
  FMX.Controls.Presentation,
  FMX.StdCtrls,
  FMX.Types,
  Soft4You.FMX.Controls.Popover,
  Soft4You.FMX.Controls.Popover.Types;

type
  // A frame with no header: it shows which control the popover was opened for
  TInfoFrame = class(TFrame, IS4YPopoverContent)
    InfoLabel: TLabel;
  public
    procedure PopoverClosed(const AReason: TS4YPopoverCloseReason);
    procedure PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
    procedure PopoverShown(const APopover: TS4YPopover);
  end;

implementation

{$R *.fmx}

procedure TInfoFrame.PopoverClosed(const AReason: TS4YPopoverCloseReason);
begin
end;

procedure TInfoFrame.PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
begin
end;

procedure TInfoFrame.PopoverShown(const APopover: TS4YPopover);
begin
  // The popover is opened in the same way for several buttons: it tells which one
  if APopover.Target is TButton then
  begin
    InfoLabel.Text := 'Opened next to "' + TButton(APopover.Target).Text + '". The same popover serves all the info buttons.';
  end;
end;

end.
