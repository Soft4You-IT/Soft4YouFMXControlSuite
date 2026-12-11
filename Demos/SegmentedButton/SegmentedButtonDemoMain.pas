unit SegmentedButtonDemoMain;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.ImageList,
  FMX.Types,
  FMX.Controls,
  FMX.Forms,
  FMX.Graphics,
  FMX.Controls.Presentation,
  FMX.StdCtrls,
  FMX.Edit,
  FMX.EditBox,
  FMX.SpinBox,
  FMX.ListBox,
  FMX.Layouts,
  FMX.ImgList,
  FMX.MultiResBitmap,
  Soft4You.FMX.Controls.SegmentedButton.Types,
  Soft4You.FMX.Controls.SegmentedButton;

type
  TSegmentedButtonDemoForm = class(TForm)
    DemoLayout: TLayout;
    PlaygroundLabel: TLabel;
    PlaygroundRow: TLayout;
    DemoSegmented: TS4YSegmentedButton;
    CommandsLayout: TLayout;
    NoChoiceButton: TButton;
    EventLabel: TLabel;
    ExamplesLabel: TLabel;
    ViewLabel: TLabel;
    ViewSegmented: TS4YSegmentedButton;
    FormatLabel: TLabel;
    FormatSegmented: TS4YSegmentedButton;
    FilterLabel: TLabel;
    FilterSegmented: TS4YSegmentedButton;
    AudienceLabel: TLabel;
    AudienceRow: TLayout;
    AudienceSegmented: TS4YSegmentedButton;
    ExamplesEventLabel: TLabel;
    SettingsPanel: TPanel;
    SelectionModeLabel: TLabel;
    SelectionModeComboBox: TComboBox;
    VariantLabel: TLabel;
    VariantComboBox: TComboBox;
    SegmentWidthLabel: TLabel;
    SegmentWidthComboBox: TComboBox;
    AnimationLabel: TLabel;
    AnimationSpinBox: TSpinBox;
    AutoSizeCheckBox: TCheckBox;
    FullWidthCheckBox: TCheckBox;
    IconsCheckBox: TCheckBox;
    BadgesCheckBox: TCheckBox;
    DisabledItemCheckBox: TCheckBox;
    EnabledCheckBox: TCheckBox;
    IconImageList: TImageList;
    procedure AnimationSpinBoxChange(Sender: TObject);
    procedure AutoSizeCheckBoxChange(Sender: TObject);
    procedure BadgesCheckBoxChange(Sender: TObject);
    procedure DemoSegmentedChange(Sender: TObject);
    procedure DisabledItemCheckBoxChange(Sender: TObject);
    procedure EnabledCheckBoxChange(Sender: TObject);
    procedure ExampleSegmentedChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FullWidthCheckBoxChange(Sender: TObject);
    procedure IconsCheckBoxChange(Sender: TObject);
    procedure NoChoiceButtonClick(Sender: TObject);
    procedure SegmentWidthComboBoxChange(Sender: TObject);
    procedure SelectionModeComboBoxChange(Sender: TObject);
    procedure VariantComboBoxChange(Sender: TObject);
  private
    function AddIcon(const ABitmap: TBitmap): Integer;
    function ChoiceText(const ASegmented: TS4YSegmentedButton): string;
    function MakeIcon(const AKind: Integer): TBitmap;
  end;

var
  SegmentedButtonDemoForm: TSegmentedButtonDemoForm;

implementation

{$R *.fmx}

const
  // The counts shown by the badges of the items of the playground
  C_BADGES: array[0..3] of string = ('8', '21', '64', '310');
  C_ICON_COLOR = $FF5F6B7A;
  C_ICON_COUNT = 4;

function TSegmentedButtonDemoForm.AddIcon(const ABitmap: TBitmap): Integer;
var
  LBitmapItem: TCustomBitmapItem;
  LDestination: TCustomDestinationItem;
  LLayer: TLayer;
  LSource: TCustomSourceItem;
begin
  // An item of the image list is a source with the bitmap and a destination with a layer that
  // points to the source by its name.
  LSource := IconImageList.Source.Add;
  LSource.Name := 'Icon' + IntToStr(IconImageList.Source.Count);
  LBitmapItem := LSource.MultiResBitmap.Add;
  LBitmapItem.Scale := 1;
  LBitmapItem.Bitmap.Assign(ABitmap);
  LDestination := IconImageList.Destination.Add;
  LLayer := LDestination.Layers.Add;
  LLayer.Name := LSource.Name;
  LLayer.SourceRect.Rect := TRectF.Create(0, 0, ABitmap.Width, ABitmap.Height);
  Result := LDestination.Index;
