unit PopoverDemoFilter;

interface

uses
  System.Classes,
  FMX.Controls,
  FMX.Forms,
  FMX.Controls.Presentation,
  FMX.ListBox,
  FMX.StdCtrls,
  FMX.Types,
  Soft4You.FMX.Controls.Popover,
  Soft4You.FMX.Controls.Popover.Types;

type
  // A frame of the application: an ordinary frame, designed in the designer of the frames. It implements the interface to know the popover and close it
  TFilterFrame = class(TFrame, IS4YPopoverContent)
    ActiveCheckBox: TCheckBox;
    CategoryLabel: TLabel;
    CategoryComboBox: TComboBox;
    ApplyButton: TButton;
    ClearButton: TButton;
    procedure ApplyButtonClick(Sender: TObject);
    procedure ClearButtonClick(Sender: TObject);
  strict private
    FPopover: TS4YPopover;
  public
    procedure PopoverClosed(const AReason: TS4YPopoverCloseReason);
    procedure PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
    procedure PopoverShown(const APopover: TS4YPopover);
  end;

implementation

{$R *.fmx}

procedure TFilterFrame.ApplyButtonClick(Sender: TObject);
begin
  // The frame closes the popover that shows it
  FPopover.Close;
end;

procedure TFilterFrame.ClearButtonClick(Sender: TObject);
begin
  ActiveCheckBox.IsChecked := False;
  CategoryComboBox.ItemIndex := 0;
end;

procedure TFilterFrame.PopoverClosed(const AReason: TS4YPopoverCloseReason);
begin
  FPopover := nil;
end;

procedure TFilterFrame.PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
begin
end;

procedure TFilterFrame.PopoverShown(const APopover: TS4YPopover);
begin
  FPopover := APopover;
end;

end.
