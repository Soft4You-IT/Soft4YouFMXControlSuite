unit MobileGalleryPopoverFrame;

interface

uses
  System.Classes,
  FMX.Controls,
  FMX.Controls.Presentation,
  FMX.Forms,
  FMX.StdCtrls,
  FMX.Types,
  Soft4You.FMX.Controls.Popover,
  Soft4You.FMX.Controls.Popover.Types;

type
  // The frame of the popovers of the gallery: an ordinary frame that implements the interface to close the popover
  TGalleryPopoverFrame = class(TFrame, IS4YPopoverContent)
    InfoLabel: TLabel;
    OptionCheckBox: TCheckBox;
    DoneButton: TButton;
    procedure DoneButtonClick(Sender: TObject);
  strict private
    FPopover: TS4YPopover;
  public
    procedure PopoverClosed(const AReason: TS4YPopoverCloseReason);
    procedure PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
    procedure PopoverShown(const APopover: TS4YPopover);
  end;

implementation

{$R *.fmx}

procedure TGalleryPopoverFrame.DoneButtonClick(Sender: TObject);
begin
  FPopover.Close;
end;

procedure TGalleryPopoverFrame.PopoverClosed(const AReason: TS4YPopoverCloseReason);
begin
end;

procedure TGalleryPopoverFrame.PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
begin
end;

procedure TGalleryPopoverFrame.PopoverShown(const APopover: TS4YPopover);
begin
  FPopover := APopover;

  // The same frame serves for several controls: it tells which one opened the popover
  if APopover.Target is TButton then
  begin
    InfoLabel.Text := 'Opened next to "' + TButton(APopover.Target).Text + '".';
  end
  else
  begin
    InfoLabel.Text := 'Opened at the point you touched.';
  end;
end;

end.
