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
  System.Generics.Collections,
  Data.Bind.Components,
  Data.Bind.ObjectScope,
  Fmx.Bind.Editors,
  Soft4You.FMX.Controls.Rating, FMX.Edit;

type
  // A product of the list that the rating is bound to
  TDemoProduct = class
  private
    FName: string;
    FStars: Single;
  public
    constructor Create(const AName: string; const AStars: Single);

    property Name: string read FName write FName;
    property Stars: Single read FStars write FStars;
  end;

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
    BoundLabel: TLabel;
    BoundNameLabel: TLabel;
    BoundRating: TS4YRating;
    PriorButton: TButton;
    NextButton: TButton;
    BoundResultLabel: TLabel;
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
    AnimatedCheckBox: TCheckBox;
    procedure AllowClearCheckBoxChange(Sender: TObject);
    procedure AnimatedCheckBoxChange(Sender: TObject);
    procedure AnimationSpinBoxChange(Sender: TObject);
    procedure ClearButtonClick(Sender: TObject);
    procedure ColorsComboBoxChange(Sender: TObject);
    procedure DemoRatingChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure MaxValueSpinBoxChange(Sender: TObject);
    procedure NextButtonClick(Sender: TObject);
    procedure PriorButtonClick(Sender: TObject);
    procedure RandomButtonClick(Sender: TObject);
    procedure ReadOnlyCheckBoxChange(Sender: TObject);
    procedure SpacingSpinBoxChange(Sender: TObject);
    procedure StarSizeSpinBoxChange(Sender: TObject);
    procedure StepComboBoxChange(Sender: TObject);
    procedure ValueSpinBoxChange(Sender: TObject);
  private
    FBindings: TBindingsList;
    FProducts: TObjectList<TDemoProduct>;
    FSource: TAdapterBindSource;
  end;

var
  RatingDemoForm: TRatingDemoForm;

implementation

{$R *.fmx}

const
  C_STEPS: array[0..3] of Single = (1, 0.5, 0.1, 0);

{ TDemoProduct }

constructor TDemoProduct.Create(const AName: string; const AStars: Single);
begin
  inherited Create;

  FName := AName;
  FStars := AStars;
end;

{ TRatingDemoForm }

procedure TRatingDemoForm.AllowClearCheckBoxChange(Sender: TObject);
begin
  DemoRating.AllowClear := AllowClearCheckBox.IsChecked;
end;

procedure TRatingDemoForm.AnimatedCheckBoxChange(Sender: TObject);
begin
  DemoRating.Animated := AnimatedCheckBox.IsChecked;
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

procedure TRatingDemoForm.FormCreate(Sender: TObject);
var
  LNameLink: TLinkPropertyToField;
  LRatingLink: TLinkControlToField;
begin
  // A list of objects as the data: the label shows the name and the rating the stars, and the rating changes them
  FProducts := TObjectList<TDemoProduct>.Create(True);
  FProducts.Add(TDemoProduct.Create('Desk lamp', 4.3));
  FProducts.Add(TDemoProduct.Create('Chair', 3.75));
  FProducts.Add(TDemoProduct.Create('Notebook', 4.9));

  FSource := TAdapterBindSource.Create(Self);
  FSource.Adapter := TListBindSourceAdapter<TDemoProduct>.Create(Self, FProducts, False);
  FSource.Active := True;

  FBindings := TBindingsList.Create(Self);

  LNameLink := TLinkPropertyToField.Create(Self);
  LNameLink.Category := 'Quick Bindings';
  LNameLink.DataSource := FSource;
  LNameLink.FieldName := 'Name';
  LNameLink.Component := BoundNameLabel;
  LNameLink.ComponentProperty := 'Text';
  LNameLink.Active := True;

  LRatingLink := TLinkControlToField.Create(Self);
  LRatingLink.Category := 'Quick Bindings';
  LRatingLink.DataSource := FSource;
  LRatingLink.FieldName := 'Stars';
  LRatingLink.Control := BoundRating;
  // The field takes every change of the rating at once
  LRatingLink.Track := True;
  LRatingLink.Active := True;
end;

procedure TRatingDemoForm.FormDestroy(Sender: TObject);
begin
  FProducts.Free;
end;

procedure TRatingDemoForm.MaxValueSpinBoxChange(Sender: TObject);
begin
  DemoRating.MaxValue := Round(MaxValueSpinBox.Value);
end;

procedure TRatingDemoForm.NextButtonClick(Sender: TObject);
begin
  // The change of the rating puts the source in edit mode: it is posted before moving to another record
  if FSource.Editing then
  begin
    FSource.Post;
  end;

  FSource.Next;
  BoundResultLabel.Text := 'Stars of the list: ' + FormatFloat('0.##', FProducts[FSource.ItemIndex].Stars);
end;

procedure TRatingDemoForm.PriorButtonClick(Sender: TObject);
begin
  if FSource.Editing then
  begin
    FSource.Post;
  end;

  FSource.Prior;
  BoundResultLabel.Text := 'Stars of the list: ' + FormatFloat('0.##', FProducts[FSource.ItemIndex].Stars);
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
