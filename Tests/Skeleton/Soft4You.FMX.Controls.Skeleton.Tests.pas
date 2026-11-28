unit Soft4You.FMX.Controls.Skeleton.Tests;

{
  DUnitX tests for TS4YSkeleton: the shapes made from the controls of the target (lines, circles, rectangles, the
  controls inside a container), the rules, the event, the manual shapes, the cover that is put over the target and the
  clock that is shared.

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  System.Classes,
  System.SysUtils,
  System.UITypes,
  DUnitX.TestFramework,
  FMX.Controls,
  FMX.Forms,
  FMX.Graphics,
  FMX.Layouts,
  FMX.Objects,
  FMX.StdCtrls,
  FMX.Types,
  Soft4You.FMX.Controls.Skeleton,
  Soft4You.FMX.Controls.Skeleton.Engine,
  Soft4You.FMX.Controls.Skeleton.Types;

type
  // Puts a skeleton in design time, which the tests cannot get from the IDE
  TSkeletonAccess = class(TS4YSkeleton)
  public
    procedure EnterDesignTime;
  end;

  // Changes the shape of a button from the event
  TShapeChanger = class
  public
    procedure Handle(Sender: TObject; const AControl: TControl; var AKind: TS4YSkeletonShapeKind;
      var ALines: Integer);
  end;

  [TestFixture]
  TSkeletonTests = class
  private
    FButton: TButton;
    FCircle: TCircle;
    FForm: TForm;
    FInner: TRectangle;
    FInnerLayout: TLayout;
    FLabel: TLabel;
    FSkeleton: TS4YSkeleton;
    FTarget: TLayout;

    // Helper: the cover that is on the form, or nil
    function FindCover: TS4YSkeletonCover;

    // Helper: the shape that comes from the control, or an empty one with a nil Source
    function ShapeOf(const AControl: TControl): TS4YSkeletonShape;

    // Helper: how many shapes come from the control
    function CountShapesOf(const AControl: TControl): Integer;

    // Helper: the skeleton is in design time, as in the form designer
    procedure EnterDesignTime;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestInactiveSkeletonHasNoShapes;
    [Test]
    procedure TestLabelGetsALine;
    [Test]
    procedure TestCircleGetsACircle;
    [Test]
    procedure TestButtonGetsARectangle;
    [Test]
    procedure TestContainerGivesItsControls;
    [Test]
    procedure TestHiddenControlGetsNothing;
    [Test]
    procedure TestLongTextGetsLinesAndAShorterLastOne;
    [Test]
    procedure TestMinimumSizeSkipsSmallShapes;
    [Test]
    procedure TestRuleOfAControl;
    [Test]
    procedure TestRuleSkip;
    [Test]
    procedure TestRuleOfAClass;
    [Test]
    procedure TestRuleOfAControlWinsOverTheClass;
    [Test]
    procedure TestOnGetShapeChangesTheShape;
    [Test]
    procedure TestManualShapeInPixelsOnTheTarget;
    [Test]
    procedure TestManualShapeInPercentOfAnAnchor;
    [Test]
    procedure TestManualShapeFollowsTheAnchor;
    [Test]
    procedure TestRefreshFollowsTheText;
    [Test]
    procedure TestCoverIsASiblingOfTheTarget;
    [Test]
    procedure TestCoverHasThePlaceAndTheSizeOfTheTarget;
    [Test]
    procedure TestBlockInput;
    [Test]
    procedure TestDeactivateRemovesTheCover;
    [Test]
    procedure TestFreeingTheTargetRemovesTheCover;
    [Test]
    procedure TestFreeingAControlOfARuleClearsTheRule;
    [Test]
    procedure TestAutomaticColorsOverALightForm;
    [Test]
    procedure TestAutomaticColorsOverADarkForm;
    [Test]
    procedure TestColorsThatAreSetAreKept;
    [Test]
    procedure TestClockRunsWhileASkeletonIsActive;
    [Test]
    procedure TestManyControlsDoNotOverflowTheLayoutCheck;
    [Test]
    procedure TestPreviewDoesNothingAtRunTime;
    [Test]
    procedure TestPreviewIsShownAtDesignTime;
    [Test]
    procedure TestPreviewIsStillAndDoesNotTakeTheMouse;
    [Test]
    procedure TestPreviewIsNotPartOfTheForm;
    [Test]
    procedure TestPreviewFollowsTheSettings;
    [Test]
    procedure TestHidingThePreviewFreesTheCover;
    [Test]
    procedure TestActiveDoesNotShowAnythingAtDesignTime;
    [Test]
    procedure TestPreviewIsGoneWhenTheTargetIsFreed;
  end;

implementation

uses
  System.Math,
  System.Types;

{ TSkeletonAccess }

procedure TSkeletonAccess.EnterDesignTime;
begin
  SetDesigning(True, False);
end;

{ TShapeChanger }

procedure TShapeChanger.Handle(Sender: TObject; const AControl: TControl; var AKind: TS4YSkeletonShapeKind;
  var ALines: Integer);
begin
  if AControl is TButton then
  begin
    AKind := sskSkip;
  end;
end;

{ TSkeletonTests }

function TSkeletonTests.CountShapesOf(const AControl: TControl): Integer;
var
  LIndex: Integer;
begin
  Result := 0;

  for LIndex := 0 to FSkeleton.ShapeCount - 1 do
  begin
    if FSkeleton.Shapes[LIndex].Source = AControl then
    begin
      Inc(Result);
    end;
  end;
end;

procedure TSkeletonTests.EnterDesignTime;
begin
  TSkeletonAccess(FSkeleton).EnterDesignTime;
end;

function TSkeletonTests.FindCover: TS4YSkeletonCover;
var
  LIndex: Integer;
begin
  Result := nil;

  for LIndex := 0 to FForm.ChildrenCount - 1 do
  begin
    if FForm.Children[LIndex] is TS4YSkeletonCover then
    begin
      Result := TS4YSkeletonCover(FForm.Children[LIndex]);
    end;
  end;
end;

function TSkeletonTests.ShapeOf(const AControl: TControl): TS4YSkeletonShape;
var
  LIndex: Integer;
begin
  Result := Default(TS4YSkeletonShape);

  for LIndex := 0 to FSkeleton.ShapeCount - 1 do
  begin
    if FSkeleton.Shapes[LIndex].Source = AControl then
    begin
      Result := FSkeleton.Shapes[LIndex];
      Exit;
    end;
  end;
end;

procedure TSkeletonTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 600, 400);

  FTarget := TLayout.Create(FForm);
  FTarget.Parent := FForm;
  FTarget.SetBounds(10, 10, 300, 200);

  FLabel := TLabel.Create(FForm);
  FLabel.Parent := FTarget;
  FLabel.SetBounds(20, 20, 200, 20);
  FLabel.Text := 'Hello';

  FCircle := TCircle.Create(FForm);
  FCircle.Parent := FTarget;
  FCircle.SetBounds(20, 60, 40, 40);

  FButton := TButton.Create(FForm);
  FButton.Parent := FTarget;
  FButton.SetBounds(80, 60, 100, 32);

  FInnerLayout := TLayout.Create(FForm);
  FInnerLayout.Parent := FTarget;
  FInnerLayout.SetBounds(20, 110, 200, 60);

  FInner := TRectangle.Create(FForm);
  FInner.Parent := FInnerLayout;
  FInner.SetBounds(10, 5, 100, 20);

  FSkeleton := TS4YSkeleton.Create(FForm);
  FSkeleton.Target := FTarget;
  // No fade: the cover goes at once
  FSkeleton.FadeDuration := 0;
