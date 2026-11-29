unit PopoverDemoInfo;

interface

uses
  System.Classes,
  FMX.Controls,
  FMX.Controls.Presentation,
  FMX.StdCtrls,
  FMX.Types,
  Soft4You.FMX.Controls.Popover;

type
  // A frame with no header: it shows which control the popover was opened for
  TInfoFrame = class(TS4YPopoverFrame)
    InfoLabel: TLabel;
  protected
    procedure DoPopoverShow; override;
  end;

implementation

{$R *.fmx}

procedure TInfoFrame.DoPopoverShow;
begin
  inherited;

  // The popover is opened in the same way for several buttons: the frame tells which one
  if Target is TButton then
  begin
    InfoLabel.Text := 'Opened next to "' + TButton(Target).Text + '". The same popover serves all the info buttons.';
  end;
end;

end.
