unit Soft4You.FMX.Controls.Layouts.Tests;

{
  DUnitX tests for TS4YLayout, TS4YFlowLayout and TS4YSizeConstraints: the
  layouts that take the size of their content and the limits on a size.

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  DUnitX.TestFramework,
  FMX.Controls,
  FMX.Objects,
  FMX.Types,
  Soft4You.FMX.Controls.Layouts,
  Soft4You.FMX.Controls.Types;

type
  [TestFixture]
  TSizeConstraintsTests = class
  public
    [Test] procedure Test_IsEmpty_UntilALimitIsSet;
    [Test] procedure Test_ZeroMeansNoLimit;
    [Test] procedure Test_Constrain_MaxThenMin;
    [Test] procedure Test_MinWinsOverMax;
    [Test] procedure Test_NegativeLimit_BecomesZero;
    [Test] procedure Test_Assign_CopiesAndFiresOnChangeOnlyIfDifferent;
  end;

  [TestFixture]
  TFlowLayoutTests = class
  private
    FLayout: TS4YFlowLayout;

    // Helper: adds a box of the given size to the layout
    function AddBox(AWidth, AHeight: Single): TRectangle;
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;

    [Test] procedure Test_AutoSize_IsOnByDefault;
    [Test] procedure Test_HeightFollowsTheLines;
    [Test] procedure Test_WiderLayout_FewerLines;
    [Test] procedure Test_BottomPadding_IsAdded;
    [Test] procedure Test_HiddenControl_DoesNotCount;
    [Test] procedure Test_AutoSizeOff_KeepsTheHeight;
    [Test] procedure Test_AlignClient_KeepsTheHeight;
    [Test] procedure Test_EmptyLayout_KeepsTheHeight;
  end;

  [TestFixture]
  TLayoutTests = class
  private
    FLayout: TS4YLayout;

    // Helper: adds a box of the given size and position to the parent
    function AddBox(AParent: TFmxObject; AWidth, AHeight, ALeft, ATop: Single): TRectangle;
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;

    [Test] procedure Test_AutoSize_IsOffByDefault;
    [Test] procedure Test_AlignNone_TakesWidthAndHeight;
    [Test] procedure Test_AlignNone_GrowsAndShrinks;
    [Test] procedure Test_AlignTop_TakesOnlyTheHeight;
    [Test] procedure Test_AlignLeft_TakesOnlyTheWidth;
    [Test] procedure Test_ClientChild_DoesNotCount;
    [Test] procedure Test_EmptyLayout_KeepsItsSize;
    [Test] procedure Test_UpdateLayout_FollowsAChildWithoutAlign;
    [Test] procedure Test_MinHeight_AppliesToTheContent;
    [Test] procedure Test_MinHeight_WinsOverMaxHeight;
    [Test] procedure Test_MaxHeight_LimitsTheContent;
    [Test] procedure Test_MaxHeight_AppliesWithoutAutoSize;
    [Test] procedure Test_MinWidth_AppliesWithoutAutoSize;
  end;

implementation

uses
  System.SysUtils,
  System.Types;

const
  C_TOLERANCE = 0.01;

type
  // Counts the calls of an OnChange event
  TChangeCounter = class
  public
    Count: Integer;

    procedure Changed(Sender: TObject);
  end;

procedure TChangeCounter.Changed(Sender: TObject);
begin
  Inc(Count);
end;

// Compares two sizes with the tolerance of the layout calculations
procedure AssertSize(const AExpected, AActual: Single);
begin
  Assert.AreEqual(Double(AExpected), Double(AActual), C_TOLERANCE);
end;

{ TSizeConstraintsTests }

procedure TSizeConstraintsTests.Test_Assign_CopiesAndFiresOnChangeOnlyIfDifferent;
var
  LCounter: TChangeCounter;
  LSource: TS4YSizeConstraints;
  LTarget: TS4YSizeConstraints;
begin
  LCounter := TChangeCounter.Create;
  LSource := TS4YSizeConstraints.Create;
  LTarget := TS4YSizeConstraints.Create;
  try
    LTarget.OnChange := LCounter.Changed;
    LSource.MinWidth := 10;
    LSource.MaxHeight := 50;

    LTarget.Assign(LSource);
    Assert.AreEqual(1, LCounter.Count);
    Assert.AreEqual<Single>(10, LTarget.MinWidth);
    Assert.AreEqual<Single>(50, LTarget.MaxHeight);

    LTarget.Assign(LSource);
    Assert.AreEqual(1, LCounter.Count, 'Assigning the same limits fires nothing');
  finally
    LSource.Free;
    LTarget.Free;
    LCounter.Free;
  end;
end;

procedure TSizeConstraintsTests.Test_Constrain_MaxThenMin;
var
  LConstraints: TS4YSizeConstraints;
begin
  LConstraints := TS4YSizeConstraints.Create;
  try
    LConstraints.MinWidth := 20;
    LConstraints.MaxWidth := 100;
    LConstraints.MinHeight := 30;
    LConstraints.MaxHeight := 60;

    Assert.AreEqual<Single>(20, LConstraints.ConstrainWidth(5));
    Assert.AreEqual<Single>(50, LConstraints.ConstrainWidth(50));
    Assert.AreEqual<Single>(100, LConstraints.ConstrainWidth(500));
    Assert.AreEqual<Single>(30, LConstraints.ConstrainHeight(5));
    Assert.AreEqual<Single>(45, LConstraints.ConstrainHeight(45));
    Assert.AreEqual<Single>(60, LConstraints.ConstrainHeight(500));
  finally
    LConstraints.Free;
  end;
end;

procedure TSizeConstraintsTests.Test_IsEmpty_UntilALimitIsSet;
var
  LConstraints: TS4YSizeConstraints;
begin
  LConstraints := TS4YSizeConstraints.Create;
  try
    Assert.IsTrue(LConstraints.IsEmpty);
    LConstraints.MaxWidth := 10;
    Assert.IsFalse(LConstraints.IsEmpty);
  finally
    LConstraints.Free;
  end;
end;

procedure TSizeConstraintsTests.Test_MinWinsOverMax;
var
  LConstraints: TS4YSizeConstraints;
begin
  LConstraints := TS4YSizeConstraints.Create;
  try
    LConstraints.MinHeight := 100;
    LConstraints.MaxHeight := 40;

    Assert.AreEqual<Single>(100, LConstraints.ConstrainHeight(10));
    Assert.AreEqual<Single>(100, LConstraints.ConstrainHeight(500));
  finally
    LConstraints.Free;
  end;
end;

procedure TSizeConstraintsTests.Test_NegativeLimit_BecomesZero;
var
  LConstraints: TS4YSizeConstraints;
begin
  LConstraints := TS4YSizeConstraints.Create;
  try
    LConstraints.MinWidth := -5;

    Assert.AreEqual<Single>(0, LConstraints.MinWidth);
    Assert.IsTrue(LConstraints.IsEmpty);
  finally
    LConstraints.Free;
  end;
end;

procedure TSizeConstraintsTests.Test_ZeroMeansNoLimit;
var
  LConstraints: TS4YSizeConstraints;
begin
  LConstraints := TS4YSizeConstraints.Create;
  try
    Assert.AreEqual<Single>(7, LConstraints.ConstrainWidth(7));
    Assert.AreEqual<Single>(7000, LConstraints.ConstrainHeight(7000));
  finally
    LConstraints.Free;
  end;
end;

{ TFlowLayoutTests }

function TFlowLayoutTests.AddBox(AWidth, AHeight: Single): TRectangle;
begin
  Result := TRectangle.Create(FLayout);
  Result.Width := AWidth;
  Result.Height := AHeight;
  Result.Parent := FLayout;
end;

procedure TFlowLayoutTests.Setup;
begin
  FLayout := TS4YFlowLayout.Create(nil);
  FLayout.Align := TAlignLayout.None;
  FLayout.HorizontalGap := 8;
  FLayout.VerticalGap := 8;
  FLayout.Width := 200;
end;

procedure TFlowLayoutTests.TearDown;
begin
  FLayout.Free;
end;

procedure TFlowLayoutTests.Test_AlignClient_KeepsTheHeight;
begin
  FLayout.Align := TAlignLayout.Client;
  FLayout.Height := 77;
  AddBox(80, 30);

  FLayout.UpdateLayout;

  AssertSize(77, FLayout.Height);
end;

procedure TFlowLayoutTests.Test_AutoSizeOff_KeepsTheHeight;
begin
  FLayout.AutoSize := False;
  FLayout.Height := 77;
  AddBox(80, 30);

  FLayout.UpdateLayout;

  AssertSize(77, FLayout.Height);
end;

procedure TFlowLayoutTests.Test_AutoSize_IsOnByDefault;
begin
  Assert.IsTrue(FLayout.AutoSize);
end;

procedure TFlowLayoutTests.Test_BottomPadding_IsAdded;
begin
  FLayout.Width := 400;
  FLayout.Padding.Bottom := 5;
  AddBox(80, 30);

  FLayout.UpdateLayout;

  AssertSize(30 + 5, FLayout.Height);
end;

procedure TFlowLayoutTests.Test_EmptyLayout_KeepsTheHeight;
begin
  FLayout.Height := 90;

  FLayout.UpdateLayout;

  AssertSize(90, FLayout.Height);
end;

procedure TFlowLayoutTests.Test_HeightFollowsTheLines;
begin
  // Five boxes of 80 in a width of 200: lines of two, two and one, with a gap of 8 between the lines
  for var I := 1 to 5 do
    AddBox(80, 30);

  FLayout.UpdateLayout;

  AssertSize(3 * 30 + 2 * 8, FLayout.Height);
end;

procedure TFlowLayoutTests.Test_HiddenControl_DoesNotCount;
begin
  FLayout.Width := 400;
  AddBox(80, 30);
  AddBox(80, 30).Visible := False;

  FLayout.UpdateLayout;

  AssertSize(30, FLayout.Height);
end;

procedure TFlowLayoutTests.Test_WiderLayout_FewerLines;
begin
  for var I := 1 to 5 do
    AddBox(80, 30);

  FLayout.Width := 400;

  // Four boxes in the first line (4 * 80 + 3 * 8 = 344), one in the second
  AssertSize(2 * 30 + 8, FLayout.Height);
end;

{ TLayoutTests }

function TLayoutTests.AddBox(AParent: TFmxObject; AWidth, AHeight, ALeft, ATop: Single): TRectangle;
begin
  Result := TRectangle.Create(AParent);
  Result.Width := AWidth;
  Result.Height := AHeight;
  Result.Position.X := ALeft;
  Result.Position.Y := ATop;
  Result.Parent := AParent;
end;

procedure TLayoutTests.Setup;
begin
  FLayout := TS4YLayout.Create(nil);
  FLayout.Align := TAlignLayout.None;
end;

procedure TLayoutTests.TearDown;
begin
  FLayout.Free;
end;

procedure TLayoutTests.Test_AlignLeft_TakesOnlyTheWidth;
begin
  FLayout.Align := TAlignLayout.Left;
  FLayout.Height := 200;
  FLayout.AutoSize := True;
  AddBox(FLayout, 50, 20, 10, 15);

  FLayout.UpdateLayout;

  AssertSize(10 + 50, FLayout.Width);
  AssertSize(200, FLayout.Height);
end;

procedure TLayoutTests.Test_AlignNone_GrowsAndShrinks;
var
  LBox: TRectangle;
begin
  FLayout.AutoSize := True;
  LBox := AddBox(FLayout, 50, 20, 10, 15);

  LBox.Height := 60;
  FLayout.UpdateLayout;
  AssertSize(15 + 60, FLayout.Height);

  LBox.Height := 10;
  FLayout.UpdateLayout;
  AssertSize(15 + 10, FLayout.Height);
end;

procedure TLayoutTests.Test_AlignNone_TakesWidthAndHeight;
begin
  FLayout.AutoSize := True;

  AddBox(FLayout, 50, 20, 10, 15);

  AssertSize(10 + 50, FLayout.Width);
  AssertSize(15 + 20, FLayout.Height);
end;

procedure TLayoutTests.Test_AlignTop_TakesOnlyTheHeight;
begin
  FLayout.Align := TAlignLayout.Top;
  FLayout.Width := 300;
  FLayout.AutoSize := True;

  AddBox(FLayout, 50, 20, 10, 15);

  AssertSize(300, FLayout.Width);
  AssertSize(15 + 20, FLayout.Height);
end;

procedure TLayoutTests.Test_AutoSize_IsOffByDefault;
begin
  Assert.IsFalse(FLayout.AutoSize);
end;

procedure TLayoutTests.Test_ClientChild_DoesNotCount;
var
  LInner: TS4YLayout;
begin
  FLayout.Align := TAlignLayout.Top;
  FLayout.Width := 300;
  FLayout.Height := 50;
  FLayout.AutoSize := True;

  LInner := TS4YLayout.Create(FLayout);
  LInner.Align := TAlignLayout.Top;
  LInner.Height := 40;
  LInner.Parent := FLayout;
  AddBox(LInner, 10, 10, 0, 0).Align := TAlignLayout.Client;

  FLayout.UpdateLayout;

  AssertSize(300, FLayout.Width);
  AssertSize(40, FLayout.Height);
end;

procedure TLayoutTests.Test_EmptyLayout_KeepsItsSize;
begin
  FLayout.Width := 120;
  FLayout.Height := 90;
  FLayout.AutoSize := True;

  AssertSize(120, FLayout.Width);
  AssertSize(90, FLayout.Height);
end;

procedure TLayoutTests.Test_MaxHeight_AppliesWithoutAutoSize;
begin
  FLayout.SizeConstraints.MaxHeight := 40;

  FLayout.Height := 500;

  AssertSize(40, FLayout.Height);
end;

procedure TLayoutTests.Test_MaxHeight_LimitsTheContent;
begin
  FLayout.AutoSize := True;
  AddBox(FLayout, 50, 100, 0, 0);
  FLayout.SizeConstraints.MaxHeight := 40;

  FLayout.UpdateLayout;

  AssertSize(40, FLayout.Height);
end;

procedure TLayoutTests.Test_MinHeight_AppliesToTheContent;
begin
  FLayout.AutoSize := True;
  AddBox(FLayout, 50, 20, 0, 0);

  FLayout.SizeConstraints.MinHeight := 100;

  AssertSize(100, FLayout.Height);
end;

procedure TLayoutTests.Test_MinHeight_WinsOverMaxHeight;
begin
  FLayout.AutoSize := True;
  AddBox(FLayout, 50, 20, 0, 0);

  FLayout.SizeConstraints.MinHeight := 100;
  FLayout.SizeConstraints.MaxHeight := 40;

  AssertSize(100, FLayout.Height);
end;

procedure TLayoutTests.Test_MinWidth_AppliesWithoutAutoSize;
begin
  FLayout.SizeConstraints.MinWidth := 80;

  FLayout.Width := 10;

  AssertSize(80, FLayout.Width);
end;

procedure TLayoutTests.Test_UpdateLayout_FollowsAChildWithoutAlign;
var
  LBox: TRectangle;
begin
  FLayout.AutoSize := True;
  LBox := AddBox(FLayout, 50, 20, 0, 0);

  // A child without Align does not tell the layout that it changed
  LBox.Height := 70;
  AssertSize(20, FLayout.Height);

  FLayout.UpdateLayout;
  AssertSize(70, FLayout.Height);
end;

initialization
  TDUnitX.RegisterTestFixture(TSizeConstraintsTests);
  TDUnitX.RegisterTestFixture(TFlowLayoutTests);
  TDUnitX.RegisterTestFixture(TLayoutTests);

end.
