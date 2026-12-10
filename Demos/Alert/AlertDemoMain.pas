unit AlertDemoMain;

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
  Soft4You.FMX.Controls.Alert.Types,
  Soft4You.FMX.Controls.Alert;

type
  TAlertDemoForm = class(TForm)
    DemoLayout: TLayout;
    PlaygroundLabel: TLabel;
    DemoAlert: TS4YAlert;
    CommandsLayout: TLayout;
    CloseButton: TButton;
    ShowButton: TButton;
    EventLabel: TLabel;
    ExamplesLabel: TLabel;
    InformationAlert: TS4YAlert;
    WarningAlert: TS4YAlert;
    DangerAlert: TS4YAlert;
    SuccessAlert: TS4YAlert;
    FilledInformationAlert: TS4YAlert;
    FilledDangerAlert: TS4YAlert;
    RestoreButton: TButton;
    SettingsPanel: TPanel;
    KindLabel: TLabel;
    KindComboBox: TComboBox;
    VariantLabel: TLabel;
    VariantComboBox: TComboBox;
    TitleLabel: TLabel;
    TitleEdit: TEdit;
    TextLabel: TLabel;
    TextEdit: TEdit;
    ActionTextLabel: TLabel;
    ActionTextEdit: TEdit;
    ActionPositionLabel: TLabel;
    ActionPositionComboBox: TComboBox;
    WidthLabel: TLabel;
    WidthSpinBox: TSpinBox;
    AnimationLabel: TLabel;
    AnimationSpinBox: TSpinBox;
    ClosableCheckBox: TCheckBox;
    ShowIconCheckBox: TCheckBox;
    KeepOpenCheckBox: TCheckBox;
    procedure ActionPositionComboBoxChange(Sender: TObject);
    procedure ActionTextEditChangeTracking(Sender: TObject);
    procedure AnimationSpinBoxChange(Sender: TObject);
    procedure ClosableCheckBoxChange(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure DemoAlertAction(Sender: TObject);
    procedure DemoAlertClose(Sender: TObject; var CanClose: Boolean);
    procedure ExampleAlertAction(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure KeepOpenCheckBoxChange(Sender: TObject);
    procedure KindComboBoxChange(Sender: TObject);
    procedure RestoreButtonClick(Sender: TObject);
    procedure ShowButtonClick(Sender: TObject);
    procedure ShowIconCheckBoxChange(Sender: TObject);
    procedure TextEditChangeTracking(Sender: TObject);
    procedure TitleEditChangeTracking(Sender: TObject);
    procedure VariantComboBoxChange(Sender: TObject);
    procedure WidthSpinBoxChange(Sender: TObject);
  private
    procedure ApplyWidth;
  end;

var
  AlertDemoForm: TAlertDemoForm;

implementation

{$R *.fmx}

uses
  System.Math;

procedure TAlertDemoForm.ActionPositionComboBoxChange(Sender: TObject);
begin
  DemoAlert.ActionPosition := TS4YAlertActionPosition(ActionPositionComboBox.ItemIndex);
end;

procedure TAlertDemoForm.ActionTextEditChangeTracking(Sender: TObject);
begin
  DemoAlert.ActionText := ActionTextEdit.Text;
end;

procedure TAlertDemoForm.AnimationSpinBoxChange(Sender: TObject);
begin
  DemoAlert.AnimationDuration := Round(AnimationSpinBox.Value);
end;

procedure TAlertDemoForm.ApplyWidth;
var
  LAvailable: Single;
begin
  // The alert is aligned to the top: a margin at the right makes it narrower, to see the action go below the text
  LAvailable := DemoLayout.Width - DemoLayout.Padding.Left - DemoLayout.Padding.Right;

  if WidthSpinBox.Value > 0 then
  begin
    DemoAlert.Margins.Right := Max(LAvailable - WidthSpinBox.Value, 0);
  end
  else
  begin
    DemoAlert.Margins.Right := 0;
  end;
end;

procedure TAlertDemoForm.ClosableCheckBoxChange(Sender: TObject);
begin
  DemoAlert.Closable := ClosableCheckBox.IsChecked;
end;

procedure TAlertDemoForm.CloseButtonClick(Sender: TObject);
begin
  DemoAlert.Close;
end;

procedure TAlertDemoForm.DemoAlertAction(Sender: TObject);
begin
  EventLabel.Text := 'OnAction: ' + DemoAlert.ActionText;
end;

procedure TAlertDemoForm.DemoAlertClose(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := not KeepOpenCheckBox.IsChecked;

  if CanClose then
  begin
    EventLabel.Text := 'OnClose: closed';
  end
  else
  begin
    EventLabel.Text := 'OnClose: kept open';
  end;
end;

procedure TAlertDemoForm.ExampleAlertAction(Sender: TObject);
begin
  EventLabel.Text := 'OnAction: ' + TS4YAlert(Sender).ActionText;
end;

procedure TAlertDemoForm.FormCreate(Sender: TObject);
begin
  ApplyWidth;
end;

procedure TAlertDemoForm.FormResize(Sender: TObject);
begin
  ApplyWidth;
end;

procedure TAlertDemoForm.KeepOpenCheckBoxChange(Sender: TObject);
begin
  EventLabel.Text := 'The events appear here';
end;

procedure TAlertDemoForm.KindComboBoxChange(Sender: TObject);
begin
  DemoAlert.Kind := TS4YAlertKind(KindComboBox.ItemIndex);
end;

procedure TAlertDemoForm.RestoreButtonClick(Sender: TObject);
begin
  // An alert that was closed is shown again with its height
  InformationAlert.Visible := True;
  WarningAlert.Visible := True;
  DangerAlert.Visible := True;
  SuccessAlert.Visible := True;
  FilledInformationAlert.Visible := True;
  FilledDangerAlert.Visible := True;
end;

procedure TAlertDemoForm.ShowButtonClick(Sender: TObject);
begin
  DemoAlert.Visible := True;
end;

procedure TAlertDemoForm.ShowIconCheckBoxChange(Sender: TObject);
begin
  DemoAlert.ShowIcon := ShowIconCheckBox.IsChecked;
end;

procedure TAlertDemoForm.TextEditChangeTracking(Sender: TObject);
begin
  DemoAlert.Text := TextEdit.Text;
end;

procedure TAlertDemoForm.TitleEditChangeTracking(Sender: TObject);
begin
  DemoAlert.Title := TitleEdit.Text;
end;

procedure TAlertDemoForm.VariantComboBoxChange(Sender: TObject);
begin
  DemoAlert.Variant := TS4YAlertVariant(VariantComboBox.ItemIndex);
end;

procedure TAlertDemoForm.WidthSpinBoxChange(Sender: TObject);
begin
  ApplyWidth;
end;

end.