end;

procedure TSegmentedButtonDemoForm.AnimationSpinBoxChange(Sender: TObject);
begin
  DemoSegmented.AnimationDuration := Round(AnimationSpinBox.Value);
end;

procedure TSegmentedButtonDemoForm.AutoSizeCheckBoxChange(Sender: TObject);
begin
  DemoSegmented.AutoSize := AutoSizeCheckBox.IsChecked;

  // Without AutoSize the size is the one set: the segments divide it, and a text that does not fit is shortened
  if not DemoSegmented.AutoSize and not FullWidthCheckBox.IsChecked then
  begin
    DemoSegmented.Width := 220;
  end;
end;

procedure TSegmentedButtonDemoForm.BadgesCheckBoxChange(Sender: TObject);
begin
  DemoSegmented.Items.BeginUpdate;
  try
    for var I := 0 to DemoSegmented.Items.Count - 1 do
    begin
      if BadgesCheckBox.IsChecked then
      begin
        DemoSegmented.Items[I].Badge := C_BADGES[I mod Length(C_BADGES)];
      end
      else
      begin
        DemoSegmented.Items[I].Badge := '';
      end;
    end;
  finally
    DemoSegmented.Items.EndUpdate;
  end;
end;

function TSegmentedButtonDemoForm.ChoiceText(const ASegmented: TS4YSegmentedButton): string;
var
  LText: string;
begin
  if ASegmented.SelectionMode = sbmSingle then
  begin
    if ASegmented.ItemIndex >= 0 then
    begin
      Result := Format('ItemIndex = %d (%s)', [ASegmented.ItemIndex, ASegmented.Items[ASegmented.ItemIndex].Text]);
    end
    else
    begin
      Result := 'ItemIndex = -1 (no choice)';
    end;

    Exit;
  end;

  LText := '';

  for var I := 0 to ASegmented.Items.Count - 1 do
  begin
    if ASegmented.Selected[I] then
    begin
      if LText <> '' then
      begin
        LText := LText + ', ';
      end;

      LText := LText + ASegmented.Items[I].Text;
    end;
  end;

  Result := Format('%d chosen: %s', [ASegmented.SelectedCount, LText]);
end;

procedure TSegmentedButtonDemoForm.DemoSegmentedChange(Sender: TObject);
begin
  EventLabel.Text := 'OnChange: ' + ChoiceText(DemoSegmented);
end;

procedure TSegmentedButtonDemoForm.DisabledItemCheckBoxChange(Sender: TObject);
begin
  DemoSegmented.Items[1].Enabled := not DisabledItemCheckBox.IsChecked;
end;

procedure TSegmentedButtonDemoForm.EnabledCheckBoxChange(Sender: TObject);
begin
  DemoSegmented.Enabled := EnabledCheckBox.IsChecked;
end;

procedure TSegmentedButtonDemoForm.ExampleSegmentedChange(Sender: TObject);
begin
  ExamplesEventLabel.Text := 'OnChange of ' + TS4YSegmentedButton(Sender).Name + ': ' +
    ChoiceText(TS4YSegmentedButton(Sender));
end;

procedure TSegmentedButtonDemoForm.FormCreate(Sender: TObject);
var
  LIcon: TBitmap;
begin
  for var I := 0 to C_ICON_COUNT - 1 do
  begin
    LIcon := MakeIcon(I);
    try
      AddIcon(LIcon);
    finally
      LIcon.Free;
    end;
  end;

  DemoSegmentedChange(DemoSegmented);
end;

procedure TSegmentedButtonDemoForm.FullWidthCheckBoxChange(Sender: TObject);
begin
  // Aligned to the top, as on a phone: the segments divide the width of the row
  if FullWidthCheckBox.IsChecked then
  begin
    DemoSegmented.Align := TAlignLayout.Top;
  end
  else
  begin
    DemoSegmented.Align := TAlignLayout.None;
    DemoSegmented.Position.Point := TPointF.Zero;
    AutoSizeCheckBoxChange(AutoSizeCheckBox);
  end;
