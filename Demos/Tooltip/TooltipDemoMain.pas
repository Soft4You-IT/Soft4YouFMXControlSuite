unit TooltipDemoMain;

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
  FMX.Edit,
  FMX.EditBox,
  FMX.Memo,
  FMX.Memo.Types,
  FMX.ScrollBox,
  FMX.SpinBox,
  FMX.ListBox,
  FMX.Layouts,
  Soft4You.FMX.Controls.Tooltip,
  Soft4You.FMX.Controls.Tooltip.Types;

type
  TTooltipDemoForm = class(TForm)
    DemoTooltip: TS4YTooltip;
    DemoLayout: TLayout;
    SaveButton: TButton;
    TextOnlyButton: TButton;
    OpenButton: TButton;
    NotesMemo: TMemo;
    LongButton: TButton;
    NameEdit: TEdit;
    NoHintButton: TButton;
    StatusLabel: TLabel;
    HintLabel: TLabel;
    BottomButton: TButton;
    RightButton: TButton;
    SettingsPanel: TPanel;
    ActiveCheckBox: TCheckBox;
    AnimatedCheckBox: TCheckBox;
    ShowArrowCheckBox: TCheckBox;
    PlacementLabel: TLabel;
    PlacementComboBox: TComboBox;
    AnchorLabel: TLabel;
    AnchorComboBox: TComboBox;
    ShowDelayLabel: TLabel;
    ShowDelaySpinBox: TSpinBox;
    AutoHideLabel: TLabel;
    AutoHideSpinBox: TSpinBox;
    MaxWidthLabel: TLabel;
    MaxWidthSpinBox: TSpinBox;
    procedure ActiveCheckBoxChange(Sender: TObject);
    procedure AnchorComboBoxChange(Sender: TObject);
    procedure AnimatedCheckBoxChange(Sender: TObject);
    procedure AutoHideSpinBoxChange(Sender: TObject);
    procedure DemoTooltipBeforeShow(Sender: TObject; const AControl: TControl; var ATitle, AText: string;
      var Allow: Boolean);
    procedure FormCreate(Sender: TObject);
    procedure MaxWidthSpinBoxChange(Sender: TObject);
    procedure PlacementComboBoxChange(Sender: TObject);
    procedure ShowArrowCheckBoxChange(Sender: TObject);
    procedure ShowDelaySpinBoxChange(Sender: TObject);
  end;

var
  TooltipDemoForm: TTooltipDemoForm;

implementation

{$R *.fmx}

const
  C_PLACEMENTS: array[0..4] of TS4YTooltipPlacement = (tplAuto, tplTop, tplBottom, tplLeft, tplRight);

procedure TTooltipDemoForm.ActiveCheckBoxChange(Sender: TObject);
begin
  DemoTooltip.Active := ActiveCheckBox.IsChecked;
end;

procedure TTooltipDemoForm.AnchorComboBoxChange(Sender: TObject);
begin
  if AnchorComboBox.ItemIndex = 1 then
  begin
    DemoTooltip.Anchor := tanCursor;
  end
  else
  begin
    DemoTooltip.Anchor := tanControl;
  end;
end;

procedure TTooltipDemoForm.AnimatedCheckBoxChange(Sender: TObject);
begin
  DemoTooltip.Animated := AnimatedCheckBox.IsChecked;
end;

procedure TTooltipDemoForm.AutoHideSpinBoxChange(Sender: TObject);
begin
  DemoTooltip.AutoHideDelay := Round(AutoHideSpinBox.Value);
end;

procedure TTooltipDemoForm.DemoTooltipBeforeShow(Sender: TObject; const AControl: TControl; var ATitle, AText: string;
  var Allow: Boolean);
begin
  StatusLabel.Text := 'The tooltip of the last control that showed one: ' + AControl.Name;
end;

procedure TTooltipDemoForm.FormCreate(Sender: TObject);
begin
  // The delay of the platform, that the tooltip takes by itself
  ShowDelaySpinBox.Value := DemoTooltip.ShowDelay;
end;

procedure TTooltipDemoForm.MaxWidthSpinBoxChange(Sender: TObject);
begin
  DemoTooltip.MaxWidth := Round(MaxWidthSpinBox.Value);
end;

procedure TTooltipDemoForm.PlacementComboBoxChange(Sender: TObject);
begin
  DemoTooltip.Placement := C_PLACEMENTS[PlacementComboBox.ItemIndex];
end;

procedure TTooltipDemoForm.ShowArrowCheckBoxChange(Sender: TObject);
begin
  DemoTooltip.ShowArrow := ShowArrowCheckBox.IsChecked;
end;

procedure TTooltipDemoForm.ShowDelaySpinBoxChange(Sender: TObject);
begin
  DemoTooltip.ShowDelay := Round(ShowDelaySpinBox.Value);
end;

end.
