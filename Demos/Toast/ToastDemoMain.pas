unit ToastDemoMain;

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
  FMX.SpinBox,
  FMX.ListBox,
  FMX.Layouts,
  Soft4You.FMX.Controls.Toast,
  Soft4You.FMX.Controls.Toast.Types;

type
  TToastDemoForm = class(TForm)
    DemoToast: TS4YToast;
    DemoLayout: TLayout;
    ShowButton: TButton;
    QueueButton: TButton;
    LongButton: TButton;
    StickyButton: TButton;
    NotifyButton: TButton;
    CloseAllButton: TButton;
    ClosedLabel: TLabel;
    HintLabel: TLabel;
    SettingsPanel: TPanel;
    MessageLabel: TLabel;
    MessageEdit: TEdit;
    PositionLabel: TLabel;
    PositionComboBox: TComboBox;
    DurationLabel: TLabel;
    DurationSpinBox: TSpinBox;
    MaxVisibleLabel: TLabel;
    MaxVisibleSpinBox: TSpinBox;
    WidthLabel: TLabel;
    WidthSpinBox: TSpinBox;
    MarginLabel: TLabel;
    MarginSpinBox: TSpinBox;
    AnimationLabel: TLabel;
    AnimationSpinBox: TSpinBox;
    PauseCheckBox: TCheckBox;
    procedure AnimationSpinBoxChange(Sender: TObject);
    procedure CloseAllButtonClick(Sender: TObject);
    procedure DemoToastClose(Sender: TObject; const AMessage: string);
    procedure DurationSpinBoxChange(Sender: TObject);
    procedure LongButtonClick(Sender: TObject);
    procedure MarginSpinBoxChange(Sender: TObject);
    procedure MaxVisibleSpinBoxChange(Sender: TObject);
    procedure NotifyButtonClick(Sender: TObject);
    procedure PauseCheckBoxChange(Sender: TObject);
    procedure PositionComboBoxChange(Sender: TObject);
    procedure QueueButtonClick(Sender: TObject);
    procedure ShowButtonClick(Sender: TObject);
    procedure StickyButtonClick(Sender: TObject);
    procedure WidthSpinBoxChange(Sender: TObject);
  private
    FCount: Integer;
  end;

var
  ToastDemoForm: TToastDemoForm;

implementation

{$R *.fmx}

const
  C_POSITIONS: array[0..5] of TS4YToastPosition = (tpAuto, tpTop, tpCenter, tpBottom, tpTopRight, tpBottomRight);

procedure TToastDemoForm.AnimationSpinBoxChange(Sender: TObject);
begin
  DemoToast.AnimationDuration := Round(AnimationSpinBox.Value);
end;

procedure TToastDemoForm.CloseAllButtonClick(Sender: TObject);
begin
  DemoToast.CloseAll;
end;

procedure TToastDemoForm.DemoToastClose(Sender: TObject; const AMessage: string);
begin
  ClosedLabel.Text := 'Gone: ' + AMessage;
end;

procedure TToastDemoForm.DurationSpinBoxChange(Sender: TObject);
begin
  DemoToast.Duration := Round(DurationSpinBox.Value);
end;

procedure TToastDemoForm.LongButtonClick(Sender: TObject);
begin
  DemoToast.Show('The export has finished: 1,248 rows were written to the file and 3 rows were skipped because they ' +
    'had no customer. Open the folder to see the report of the skipped rows.');
end;

procedure TToastDemoForm.MarginSpinBoxChange(Sender: TObject);
begin
  DemoToast.Margin := MarginSpinBox.Value;
end;

procedure TToastDemoForm.MaxVisibleSpinBoxChange(Sender: TObject);
begin
  DemoToast.MaxVisible := Round(MaxVisibleSpinBox.Value);
end;

procedure TToastDemoForm.NotifyButtonClick(Sender: TObject);
begin
  TS4YToast.Notify('Notified without a component: ' + MessageEdit.Text);
end;

procedure TToastDemoForm.PauseCheckBoxChange(Sender: TObject);
begin
  DemoToast.PauseOnHover := PauseCheckBox.IsChecked;
end;

procedure TToastDemoForm.PositionComboBoxChange(Sender: TObject);
begin
  DemoToast.Position := C_POSITIONS[PositionComboBox.ItemIndex];
end;

procedure TToastDemoForm.QueueButtonClick(Sender: TObject);
var
  LIndex: Integer;
begin
  for LIndex := 1 to 5 do
  begin
    Inc(FCount);
    DemoToast.Show(MessageEdit.Text + ' #' + IntToStr(FCount));
  end;
end;

procedure TToastDemoForm.ShowButtonClick(Sender: TObject);
begin
  DemoToast.Show(MessageEdit.Text);
end;

procedure TToastDemoForm.StickyButtonClick(Sender: TObject);
begin
  DemoToast.Show('This toast stays until it is tapped', 0);
end;

procedure TToastDemoForm.WidthSpinBoxChange(Sender: TObject);
begin
  DemoToast.Width := WidthSpinBox.Value;
end;

end.
