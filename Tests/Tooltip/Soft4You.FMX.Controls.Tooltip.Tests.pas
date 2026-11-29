unit Soft4You.FMX.Controls.Tooltip.Tests;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  DUnitX tests of the tooltip
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.SysUtils,
  System.Types,

  DUnitX.TestFramework,

  FMX.Controls,
  FMX.Forms,
  FMX.StdCtrls,
  FMX.Types,

  Soft4You.FMX.Controls.Tooltip,
  Soft4You.FMX.Controls.Tooltip.Placement,
  Soft4You.FMX.Controls.Tooltip.Types,
  Soft4You.FMX.Controls.Tooltip.View;

type
  // Counts the calls of an OnHint handler
  TCallCounter = class
  private
    FCount: Integer;
  public
    procedure Handle(Sender: TObject);

    property Count: Integer read FCount;
  end;

  [TestFixture]
  TTooltipTests = class
  private
    FButton: TButton;
    FForm: TForm;
    FTooltip: TS4YTooltip;

    // Helper: the view that the tooltip put in the form
    function FindView: TS4YTooltipView;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestDefaults;
    [Test]
    procedure TestSplitHintWithATitle;
    [Test]
    procedure TestSplitHintWithOnlyTheText;
    [Test]
    procedure TestSplitHintWithOnlyTheTitleIsTheText;
    [Test]
    procedure TestSplitHintWithAnEmptyTitle;
    [Test]
    procedure TestOnlyOneCanBeActive;
    [Test]
    procedure TestAnotherCanBeActiveAfterTheFirstIsFreed;
    [Test]
    procedure TestTakesTheHintsAndGivesThemBack;
    [Test]
    procedure TestShowNowPutsTheTooltipBelowTheControl;
    [Test]
    procedure TestShowNowPutsTheTooltipAboveAtTheBottomOfTheForm;
    [Test]
    procedure TestLongTextWrapsInTheMaxWidth;
    [Test]
    procedure TestHideHidesTheTooltip;
  end;

  [TestFixture]
  TTooltipPlacementTests = class
  private
    FAnchor: TRectF;
    FBounds: TRectF;
    FSize: TSizeF;

    // Helper: the placement with the gap and the arrow inset of the tests
    function Place(const APlacement: TS4YTooltipPlacement): TS4YTooltipPlacementResult;
  public
    [Setup]
    procedure Setup;

    [Test]
    procedure TestAutoIsBelowTheAnchor;
    [Test]
    procedure TestAboveWhenAsked;
    [Test]
    procedure TestRightWhenAsked;
    [Test]
    procedure TestLeftFlipsToRightWhenThereIsNoRoom;
    [Test]
    procedure TestAutoGoesAboveAtTheBottomEdge;
    [Test]
    procedure TestTopFlipsBelowAtTheTopEdge;
    [Test]
    procedure TestIsCenteredOnTheAnchor;
    [Test]
    procedure TestArrowPointsAtTheCenterOfTheAnchor;
    [Test]
    procedure TestIsMovedInsideTheLeftBound;
    [Test]
    procedure TestIsMovedInsideTheRightBound;
    [Test]
    procedure TestArrowStaysAwayFromTheCorners;
    [Test]
    procedure TestSideTooltipIsCenteredVertically;
    [Test]
    procedure TestChoosesTheSideWithTheLeastOverflow;
    [Test]
    procedure TestTooltipLargerThanTheBoundsStartsAtTheirOrigin;
  end;

implementation

const
  C_ARROW_INSET = 12;
  C_GAP = 4;

{ TCallCounter }

procedure TCallCounter.Handle(Sender: TObject);
begin
  Inc(FCount);
end;

{ TTooltipTests }

function TTooltipTests.FindView: TS4YTooltipView;
var
  LLayer: TFmxObject;
  I: Integer;
  J: Integer;
begin
  Result := nil;

  for I := 0 to FForm.ChildrenCount - 1 do
  begin
    LLayer := FForm.Children[I];

    for J := 0 to LLayer.ChildrenCount - 1 do
    begin
      if LLayer.Children[J] is TS4YTooltipView then
      begin
        Result := TS4YTooltipView(LLayer.Children[J]);
      end;
    end;
  end;
end;