end;

procedure TSkeletonTests.TearDown;
begin
  FForm.Free;
end;

procedure TSkeletonTests.TestAutomaticColorsOverADarkForm;
begin
  FForm.Fill.Kind := TBrushKind.Solid;
  FForm.Fill.Color := TAlphaColors.Black;
  FSkeleton.Active := True;

  Assert.IsTrue(FindCover.BaseColor = $FF3A3A3A);
  Assert.IsTrue(FindCover.HighlightColor = $FF505050);
end;

procedure TSkeletonTests.TestAutomaticColorsOverALightForm;
begin
  FForm.Fill.Kind := TBrushKind.Solid;
  FForm.Fill.Color := TAlphaColors.White;
  FSkeleton.Active := True;

  Assert.IsTrue(FindCover.BaseColor = $FFE3E3E3);
  Assert.IsTrue(FindCover.HighlightColor = $FFF4F4F4);
end;

procedure TSkeletonTests.TestBlockInput;
begin
  FSkeleton.Active := True;

  Assert.IsTrue(FindCover.HitTest);

  FSkeleton.BlockInput := False;

  Assert.IsFalse(FindCover.HitTest);
end;

procedure TSkeletonTests.TestButtonGetsARectangle;
var
  LShape: TS4YSkeletonShape;
