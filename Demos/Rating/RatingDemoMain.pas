unit RatingDemoMain;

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
  FMX.EditBox,
  FMX.SpinBox,
  FMX.ListBox,
  FMX.Layouts,
  Soft4You.FMX.Controls.Rating;

type
  TRatingDemoForm = class(TForm)
    DemoLayout: TLayout;
    DemoRating: TS4YRating;
    ValueResultLabel: TLabel;
    RandomButton: TButton;
    ClearButton: TButton;
    ProductsLabel: TLabel;
    ProductALabel: TLabel;
    ProductARating: TS4YRating;
    ProductACountLabel: TLabel;
    ProductBLabel: TLabel;
    ProductBRating: TS4YRating;
    ProductBCountLabel: TLabel;
    ProductCLabel: TLabel;
    ProductCRating: TS4YRating;
    ProductCCountLabel: TLabel;
    LargeLabel: TLabel;
    LargeRating: TS4YRating;
    HintLabel: TLabel;
    SettingsPanel: TPanel;
    ValueLabel: TLabel;
    ValueSpinBox: TSpinBox;
    MaxValueLabel: TLabel;
    MaxValueSpinBox: TSpinBox;
    StepLabel: TLabel;
    StepComboBox: TComboBox;
    StarSizeLabel: TLabel;
    StarSizeSpinBox: TSpinBox;
    SpacingLabel: TLabel;
    SpacingSpinBox: TSpinBox;
    AnimationLabel: TLabel;
    AnimationSpinBox: TSpinBox;
    ColorsLabel: TLabel;
    ColorsComboBox: TComboBox;
    AllowClearCheckBox: TCheckBox;
    ReadOnlyCheckBox: TCheckBox;
    procedure AllowClearCheckBoxChange(Sender: TObject);
    procedure AnimationSpinBoxChange(Sender: TObject);
    procedure ClearButtonClick(Sender: TObject);
    procedure ColorsComboBoxChange(Sender: TObject);
    procedure DemoRatingChange(Sender: TObject);
    procedure MaxValueSpinBoxChange(Sender: TObject);
    procedure RandomButtonClick(Sender: TObject);
    procedure ReadOnlyCheckBoxChange(Sender: TObject);
    procedure SpacingSpinBoxChange(Sender: TObject);
    procedure StarSizeSpinBoxChange(Sender: TObject);
    procedure StepComboBoxChange(Sender: TObject);
    procedure ValueSpinBoxChange(Sender: TObject);
  end;

var
  RatingDemoForm: TRatingDemoForm;

implementation

{$R *.fmx}

const
  C_STEPS: array[0..3] of Single = (1, 0.5, 0.1, 0);

procedure TRatingDemoForm.AllowClearCheckBoxChange(Sender: TObject);
begin
  DemoRating.AllowClear := AllowClearCheckBox.IsChecked;
end;

procedure TRatingDemoForm.AnimationSpinBoxChange(Sender: TObject);
begin
  DemoRating.AnimationDuration := Round(AnimationSpinBox.Value);
end;

procedure TRatingDemoForm.ClearButtonClick(Sender: TObject);
begin
  DemoRating.Value := 0;
end;

procedure TRatingDemoForm.ColorsComboBoxChange(Sender: TObject);
begin
  case ColorsComboBox.ItemIndex of
    1:
      begin
        DemoRating.FilledColor := $FF2E9E5B;
        DemoRating.EmptyColor := $FFC9E4D3;
      end;
    2:
      begin
        DemoRating.FilledColor := $FFD6336C;
        DemoRating.EmptyColor := $FFF3C9D8;
      end;
  else
    // Null: the colors of the style
    DemoRating.FilledColor := TAlphaColors.Null;
    DemoRating.EmptyColor := TAlphaColors.Null;
  end;
end;

procedure TRatingDemoForm.DemoRatingChange(Sender: TObject);
begin
  ValueResultLabel.Text := 'Value: ' + FormatFloat('0.####', DemoRating.Value);
end;

procedure TRatingDemoForm.MaxValueSpinBoxChange(Sender: TObject);
begin
  DemoRating.MaxValue := Round(MaxValueSpinBox.Value);
end;

procedure TRatingDemoForm.RandomButtonClick(Sender: TObject);
begin
  // The stars fill one after the other up to the new value
  DemoRating.Value := Random(Round(DemoRating.MaxValue * 100) + 1) / 100;
end;

procedure TRatingDemoForm.ReadOnlyCheckBoxChange(Sender: TObject);
begin
  DemoRating.ReadOnly := ReadOnlyCheckBox.IsChecked;
end;

procedure TRatingDemoForm.SpacingSpinBoxChange(Sender: TObject);
begin
  DemoRating.Spacing := SpacingSpinBox.Value;
end;

procedure TRatingDemoForm.StarSizeSpinBoxChange(Sender: TObject);
begin
  DemoRating.StarSize := StarSizeSpinBox.Value;
end;

procedure TRatingDemoForm.StepComboBoxChange(Sender: TObject);
begin
  DemoRating.Step := C_STEPS[StepComboBox.ItemIndex];
end;

procedure TRatingDemoForm.ValueSpinBoxChange(Sender: TObject);
begin
  DemoRating.Value := ValueSpinBox.Value;
end;

end.
