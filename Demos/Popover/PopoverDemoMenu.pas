unit PopoverDemoMenu;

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
  // A menu of choices: each button remembers its text and closes the popover
  TMenuFrame = class(TFrame, IS4YPopoverContent)
    CopyButton: TButton;
    PasteButton: TButton;
    SelectAllButton: TButton;
    procedure ChoiceButtonClick(Sender: TObject);
  strict private
    FChoice: string;
    FPopover: TS4YPopover;
  public
    procedure PopoverClosed(const AReason: TS4YPopoverCloseReason);
    procedure PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
    procedure PopoverShown(const APopover: TS4YPopover);

    /// <summary>The text of the button that the user pressed.</summary>
    property Choice: string read FChoice;
  end;

implementation

{$R *.fmx}

procedure TMenuFrame.ChoiceButtonClick(Sender: TObject);
begin
  FChoice := TButton(Sender).Text;
  FPopover.Close;
end;

procedure TMenuFrame.PopoverClosed(const AReason: TS4YPopoverCloseReason);
begin
end;

procedure TMenuFrame.PopoverClosing(const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
begin
end;

procedure TMenuFrame.PopoverShown(const APopover: TS4YPopover);
begin
  FPopover := APopover;
end;

end.