begin
  FSkeleton.Active := True;

  LShape := ShapeOf(FButton);

  Assert.IsFalse(LShape.IsCircle);
  Assert.AreEqual(80.0, Double(LShape.Bounds.Left), 0.5);
  Assert.AreEqual(60.0, Double(LShape.Bounds.Top), 0.5);
  Assert.AreEqual(100.0, Double(LShape.Bounds.Width), 0.5);
  Assert.AreEqual(32.0, Double(LShape.Bounds.Height), 0.5);
  Assert.AreEqual(Double(TS4YSkeleton.C_DEFAULT_CORNER_RADIUS), Double(LShape.CornerRadius), 0.01);
end;

procedure TSkeletonTests.TestCircleGetsACircle;
var
  LShape: TS4YSkeletonShape;
begin
  FSkeleton.Active := True;

  LShape := ShapeOf(FCircle);

  Assert.IsTrue(LShape.IsCircle);
  Assert.AreEqual(40.0, Double(LShape.Bounds.Width), 0.5);
  Assert.AreEqual(40.0, Double(LShape.Bounds.Height), 0.5);
end;

procedure TSkeletonTests.TestClockRunsWhileASkeletonIsActive;
var
  LCount: Integer;
begin
  LCount := SkeletonClock.Count;

  FSkeleton.Active := True;

  Assert.AreEqual(LCount + 1, SkeletonClock.Count);

  FSkeleton.Active := False;

  Assert.AreEqual(LCount, SkeletonClock.Count);
end;

procedure TSkeletonTests.TestColorsThatAreSetAreKept;
begin
  FSkeleton.BaseColor := TAlphaColors.Red;
  FSkeleton.HighlightColor := TAlphaColors.Yellow;
  FSkeleton.Active := True;

  Assert.IsTrue(FindCover.BaseColor = TAlphaColors.Red);
  Assert.IsTrue(FindCover.HighlightColor = TAlphaColors.Yellow);
end;

procedure TSkeletonTests.TestContainerGivesItsControls;
var
  LShape: TS4YSkeletonShape;
begin
  FSkeleton.Active := True;

  // The layout has no shape, the rectangle inside it has, placed in the coordinates of the target
  Assert.AreEqual(0, CountShapesOf(FInnerLayout));

  LShape := ShapeOf(FInner);

  Assert.AreEqual(30.0, Double(LShape.Bounds.Left), 0.5);
  Assert.AreEqual(115.0, Double(LShape.Bounds.Top), 0.5);
end;

procedure TSkeletonTests.TestCoverHasThePlaceAndTheSizeOfTheTarget;
var
  LCover: TS4YSkeletonCover;
begin
  FSkeleton.Active := True;

  LCover := FindCover;

  Assert.AreEqual(10.0, Double(LCover.Position.X), 0.01);
  Assert.AreEqual(10.0, Double(LCover.Position.Y), 0.01);
  Assert.AreEqual(300.0, Double(LCover.Width), 0.01);
  Assert.AreEqual(200.0, Double(LCover.Height), 0.01);
end;

procedure TSkeletonTests.TestCoverIsASiblingOfTheTarget;
var
  LControls: Integer;
begin
  LControls := FTarget.ControlsCount;

  FSkeleton.Active := True;

  // A container that lays out its controls (the flexbox) must not see the cover as one of them
  Assert.AreEqual(LControls, FTarget.ControlsCount);
  Assert.IsNotNull(FindCover);
  Assert.IsTrue(FindCover.Index > FTarget.Index, 'The cover is over the target');
end;

procedure TSkeletonTests.TestDeactivateRemovesTheCover;
begin
  FSkeleton.Active := True;
  Assert.IsNotNull(FindCover);

  FSkeleton.Active := False;

  Assert.IsNull(FindCover);
  Assert.AreEqual(0, FSkeleton.ShapeCount);
end;

procedure TSkeletonTests.TestFreeingAControlOfARuleClearsTheRule;
var
  LExtra: TRectangle;
begin
  LExtra := TRectangle.Create(FForm);
  LExtra.Parent := FTarget;
  TS4YSkeletonRule(FSkeleton.Rules.Add).Control := LExtra;

  LExtra.Free;

  Assert.IsNull(FSkeleton.Rules[0].Control);
end;

