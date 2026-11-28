unit SnackbarDemoMain;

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
  Soft4You.FMX.Controls.Snackbar,
  Soft4You.FMX.Controls.Snackbar.Types,
  Soft4You.FMX.Controls.Toast.Types;

type
  TSnackbarDemoForm = class(TForm)
    DemoSnackbar: TS4YSnackbar;
    DemoLayout: TLayout;
    ShowButton: TButton;
    KindsButton: TButton;
    QueueButton: TButton;
    LongButton: TButton;
    SavingButton: TButton;
    DoneButton: TButton;
    NotifyButton: TButton;
    CloseAllButton: TButton;
    ActionResultLabel: TLabel;
    ClosedLabel: TLabel;
    HintLabel: TLabel;
    SettingsPanel: TPanel;
    MessageLabel: TLabel;
    MessageEdit: TEdit;
    KindLabel: TLabel;
    KindComboBox: TComboBox;
    ActionLabel: TLabel;
    ActionEdit: TEdit;
    PositionLabel: TLabel;
    PositionComboBox: TComboBox;
    CloseButtonLabel: TLabel;
    CloseButtonComboBox: TComboBox;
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
    procedure CloseButtonComboBoxChange(Sender: TObject);
    procedure DemoSnackbarAction(Sender: TObject; const AId: Integer);
    procedure DemoSnackbarClose(Sender: TObject; const AId: Integer; const AReason: TS4YToastCloseReason);
    procedure DoneButtonClick(Sender: TObject);
    procedure DurationSpinBoxChange(Sender: TObject);
    procedure KindsButtonClick(Sender: TObject);
    procedure LongButtonClick(Sender: TObject);
    procedure MarginSpinBoxChange(Sender: TObject);
    procedure MaxVisibleSpinBoxChange(Sender: TObject);
    procedure NotifyButtonClick(Sender: TObject);
    procedure PauseCheckBoxChange(Sender: TObject);
    procedure PositionComboBoxChange(Sender: TObject);
    procedure QueueButtonClick(Sender: TObject);
    procedure SavingButtonClick(Sender: TObject);
    procedure ShowButtonClick(Sender: TObject);
    procedure WidthSpinBoxChange(Sender: TObject);
  private
    FCount: Integer;
    FSavingId: Integer;

    procedure RestoreItem;
  end;

var
  SnackbarDemoForm: TSnackbarDemoForm;

implementation

{$R *.fmx}

const
  C_POSITIONS: array[0..5] of TS4YToastPosition = (tpAuto, tpTop, tpCenter, tpBottom, tpTopRight, tpBottomRight);
  C_CLOSE_BUTTONS: array[0..2] of TS4YSnackbarCloseButton = (sbcAuto, sbcShow, sbcHide);
  C_REASONS: array[TS4YToastCloseReason] of string = ('time was over', 'closed by the user', 'action pressed',
    'closed by the code');

procedure TSnackbarDemoForm.AnimationSpinBoxChange(Sender: TObject);
begin
  DemoSnackbar.AnimationDuration := Round(AnimationSpinBox.Value);
end;

procedure TSnackbarDemoForm.CloseAllButtonClick(Sender: TObject);
begin
  DemoSnackbar.CloseAll;
end;

procedure TSnackbarDemoForm.CloseButtonComboBoxChange(Sender: TObject);
begin
  DemoSnackbar.CloseButton := C_CLOSE_BUTTONS[CloseButtonComboBox.ItemIndex];
end;

procedure TSnackbarDemoForm.DemoSnackbarAction(Sender: TObject; const AId: Integer);
begin
  ActionResultLabel.Text := 'The action of message #' + IntToStr(AId) + ' was pressed';
end;

procedure TSnackbarDemoForm.DemoSnackbarClose(Sender: TObject; const AId: Integer; const AReason: TS4YToastCloseReason);
begin
  ClosedLabel.Text := 'Message #' + IntToStr(AId) + ' has gone: ' + C_REASONS[AReason];
end;

procedure TSnackbarDemoForm.DoneButtonClick(Sender: TObject);
begin
  // The id that Show returned closes the message that is still waiting for the work to end
  DemoSnackbar.Close(FSavingId);
  DemoSnackbar.Show('Saved', sbkSuccess);
end;

procedure TSnackbarDemoForm.DurationSpinBoxChange(Sender: TObject);
begin
  DemoSnackbar.Duration := Round(DurationSpinBox.Value);
end;

procedure TSnackbarDemoForm.KindsButtonClick(Sender: TObject);
begin
  DemoSnackbar.Show('Something happened', sbkInformation);
  DemoSnackbar.Show('The file was saved', sbkSuccess);
  DemoSnackbar.Show('The disk is almost full', sbkWarning);
  DemoSnackbar.Show('The connection was lost', sbkDanger, -1, 'Retry');
end;

procedure TSnackbarDemoForm.LongButtonClick(Sender: TObject);
begin
  DemoSnackbar.Show('The export has finished: 1,248 rows were written to the file and 3 rows were skipped because ' +
    'they had no customer. Open the folder to see the report of the skipped rows.', sbkWarning, -1, 'Open');
end;

procedure TSnackbarDemoForm.MarginSpinBoxChange(Sender: TObject);
begin
  DemoSnackbar.Margin := MarginSpinBox.Value;
end;

procedure TSnackbarDemoForm.MaxVisibleSpinBoxChange(Sender: TObject);
begin
  DemoSnackbar.MaxVisible := Round(MaxVisibleSpinBox.Value);
end;

procedure TSnackbarDemoForm.NotifyButtonClick(Sender: TObject);
begin
  TS4YSnackbar.Notify('Notified without a component: ' + MessageEdit.Text, TS4YSnackbarKind(KindComboBox.ItemIndex));
end;

procedure TSnackbarDemoForm.PauseCheckBoxChange(Sender: TObject);
begin
  DemoSnackbar.PauseOnHover := PauseCheckBox.IsChecked;
end;

procedure TSnackbarDemoForm.PositionComboBoxChange(Sender: TObject);
begin
  DemoSnackbar.Position := C_POSITIONS[PositionComboBox.ItemIndex];
end;

procedure TSnackbarDemoForm.QueueButtonClick(Sender: TObject);
var
  LIndex: Integer;
begin
  for LIndex := 1 to 5 do
  begin
    Inc(FCount);
    DemoSnackbar.Show(MessageEdit.Text + ' #' + IntToStr(FCount), TS4YSnackbarKind(KindComboBox.ItemIndex));
  end;
end;

procedure TSnackbarDemoForm.RestoreItem;
begin
  ActionResultLabel.Text := 'The code of the action ran: the item is restored';
end;

procedure TSnackbarDemoForm.SavingButtonClick(Sender: TObject);
begin
  FSavingId := DemoSnackbar.Show('Saving...', sbkInformation, 0);
end;

procedure TSnackbarDemoForm.ShowButtonClick(Sender: TObject);
begin
  // The action is a procedure that runs when the user presses it; an empty text means no action
  if ActionEdit.Text = '' then
  begin
    DemoSnackbar.Show(MessageEdit.Text, TS4YSnackbarKind(KindComboBox.ItemIndex));
  end
  else
  begin
    DemoSnackbar.Show(MessageEdit.Text, TS4YSnackbarKind(KindComboBox.ItemIndex), -1, ActionEdit.Text,
      procedure
      begin
        RestoreItem;
      end);
  end;
end;

procedure TSnackbarDemoForm.WidthSpinBoxChange(Sender: TObject);
begin
  DemoSnackbar.Width := WidthSpinBox.Value;
end;

end.