procedure TTooltipTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(100, 100, 400, 300);
  FButton := TButton.Create(FForm);
  FButton.Parent := FForm;
  FButton.SetBounds(150, 100, 80, 24);
  FTooltip := TS4YTooltip.Create(nil);
  FTooltip.Animated := False;
  FForm.Show;
  Application.ProcessMessages;
end;

procedure TTooltipTests.TearDown;
begin
  FTooltip.Free;
  FForm.Free;
end;

procedure TTooltipTests.TestAnotherCanBeActiveAfterTheFirstIsFreed;
var
  LSecond: TS4YTooltip;
begin
  FTooltip.Active := False;
  FTooltip.Active := True;
  FTooltip.Free;
  FTooltip := nil;

  LSecond := TS4YTooltip.Create(nil);
  try
    LSecond.Active := False;
    LSecond.Active := True;

    Assert.IsTrue(LSecond.Active);
  finally
    LSecond.Free;
  end;

  // For the tear down
  FTooltip := TS4YTooltip.Create(nil);
end;

procedure TTooltipTests.TestDefaults;
begin
  Assert.IsTrue(FTooltip.Active);
  Assert.AreEqual(Ord(tplAuto), Ord(FTooltip.Placement));
  Assert.AreEqual(Ord(tanControl), Ord(FTooltip.Anchor));
  Assert.IsTrue(FTooltip.ShowArrow);
  Assert.AreEqual(320, FTooltip.MaxWidth);
  Assert.AreEqual(5000, FTooltip.AutoHideDelay);
  Assert.IsTrue(FTooltip.ShowDelay > 0);
end;

procedure TTooltipTests.TestHideHidesTheTooltip;
begin
  FTooltip.ShowNow(FButton, 'Title', 'Text');

  Assert.IsTrue(FTooltip.IsVisible);

  FTooltip.Hide;

  Assert.IsFalse(FTooltip.IsVisible);
end;

procedure TTooltipTests.TestLongTextWrapsInTheMaxWidth;
var
  LView: TS4YTooltipView;
begin
  FTooltip.MaxWidth := 200;
  FTooltip.ShowNow(FButton, 'Title', 'A text that is long enough to need more than one line when the box is only two hundred pixels wide');
  LView := FindView;

  Assert.IsNotNull(LView);
  Assert.IsTrue(LView.Width <= 200.5, 'The box is wider than MaxWidth');
  Assert.IsTrue(LView.Height > 40, 'The text did not wrap');
end;

procedure TTooltipTests.TestOnlyOneCanBeActive;
var
  LSecond: TS4YTooltip;
begin
  FTooltip.Active := False;
  FTooltip.Active := True;
  LSecond := TS4YTooltip.Create(nil);
  try
    LSecond.Active := False;

    Assert.WillRaise(
      procedure
      begin
        LSecond.Active := True;
      end, EInvalidOperation);
    Assert.IsFalse(LSecond.Active);
  finally
    LSecond.Free;
  end;
end;

procedure TTooltipTests.TestShowNowPutsTheTooltipAboveAtTheBottomOfTheForm;
var
  LView: TS4YTooltipView;
begin
  FButton.SetBounds(150, FForm.ClientHeight - 30, 80, 24);
  FTooltip.ShowNow(FButton, 'Title', 'Text');
  LView := FindView;

  Assert.IsNotNull(LView);
  Assert.IsTrue(LView.Position.Y + LView.Height <= FButton.AbsoluteRect.Top + 0.5, 'The tooltip is not above the control');
end;

procedure TTooltipTests.TestShowNowPutsTheTooltipBelowTheControl;
var
  LView: TS4YTooltipView;
begin
  FTooltip.ShowNow(FButton, 'Title', 'Text');
  LView := FindView;

  Assert.IsTrue(FTooltip.IsVisible);
  Assert.IsNotNull(LView);
  Assert.IsTrue(LView.Position.Y >= FButton.AbsoluteRect.Bottom, 'The tooltip is not below the control');
  Assert.IsTrue(LView.Position.X >= 0);
  Assert.IsTrue(LView.Position.X + LView.Width <= FForm.ClientWidth + 0.5);
end;

procedure TTooltipTests.TestSplitHintWithAnEmptyTitle;
var
  LText: string;
  LTitle: string;
begin
  TS4YTooltip.SplitHint('|Only the text', LTitle, LText);

  Assert.AreEqual('', LTitle);
  Assert.AreEqual('Only the text', LText);