procedure TSkeletonTests.TestFreeingTheTargetRemovesTheCover;
begin
  FSkeleton.Active := True;

  FTarget.Free;

  Assert.IsNull(FindCover);
  Assert.IsNull(FSkeleton.Target);
end;

procedure TSkeletonTests.TestHiddenControlGetsNothing;
begin
  FButton.Visible := False;

  FSkeleton.Active := True;

  Assert.AreEqual(0, CountShapesOf(FButton));
end;

procedure TSkeletonTests.TestInactiveSkeletonHasNoShapes;
begin
  Assert.AreEqual(0, FSkeleton.ShapeCount);
  Assert.IsNull(FindCover);
end;

procedure TSkeletonTests.TestLabelGetsALine;
var
  LShape: TS4YSkeletonShape;
begin
  FSkeleton.Active := True;

  Assert.AreEqual(1, CountShapesOf(FLabel));

  LShape := ShapeOf(FLabel);

  Assert.AreEqual(20.0, Double(LShape.Bounds.Left), 0.5);
  Assert.AreEqual(200.0, Double(LShape.Bounds.Width), 0.5);
  Assert.IsTrue(LShape.Bounds.Height < FLabel.Height, 'The bar is lower than the line');
  Assert.IsTrue(LShape.Bounds.Height >= TS4YSkeleton.C_DEFAULT_MINIMUM_SIZE);
end;

procedure TSkeletonTests.TestLongTextGetsLinesAndAShorterLastOne;
var
  LLong: TLabel;
  LFirst: TS4YSkeletonShape;
  LIndex: Integer;
  LLast: TS4YSkeletonShape;
  LText: string;
begin
  LText := '';

  for LIndex := 1 to 40 do
  begin
    LText := LText + 'word ';
  end;

  LLong := TLabel.Create(FForm);
  LLong.Parent := FTarget;
  LLong.SetBounds(20, 175, 120, 120);
  LLong.WordWrap := True;
  LLong.Text := LText;

  FSkeleton.Active := True;

  Assert.IsTrue(CountShapesOf(LLong) > 1, 'A long text gets more lines');

  LFirst := ShapeOf(LLong);
  LLast := LFirst;

  for LIndex := 0 to FSkeleton.ShapeCount - 1 do
  begin
    if FSkeleton.Shapes[LIndex].Source = LLong then
    begin
      LLast := FSkeleton.Shapes[LIndex];
    end;
  end;

  Assert.AreEqual(Double(LFirst.Bounds.Width), 120.0, 0.5);
  Assert.AreEqual(Double(LLast.Bounds.Width), 120.0 * TS4YSkeleton.C_DEFAULT_LAST_LINE_WIDTH / 100, 0.5);
end;

procedure TSkeletonTests.TestManualShapeFollowsTheAnchor;
var
  LItem: TS4YSkeletonManualShape;
  LShape: TS4YSkeletonShape;
begin
  LItem := TS4YSkeletonManualShape(FSkeleton.ManualShapes.Add);
  LItem.Anchor := FButton;
  LItem.Left := 0;
  LItem.Top := 40;
  LItem.Width := 60;
  LItem.Height := 10;

  FSkeleton.Active := True;
  FButton.Position.X := 150;
  FSkeleton.Refresh;

  // The shape moved with the button: 150 + 0, 60 + 40
  LShape := FSkeleton.Shapes[FSkeleton.ShapeCount - 1];

  Assert.AreEqual(150.0, Double(LShape.Bounds.Left), 0.5);
  Assert.AreEqual(100.0, Double(LShape.Bounds.Top), 0.5);
end;

procedure TSkeletonTests.TestManualShapeInPercentOfAnAnchor;
var
  LItem: TS4YSkeletonManualShape;
  LShape: TS4YSkeletonShape;
begin
  LItem := TS4YSkeletonManualShape(FSkeleton.ManualShapes.Add);
  LItem.Anchor := FButton;
  LItem.Units := suPercent;
  LItem.Left := 50;
  LItem.Top := 100;
  LItem.Width := 50;
  LItem.Height := 50;

  FSkeleton.Active := True;

  // The button is 100 x 32 at (80, 60): half its width from its left, under it, half as wide and half as high
  LShape := FSkeleton.Shapes[FSkeleton.ShapeCount - 1];

  Assert.AreEqual(130.0, Double(LShape.Bounds.Left), 0.5);
  Assert.AreEqual(92.0, Double(LShape.Bounds.Top), 0.5);
  Assert.AreEqual(50.0, Double(LShape.Bounds.Width), 0.5);
  Assert.AreEqual(16.0, Double(LShape.Bounds.Height), 0.5);
