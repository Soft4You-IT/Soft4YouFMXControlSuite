unit PopoverDemoMain;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  FMX.Types,
  FMX.Controls,
  FMX.Forms,
  FMX.Controls.Presentation,
  FMX.StdCtrls,
  FMX.ListBox,
  FMX.Layouts,
  Soft4You.FMX.Controls.Popover,
  Soft4You.FMX.Controls.Popover.Types,
  Soft4You.FMX.Controls.Tooltip.Types;

type
  TPopoverDemoForm = class(TForm)
    FilterPopover: TS4YPopover;
    InfoPopover: TS4YPopover;
    MenuPopover: TS4YPopover;
    DemoLayout: TLayout;
    FilterButton: TButton;
    InfoButton1: TButton;
    InfoButton2: TButton;
    InfoButton3: TButton;
    ContextPanel: TPanel;
    ContextLabel: TLabel;
    StatusLabel: TLabel;
    HintLabel: TLabel;
    RightButton: TButton;
    BottomButton: TButton;
    SettingsPanel: TPanel;
    PlacementLabel: TLabel;
    PlacementComboBox: TComboBox;
    ShowArrowCheckBox: TCheckBox;
    AnimatedCheckBox: TCheckBox;
    CloseOnOutsideClickCheckBox: TCheckBox;
    CacheContentCheckBox: TCheckBox;
    procedure AnimatedCheckBoxChange(Sender: TObject);
    procedure CacheContentCheckBoxChange(Sender: TObject);
    procedure CloseOnOutsideClickCheckBoxChange(Sender: TObject);
    procedure FilterButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure InfoButtonClick(Sender: TObject);
    procedure MenuPopoverClose(Sender: TObject; const AReason: TS4YPopoverCloseReason);
    procedure ContextPanelMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
    procedure PlacementComboBoxChange(Sender: TObject);
    procedure PopoverClose(Sender: TObject; const AReason: TS4YPopoverCloseReason);
    procedure ShowArrowCheckBoxChange(Sender: TObject);
  private
    // Applies a setting to the three popovers
    procedure ForEachPopover(const AProc: TProc<TS4YPopover>);
  end;

var
  PopoverDemoForm: TPopoverDemoForm;

implementation

{$R *.fmx}

uses
  PopoverDemoFilter,
  PopoverDemoInfo,
  PopoverDemoMenu;

const
  C_PLACEMENTS: array[0..4] of TS4YTooltipPlacement = (tplAuto, tplTop, tplBottom, tplLeft, tplRight);
  C_REASONS: array[TS4YPopoverCloseReason] of string = ('the code', 'a click outside', 'Esc', 'the close button',
    'another popover');

procedure TPopoverDemoForm.AnimatedCheckBoxChange(Sender: TObject);
begin
  ForEachPopover(
    procedure(APopover: TS4YPopover)
    begin
      APopover.Animated := AnimatedCheckBox.IsChecked;
    end);
end;

procedure TPopoverDemoForm.CacheContentCheckBoxChange(Sender: TObject);
begin
  ForEachPopover(
    procedure(APopover: TS4YPopover)
    begin
      APopover.CacheContent := CacheContentCheckBox.IsChecked;
    end);
end;

procedure TPopoverDemoForm.CloseOnOutsideClickCheckBoxChange(Sender: TObject);
begin
  ForEachPopover(
    procedure(APopover: TS4YPopover)
    begin
      APopover.CloseOnOutsideClick := CloseOnOutsideClickCheckBox.IsChecked;
    end);
end;

procedure TPopoverDemoForm.FilterButtonClick(Sender: TObject);
begin
  FilterPopover.Toggle(FilterButton);
end;

procedure TPopoverDemoForm.ForEachPopover(const AProc: TProc<TS4YPopover>);
begin
  AProc(FilterPopover);
  AProc(InfoPopover);
  AProc(MenuPopover);
end;

procedure TPopoverDemoForm.FormCreate(Sender: TObject);
begin
  // The frame that each popover shows: frames of the application, derived from the base of the popover
  FilterPopover.ContentClass := TFilterFrame;
  InfoPopover.ContentClass := TInfoFrame;
  MenuPopover.ContentClass := TMenuFrame;
end;

procedure TPopoverDemoForm.InfoButtonClick(Sender: TObject);
begin
  // One popover for several buttons: it opens next to the one that was pressed
  InfoPopover.Open(TControl(Sender));
end;

procedure TPopoverDemoForm.MenuPopoverClose(Sender: TObject; const AReason: TS4YPopoverCloseReason);
begin
  if AReason = pcrCode then
  begin
    StatusLabel.Text := 'The menu closed with the choice: ' + (MenuPopover.Content as TMenuFrame).Choice;
  end
  else
  begin
    StatusLabel.Text := 'The menu closed by ' + C_REASONS[AReason];
  end;
end;

procedure TPopoverDemoForm.ContextPanelMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
var
  LPoint: TPointF;
begin
  if Button = TMouseButton.mbRight then
  begin
    // The point of the click in the coordinates of the form
    LPoint := ContextPanel.LocalToAbsolute(TPointF.Create(X, Y));
    MenuPopover.OpenAt(Self, LPoint);
  end;
end;

procedure TPopoverDemoForm.PlacementComboBoxChange(Sender: TObject);
begin
  ForEachPopover(
    procedure(APopover: TS4YPopover)
    begin
      APopover.Placement := C_PLACEMENTS[PlacementComboBox.ItemIndex];
    end);
end;

procedure TPopoverDemoForm.PopoverClose(Sender: TObject; const AReason: TS4YPopoverCloseReason);
begin
  StatusLabel.Text := 'The last popover closed by ' + C_REASONS[AReason];
end;

procedure TPopoverDemoForm.ShowArrowCheckBoxChange(Sender: TObject);
begin
  ForEachPopover(
    procedure(APopover: TS4YPopover)
    begin
      APopover.ShowArrow := ShowArrowCheckBox.IsChecked;
    end);
end;

end.