end;

procedure TSegmentedButtonDemoForm.IconsCheckBoxChange(Sender: TObject);
begin
  DemoSegmented.Items.BeginUpdate;
  try
    for var I := 0 to DemoSegmented.Items.Count - 1 do
    begin
      if IconsCheckBox.IsChecked then
      begin
        DemoSegmented.Items[I].ImageIndex := I mod C_ICON_COUNT;
      end
      else
      begin
        DemoSegmented.Items[I].ImageIndex := -1;
      end;
    end;
  finally
    DemoSegmented.Items.EndUpdate;
  end;
end;

function TSegmentedButtonDemoForm.MakeIcon(const AKind: Integer): TBitmap;
const
  C_SIZE = 32;
begin
  // 0: a list, 1: a grid, 2: a map pin, 3: a calendar
  Result := TBitmap.Create(C_SIZE, C_SIZE);
  Result.Canvas.BeginScene;
  try
    Result.Canvas.Clear(TAlphaColors.Null);
    Result.Canvas.Fill.Color := C_ICON_COLOR;
    Result.Canvas.Stroke.Kind := TBrushKind.Solid;
    Result.Canvas.Stroke.Color := C_ICON_COLOR;
    Result.Canvas.Stroke.Thickness := 3;
    Result.Canvas.Stroke.Cap := TStrokeCap.Round;

    case AKind of
      0:
        begin
          for var I := 0 to 2 do
          begin
            Result.Canvas.FillEllipse(TRectF.Create(4, 7 + I * 8, 8, 11 + I * 8), 1);
            Result.Canvas.DrawLine(PointF(13, 9 + I * 8), PointF(28, 9 + I * 8), 1);
          end;
        end;
      1:
        begin
          Result.Canvas.FillRect(TRectF.Create(4, 4, 14, 14), 2, 2, AllCorners, 1);
          Result.Canvas.FillRect(TRectF.Create(18, 4, 28, 14), 2, 2, AllCorners, 1);
          Result.Canvas.FillRect(TRectF.Create(4, 18, 14, 28), 2, 2, AllCorners, 1);
          Result.Canvas.FillRect(TRectF.Create(18, 18, 28, 28), 2, 2, AllCorners, 1);
        end;
      2:
        begin
          Result.Canvas.FillEllipse(TRectF.Create(7, 3, 25, 21), 1);
          Result.Canvas.FillPolygon([PointF(9, 16), PointF(23, 16), PointF(16, 29)], 1);
          Result.Canvas.Fill.Color := TAlphaColors.White;
          Result.Canvas.FillEllipse(TRectF.Create(12, 8, 20, 16), 1);
        end;
    else
      begin
        Result.Canvas.DrawRect(TRectF.Create(5, 7, 27, 27), 3, 3, AllCorners, 1);
        Result.Canvas.FillRect(TRectF.Create(5, 7, 27, 13), 3, 3, [TCorner.TopLeft, TCorner.TopRight], 1);
        Result.Canvas.DrawLine(PointF(11, 4), PointF(11, 8), 1);
        Result.Canvas.DrawLine(PointF(21, 4), PointF(21, 8), 1);
      end;
    end;
  finally
    Result.Canvas.EndScene;
  end;
end;

procedure TSegmentedButtonDemoForm.NoChoiceButtonClick(Sender: TObject);
begin
  // The user cannot leave sbmSingle without a choice; the code can
  DemoSegmented.ItemIndex := -1;
end;

procedure TSegmentedButtonDemoForm.SegmentWidthComboBoxChange(Sender: TObject);
begin
  DemoSegmented.SegmentWidth := TS4YSegmentedButtonSegmentWidth(SegmentWidthComboBox.ItemIndex);
end;

procedure TSegmentedButtonDemoForm.SelectionModeComboBoxChange(Sender: TObject);
begin
  DemoSegmented.SelectionMode := TS4YSegmentedButtonSelectionMode(SelectionModeComboBox.ItemIndex);
  DemoSegmentedChange(DemoSegmented);
end;

procedure TSegmentedButtonDemoForm.VariantComboBoxChange(Sender: TObject);
begin
  DemoSegmented.Variant := TS4YSegmentedButtonVariant(VariantComboBox.ItemIndex);
end;

end.