end;

procedure TSkeletonTests.TestManualShapeInPixelsOnTheTarget;
var
  LItem: TS4YSkeletonManualShape;
  LShape: TS4YSkeletonShape;
begin
  LItem := TS4YSkeletonManualShape(FSkeleton.ManualShapes.Add);
  LItem.Left := 5;
  LItem.Top := 150;
  LItem.Width := 80;
  LItem.Height := 12;

  FSkeleton.Active := True;

  LShape := FSkeleton.Shapes[FSkeleton.ShapeCount - 1];

  Assert.IsNull(LShape.Source);
  Assert.AreEqual(5.0, Double(LShape.Bounds.Left), 0.5);
  Assert.AreEqual(150.0, Double(LShape.Bounds.Top), 0.5);
  Assert.AreEqual(80.0, Double(LShape.Bounds.Width), 0.5);
  Assert.AreEqual(12.0, Double(LShape.Bounds.Height), 0.5);
end;

procedure TSkeletonTests.TestManyControlsDoNotOverflowTheLayoutCheck;
var
  LIndex: Integer;
  LItem: TRectangle;
begin
  // The check of the layout makes a number from all the controls: a page with many controls must not overflow it
  for LIndex := 1 to 60 do
  begin
    LItem := TRectangle.Create(FForm);
    LItem.Parent := FInnerLayout;
    LItem.SetBounds(LIndex * 3, LIndex, 50, 20);
  end;

  FSkeleton.Active := True;
  FSkeleton.Refresh;

  Assert.IsTrue(FSkeleton.ShapeCount > 60);
end;

procedure TSkeletonTests.TestMinimumSizeSkipsSmallShapes;
begin
  FSkeleton.MinimumSize := 50;

  FSkeleton.Active := True;

  // The circle is 40 and the button 32 high: both are too small; the label bar is lower than 50 too
  Assert.AreEqual(0, CountShapesOf(FCircle));
  Assert.AreEqual(0, CountShapesOf(FButton));
  Assert.AreEqual(0, CountShapesOf(FLabel));
  Assert.AreEqual(0, CountShapesOf(FInner));
end;

procedure TSkeletonTests.TestOnGetShapeChangesTheShape;
var
  LChanger: TShapeChanger;
begin
  LChanger := TShapeChanger.Create;
  try
    FSkeleton.OnGetShape := LChanger.Handle;

    FSkeleton.Active := True;

    Assert.AreEqual(0, CountShapesOf(FButton));
    Assert.AreEqual(1, CountShapesOf(FCircle));
  finally
    FSkeleton.OnGetShape := nil;
    LChanger.Free;
  end;
end;

procedure TSkeletonTests.TestActiveDoesNotShowAnythingAtDesignTime;
begin
  EnterDesignTime;

  FSkeleton.Active := True;

  // At design time Active only keeps its value: the preview is shown by the command of the editor
  Assert.IsNull(FindCover);
  Assert.IsFalse(FSkeleton.PreviewVisible);
end;

procedure TSkeletonTests.TestHidingThePreviewFreesTheCover;
begin
  EnterDesignTime;
  FSkeleton.ShowPreview;

  FSkeleton.HidePreview;

  Assert.IsNull(FindCover);
  Assert.IsFalse(FSkeleton.PreviewVisible);
  Assert.AreEqual(0, FSkeleton.ShapeCount);

  // It can be shown again
  FSkeleton.ShowPreview;

  Assert.IsNotNull(FindCover);
end;

procedure TSkeletonTests.TestPreviewDoesNothingAtRunTime;
begin
  FSkeleton.ShowPreview;

  Assert.IsNull(FindCover);
  Assert.IsFalse(FSkeleton.PreviewVisible);
end;

procedure TSkeletonTests.TestPreviewFollowsTheSettings;
begin
  EnterDesignTime;
  FSkeleton.ShowPreview;

  Assert.AreEqual(Double(TS4YSkeleton.C_DEFAULT_CORNER_RADIUS), Double(ShapeOf(FButton).CornerRadius), 0.01);

  // What is changed in the Object Inspector is seen at once
  FSkeleton.CornerRadius := 12;

  Assert.AreEqual(12.0, Double(ShapeOf(FButton).CornerRadius), 0.01);

  FSkeleton.BaseColor := TAlphaColors.Red;

  Assert.IsTrue(FindCover.BaseColor = TAlphaColors.Red);