end;

procedure TTooltipTests.TestSplitHintWithATitle;
var
  LText: string;
  LTitle: string;
begin
  TS4YTooltip.SplitHint(' Save | Saves the document ', LTitle, LText);

  Assert.AreEqual('Save', LTitle);
  Assert.AreEqual('Saves the document', LText);
end;

procedure TTooltipTests.TestSplitHintWithOnlyTheText;
var
  LText: string;
  LTitle: string;
begin
  TS4YTooltip.SplitHint('Saves the document', LTitle, LText);

  Assert.AreEqual('', LTitle);
  Assert.AreEqual('Saves the document', LText);
end;

procedure TTooltipTests.TestSplitHintWithOnlyTheTitleIsTheText;
var
  LText: string;
  LTitle: string;
begin
  TS4YTooltip.SplitHint('Save|', LTitle, LText);

  Assert.AreEqual('', LTitle);
  Assert.AreEqual('Save', LText);
end;

procedure TTooltipTests.TestTakesTheHintsAndGivesThemBack;
var
  LCounter: TCallCounter;
  LPrevious: TNotifyEvent;
begin
  LCounter := TCallCounter.Create;
  LPrevious := Application.OnHint;
  try
    Application.OnHint := LCounter.Handle;
    FTooltip.Active := False;
    FTooltip.Active := True;

    // The handler that was there still gets the hints
    Application.Hint := 'A hint';
    Application.Hint := '';

    Assert.IsTrue(LCounter.Count > 0, 'The previous handler did not get the hint');

    // Turned off, the tooltip leaves the handler that was there
    FTooltip.Active := False;

    Assert.IsTrue(TMethod(Application.OnHint).Data = Pointer(LCounter));
  finally
    Application.Hint := '';
    Application.OnHint := LPrevious;
    LCounter.Free;
  end;
end;

{ TTooltipPlacementTests }

function TTooltipPlacementTests.Place(const APlacement: TS4YTooltipPlacement): TS4YTooltipPlacementResult;
begin
  Result := TS4YTooltipPlacer.Calculate(FAnchor, FSize, FBounds, APlacement, C_GAP, C_ARROW_INSET);
end;

procedure TTooltipPlacementTests.Setup;
begin
  FBounds := TRectF.Create(0, 0, 400, 300);
  FAnchor := TRectF.Create(100, 100, 160, 130);
  FSize := TSizeF.Create(120, 40);
end;

procedure TTooltipPlacementTests.TestAboveWhenAsked;
var
  LResult: TS4YTooltipPlacementResult;
begin
  LResult := Place(tplTop);

  Assert.AreEqual(Ord(tplTop), Ord(LResult.Side));
  Assert.AreEqual(Double(100 - C_GAP - 40), Double(LResult.Bounds.Top), 0.001);
end;

procedure TTooltipPlacementTests.TestArrowPointsAtTheCenterOfTheAnchor;
var
  LResult: TS4YTooltipPlacementResult;
begin
  LResult := Place(tplAuto);

  // The anchor center is 130 and the tooltip starts at 70
  Assert.AreEqual(60.0, Double(LResult.ArrowOffset), 0.001);
end;

procedure TTooltipPlacementTests.TestArrowStaysAwayFromTheCorners;
var
  LResult: TS4YTooltipPlacementResult;
begin
  FAnchor := TRectF.Create(0, 100, 20, 120);
  LResult := Place(tplAuto);

  Assert.AreEqual(Double(C_ARROW_INSET), Double(LResult.ArrowOffset), 0.001);

  FAnchor := TRectF.Create(380, 100, 400, 120);
  LResult := Place(tplAuto);

  Assert.AreEqual(Double(120 - C_ARROW_INSET), Double(LResult.ArrowOffset), 0.001);
end;

procedure TTooltipPlacementTests.TestAutoGoesAboveAtTheBottomEdge;
var
  LResult: TS4YTooltipPlacementResult;
begin
  FAnchor := TRectF.Create(100, 270, 160, 290);
  LResult := Place(tplAuto);

  Assert.AreEqual(Ord(tplTop), Ord(LResult.Side));
end;

procedure TTooltipPlacementTests.TestAutoIsBelowTheAnchor;
var
  LResult: TS4YTooltipPlacementResult;
