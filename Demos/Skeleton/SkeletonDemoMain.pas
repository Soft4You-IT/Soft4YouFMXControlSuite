unit SkeletonDemoMain;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  FMX.Types,
  FMX.Controls,
  FMX.Forms,
  FMX.Graphics,
  FMX.Controls.Presentation,
  FMX.StdCtrls,
  FMX.Objects,
  FMX.EditBox,
  FMX.SpinBox,
  FMX.ListBox,
  FMX.Layouts,
  Soft4You.FMX.Controls.Skeleton,
  Soft4You.FMX.Controls.Skeleton.Types;

type
  TSkeletonDemoForm = class(TForm)
    DemoSkeleton: TS4YSkeleton;
    LoadTimer: TTimer;
    DemoLayout: TLayout;
    LoadButton: TButton;
    ProfilePanel: TLayout;
    AvatarCircle: TCircle;
    NameLabel: TLabel;
    RoleLabel: TLabel;
    DescriptionLabel: TLabel;
    PhotoRectangle: TRectangle;
    DetailsLayout: TLayout;
    OrdersLabel: TLabel;
    LastOrderLabel: TLabel;
    CityLabel: TLabel;
    MessageButton: TButton;
    FollowButton: TButton;
    HintLabel: TLabel;
    SettingsPanel: TPanel;
    AnimationLabel: TLabel;
    AnimationComboBox: TComboBox;
    DirectionLabel: TLabel;
    DirectionComboBox: TComboBox;
    DurationLabel: TLabel;
    DurationSpinBox: TSpinBox;
    CornerRadiusLabel: TLabel;
    CornerRadiusSpinBox: TSpinBox;
    LineHeightLabel: TLabel;
    LineHeightSpinBox: TSpinBox;
    LastLineLabel: TLabel;
    LastLineSpinBox: TSpinBox;
    OpacityLabel: TLabel;
    OpacitySpinBox: TSpinBox;
    ColorsLabel: TLabel;
    ColorsComboBox: TComboBox;
    ActiveCheckBox: TCheckBox;
    BlockInputCheckBox: TCheckBox;
    DarkCheckBox: TCheckBox;
    procedure ActiveCheckBoxChange(Sender: TObject);
    procedure AnimationComboBoxChange(Sender: TObject);
    procedure BlockInputCheckBoxChange(Sender: TObject);
    procedure ColorsComboBoxChange(Sender: TObject);
    procedure CornerRadiusSpinBoxChange(Sender: TObject);
    procedure DarkCheckBoxChange(Sender: TObject);
    procedure DirectionComboBoxChange(Sender: TObject);
    procedure DurationSpinBoxChange(Sender: TObject);
    procedure LastLineSpinBoxChange(Sender: TObject);
    procedure LineHeightSpinBoxChange(Sender: TObject);
    procedure LoadButtonClick(Sender: TObject);
    procedure LoadTimerTimer(Sender: TObject);
    procedure OpacitySpinBoxChange(Sender: TObject);
  private
    procedure SetTextColor(const AParent: TFmxObject; const AColor: TAlphaColor);
  end;

var
  SkeletonDemoForm: TSkeletonDemoForm;

implementation

{$R *.fmx}

procedure TSkeletonDemoForm.ActiveCheckBoxChange(Sender: TObject);
begin
  DemoSkeleton.Active := ActiveCheckBox.IsChecked;
end;

procedure TSkeletonDemoForm.AnimationComboBoxChange(Sender: TObject);
begin
  DemoSkeleton.Animation := TS4YSkeletonAnimation(AnimationComboBox.ItemIndex);
end;

procedure TSkeletonDemoForm.BlockInputCheckBoxChange(Sender: TObject);
begin
  DemoSkeleton.BlockInput := BlockInputCheckBox.IsChecked;
end;

procedure TSkeletonDemoForm.ColorsComboBoxChange(Sender: TObject);
begin
  case ColorsComboBox.ItemIndex of
    1:
      begin
        DemoSkeleton.BaseColor := $FFBBD6F5;
        DemoSkeleton.HighlightColor := $FFE8F2FF;
      end;
    2:
      begin
        DemoSkeleton.BaseColor := $FFF5BBD6;
        DemoSkeleton.HighlightColor := $FFFFE8F2;
      end;
  else
    // Null: the colors that fit the background
    DemoSkeleton.BaseColor := TAlphaColors.Null;
    DemoSkeleton.HighlightColor := TAlphaColors.Null;
  end;
end;

procedure TSkeletonDemoForm.CornerRadiusSpinBoxChange(Sender: TObject);
begin
  DemoSkeleton.CornerRadius := Round(CornerRadiusSpinBox.Value);
end;

procedure TSkeletonDemoForm.DarkCheckBoxChange(Sender: TObject);
begin
  // The form gets a fill of its own, so that the skeleton finds the color of the background
  if DarkCheckBox.IsChecked then
  begin
    Fill.Kind := TBrushKind.Solid;
    Fill.Color := $FF202124;
    SetTextColor(DemoLayout, TAlphaColors.White);
  end
  else
  begin
    Fill.Kind := TBrushKind.None;
    SetTextColor(DemoLayout, TAlphaColors.Black);
  end;

  // The colors are chosen when the skeleton starts
  if DemoSkeleton.Active then
  begin
    DemoSkeleton.Active := False;
    DemoSkeleton.Active := True;
  end;
end;

procedure TSkeletonDemoForm.DirectionComboBoxChange(Sender: TObject);
begin
  DemoSkeleton.Direction := TS4YSkeletonDirection(DirectionComboBox.ItemIndex);
end;

procedure TSkeletonDemoForm.DurationSpinBoxChange(Sender: TObject);
begin
  DemoSkeleton.AnimationDuration := Round(DurationSpinBox.Value);
end;

procedure TSkeletonDemoForm.LastLineSpinBoxChange(Sender: TObject);
begin
  DemoSkeleton.LastLineWidth := Round(LastLineSpinBox.Value);
end;

procedure TSkeletonDemoForm.LineHeightSpinBoxChange(Sender: TObject);
begin
  DemoSkeleton.LineHeight := Round(LineHeightSpinBox.Value);
end;

procedure TSkeletonDemoForm.LoadButtonClick(Sender: TObject);
begin
  // The skeleton shows for two seconds, as if the data were being loaded
  ActiveCheckBox.IsChecked := True;
  LoadTimer.Enabled := True;
end;

procedure TSkeletonDemoForm.LoadTimerTimer(Sender: TObject);
begin
  LoadTimer.Enabled := False;
  ActiveCheckBox.IsChecked := False;
end;

procedure TSkeletonDemoForm.OpacitySpinBoxChange(Sender: TObject);
begin
  DemoSkeleton.BackgroundOpacity := Round(OpacitySpinBox.Value);
end;

procedure TSkeletonDemoForm.SetTextColor(const AParent: TFmxObject; const AColor: TAlphaColor);
var
  LChild: TFmxObject;
  LIndex: Integer;
begin
  // The Children list is nil for an object without children: the count is used
  for LIndex := 0 to AParent.ChildrenCount - 1 do
  begin
    LChild := AParent.Children[LIndex];

    if LChild is TLabel then
    begin
      TLabel(LChild).StyledSettings := TLabel(LChild).StyledSettings - [TStyledSetting.FontColor];
      TLabel(LChild).TextSettings.FontColor := AColor;
    end;

    SetTextColor(LChild, AColor);
  end;
end;

end.