end;

procedure TSkeletonTests.TestPreviewIsGoneWhenTheTargetIsFreed;
begin
  EnterDesignTime;
  FSkeleton.ShowPreview;

  FTarget.Free;

  Assert.IsNull(FindCover);
  Assert.IsFalse(FSkeleton.PreviewVisible);
end;

procedure TSkeletonTests.TestPreviewIsNotPartOfTheForm;
var
  LCover: TS4YSkeletonCover;
begin
  EnterDesignTime;
  FSkeleton.ShowPreview;

  LCover := FindCover;

  // Not stored and not owned by the form: the designer does not list it and nothing of it goes to the .fmx
  Assert.IsFalse(LCover.Stored);
  Assert.IsNull(LCover.Owner);
end;

procedure TSkeletonTests.TestPreviewIsShownAtDesignTime;
begin
  EnterDesignTime;

  FSkeleton.ShowPreview;

  Assert.IsNotNull(FindCover);
  Assert.IsTrue(FSkeleton.PreviewVisible);
  Assert.IsTrue(FSkeleton.ShapeCount > 0);
  Assert.AreEqual(1.0, Double(FindCover.Opacity), 0.01, 'No fade: it is there at once');
end;

procedure TSkeletonTests.TestPreviewIsStillAndDoesNotTakeTheMouse;
begin
  FSkeleton.Animation := saShimmer;
  EnterDesignTime;
  FSkeleton.ShowPreview;

  Assert.IsTrue(FindCover.Animation = saNone, 'The preview does not move');
  Assert.IsFalse(FindCover.HitTest, 'The controls under it can be selected');
end;

procedure TSkeletonTests.TestRefreshFollowsTheText;
var
  LBefore: Integer;
  LIndex: Integer;
  LText: string;
begin
  FLabel.WordWrap := True;
  FLabel.Height := 100;
  FSkeleton.Active := True;
  LBefore := CountShapesOf(FLabel);

  LText := '';

  for LIndex := 1 to 40 do
  begin
    LText := LText + 'word ';
  end;

  FLabel.Text := LText;
  FSkeleton.Refresh;

  Assert.IsTrue(CountShapesOf(FLabel) > LBefore);
end;

procedure TSkeletonTests.TestRuleOfAClass;
var
  LItem: TS4YSkeletonClassRule;
begin
  LItem := TS4YSkeletonClassRule(FSkeleton.ClassRules.Add);
  LItem.ControlClass := 'TButton';
  LItem.Kind := sskCircle;

  FSkeleton.Active := True;

  Assert.IsTrue(ShapeOf(FButton).IsCircle);
end;

procedure TSkeletonTests.TestRuleOfAControl;
var
  LItem: TS4YSkeletonRule;
begin
  LItem := TS4YSkeletonRule(FSkeleton.Rules.Add);
  LItem.Control := FLabel;
  LItem.Kind := sskRectangle;
  LItem.CornerRadius := 10;

  FSkeleton.Active := True;

  Assert.AreEqual(1, CountShapesOf(FLabel));
  Assert.AreEqual(20.0, Double(ShapeOf(FLabel).Bounds.Height), 0.5);
  Assert.AreEqual(10.0, Double(ShapeOf(FLabel).CornerRadius), 0.01);
end;

procedure TSkeletonTests.TestRuleOfAControlWinsOverTheClass;
var
  LClassRule: TS4YSkeletonClassRule;
  LRule: TS4YSkeletonRule;
begin
  LClassRule := TS4YSkeletonClassRule(FSkeleton.ClassRules.Add);
  LClassRule.ControlClass := 'TButton';
  LClassRule.Kind := sskCircle;

  LRule := TS4YSkeletonRule(FSkeleton.Rules.Add);
  LRule.Control := FButton;
  LRule.Kind := sskRectangle;

  FSkeleton.Active := True;

  Assert.IsFalse(ShapeOf(FButton).IsCircle);
end;

procedure TSkeletonTests.TestRuleSkip;
var
  LItem: TS4YSkeletonRule;
begin
  LItem := TS4YSkeletonRule(FSkeleton.Rules.Add);
  LItem.Control := FInnerLayout;
  LItem.Kind := sskSkip;

  FSkeleton.Active := True;

  // Skip leaves the container and its controls without shapes
  Assert.AreEqual(0, CountShapesOf(FInner));
end;

initialization
  TDUnitX.RegisterTestFixture(TSkeletonTests);

end.