begin
  LResult := Place(tplAuto);

  Assert.AreEqual(Ord(tplBottom), Ord(LResult.Side));
  Assert.AreEqual(Double(130 + C_GAP), Double(LResult.Bounds.Top), 0.001);
end;

procedure TTooltipPlacementTests.TestChoosesTheSideWithTheLeastOverflow;
var
  LResult: TS4YTooltipPlacementResult;
begin
  // It fits nowhere: below the anchor it overflows the least
  FAnchor := TRectF.Create(190, 100, 210, 120);
  FSize := TSizeF.Create(300, 250);
  LResult := Place(tplAuto);

  Assert.AreEqual(Ord(tplBottom), Ord(LResult.Side));
  Assert.IsTrue(LResult.Bounds.Bottom <= FBounds.Bottom + 0.001);
  Assert.IsTrue(LResult.Bounds.Right <= FBounds.Right + 0.001);
end;

procedure TTooltipPlacementTests.TestIsCenteredOnTheAnchor;
var
  LResult: TS4YTooltipPlacementResult;
begin
  LResult := Place(tplAuto);

  Assert.AreEqual(70.0, Double(LResult.Bounds.Left), 0.001);
  Assert.AreEqual(190.0, Double(LResult.Bounds.Right), 0.001);
end;

procedure TTooltipPlacementTests.TestIsMovedInsideTheLeftBound;
var
  LResult: TS4YTooltipPlacementResult;
begin
  FAnchor := TRectF.Create(0, 100, 20, 120);
  LResult := Place(tplAuto);

  Assert.AreEqual(0.0, Double(LResult.Bounds.Left), 0.001);
end;

procedure TTooltipPlacementTests.TestIsMovedInsideTheRightBound;
var
  LResult: TS4YTooltipPlacementResult;
begin
  FAnchor := TRectF.Create(380, 100, 400, 120);
  LResult := Place(tplAuto);

  Assert.AreEqual(400.0, Double(LResult.Bounds.Right), 0.001);
end;

procedure TTooltipPlacementTests.TestLeftFlipsToRightWhenThereIsNoRoom;
var
  LResult: TS4YTooltipPlacementResult;
begin
  // On the left of the anchor there are 96 pixels, and the tooltip needs 120
  LResult := Place(tplLeft);

  Assert.AreEqual(Ord(tplRight), Ord(LResult.Side));
  Assert.AreEqual(Double(160 + C_GAP), Double(LResult.Bounds.Left), 0.001);
end;

procedure TTooltipPlacementTests.TestRightWhenAsked;
var
  LResult: TS4YTooltipPlacementResult;
begin
  LResult := Place(tplRight);

  Assert.AreEqual(Ord(tplRight), Ord(LResult.Side));
  Assert.AreEqual(Double(160 + C_GAP), Double(LResult.Bounds.Left), 0.001);
end;

procedure TTooltipPlacementTests.TestSideTooltipIsCenteredVertically;
var
  LResult: TS4YTooltipPlacementResult;
begin
  LResult := Place(tplRight);

  // The anchor center is 115: the tooltip, 40 high, goes from 95 to 135, and the arrow points at 115 - 95
  Assert.AreEqual(95.0, Double(LResult.Bounds.Top), 0.001);
  Assert.AreEqual(20.0, Double(LResult.ArrowOffset), 0.001);
end;

procedure TTooltipPlacementTests.TestTooltipLargerThanTheBoundsStartsAtTheirOrigin;
var
  LResult: TS4YTooltipPlacementResult;
begin
  FSize := TSizeF.Create(500, 400);
  LResult := Place(tplAuto);

  Assert.AreEqual(0.0, Double(LResult.Bounds.Left), 0.001);
  Assert.AreEqual(0.0, Double(LResult.Bounds.Top), 0.001);
end;

procedure TTooltipPlacementTests.TestTopFlipsBelowAtTheTopEdge;
var
  LResult: TS4YTooltipPlacementResult;
begin
  FAnchor := TRectF.Create(100, 5, 160, 25);
  LResult := Place(tplTop);

  Assert.AreEqual(Ord(tplBottom), Ord(LResult.Side));
end;

initialization
  TDUnitX.RegisterTestFixture(TTooltipPlacementTests);
  TDUnitX.RegisterTestFixture(TTooltipTests);

end.
