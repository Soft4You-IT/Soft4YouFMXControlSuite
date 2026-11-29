unit PopoverDemoFilter;

interface

uses
  System.Classes,
  FMX.Controls,
  FMX.Controls.Presentation,
  FMX.ListBox,
  FMX.StdCtrls,
  FMX.Types,
  Soft4You.FMX.Controls.Popover;

type
  // A frame of the application: it is designed in the designer of the frames, and its ancestor is the base of the popover
  TFilterFrame = class(TS4YPopoverFrame)
    ActiveCheckBox: TCheckBox;
    CategoryLabel: TLabel;
    CategoryComboBox: TComboBox;
    ApplyButton: TButton;
    ClearButton: TButton;
    procedure ApplyButtonClick(Sender: TObject);
    procedure ClearButtonClick(Sender: TObject);
  end;

implementation

{$R *.fmx}

procedure TFilterFrame.ApplyButtonClick(Sender: TObject);
begin
  // The frame closes the popover that shows it
  ClosePopover;
end;

procedure TFilterFrame.ClearButtonClick(Sender: TObject);
begin
  ActiveCheckBox.IsChecked := False;
  CategoryComboBox.ItemIndex := 0;
end;

end.
