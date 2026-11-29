unit PopoverDemoMenu;

interface

uses
  System.Classes,
  FMX.Controls,
  FMX.Controls.Presentation,
  FMX.StdCtrls,
  FMX.Types,
  Soft4You.FMX.Controls.Popover;

type
  // A menu of choices: each button remembers its text and closes the popover
  TMenuFrame = class(TS4YPopoverFrame)
    CopyButton: TButton;
    PasteButton: TButton;
    SelectAllButton: TButton;
    procedure ChoiceButtonClick(Sender: TObject);
  strict private
    FChoice: string;
  public
    /// <summary>The text of the button that the user pressed.</summary>
    property Choice: string read FChoice;
  end;

implementation

{$R *.fmx}

procedure TMenuFrame.ChoiceButtonClick(Sender: TObject);
begin
  FChoice := TButton(Sender).Text;
  ClosePopover;
end;

end.
