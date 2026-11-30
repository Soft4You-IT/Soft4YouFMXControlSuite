unit Soft4You.FMX.Controls.Rating.Tests;

{
  DUnitX tests for TS4YRating: the value (limits, decimals, never rounded from the code), the size that follows the stars,
  the choice with the mouse for each step (whole, half, tenths, any value), the clear on a second tap, the drag, the keys, the
  read only mode, OnChange and the streaming.

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  System.Classes,
  System.Generics.Collections,
  System.SysUtils,
  System.UITypes,
  Data.Bind.Components,
  Data.Bind.ObjectScope,
  DUnitX.TestFramework,
  FMX.Controls,
  FMX.Forms,
  FMX.Types,
  Soft4You.FMX.Controls.Rating;

type
  // The data that the rating is bound to
  TProductItem = class
  private
    FName: string;
    FStars: Single;
  public
    constructor Create(const AName: string; const AStars: Single);

    property Name: string read FName write FName;
    property Stars: Single read FStars write FStars;
  end;

  // Counts the changes
  TChangeCounter = class
  private
    FCount: Integer;
  public
    procedure Handle(Sender: TObject);

    property Count: Integer read FCount;
  end;

  [TestFixture]
  TRatingTests = class
  private
    FCounter: TChangeCounter;
    FForm: TForm;
    FRating: TS4YRating;

    // Helper: a click of the left button at X, as the mouse does
    procedure ClickAt(const X: Single);

    // Helper: presses a key on the rating
    procedure PressKey(AKey: Word; AKeyChar: Char = #0);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestDefaults;
    [Test]
    procedure TestValueIsKeptInTheRange;
    [Test]
    procedure TestValueKeepsItsDecimals;
    [Test]
    procedure TestLoweringMaxValueLowersTheValue;
    [Test]
    procedure TestSizeFollowsTheStars;
    [Test]
    procedure TestSizeFollowsTheStarSize;
    [Test]
    procedure TestSizeFromTheStyle;
    [Test]
    procedure TestClickChoosesAWholeStar;
    [Test]
    procedure TestClickWithHalfStep;
    [Test]
    procedure TestClickWithTenthStep;
    [Test]
    procedure TestClickWithAnyValueStep;
    [Test]
    procedure TestGapAfterAStarCountsAsItsEnd;
    [Test]
    procedure TestLeftOfTheFirstStarIsZero;
    [Test]
    procedure TestSameValueAgainClearsIt;
    [Test]
    procedure TestAllowClearOff;
    [Test]
    procedure TestDragFollowsThePointerAndDoesNotClear;
    [Test]
    procedure TestReadOnlyIgnoresTheMouse;
    [Test]
    procedure TestReadOnlyIgnoresTheKeys;
    [Test]
    procedure TestReadOnlyCannotBeFocused;
    [Test]
    procedure TestArrowKeysUseTheStep;
    [Test]
    procedure TestArrowKeysWithAnyValueStepUseATenth;
    [Test]
    procedure TestHomeEndAndDigits;
    [Test]
    procedure TestOnChangeFiresOncePerChange;
    [Test]
    procedure TestValueFromTheCodeIsNotRounded;
    [Test]
    procedure TestDisplayValueFollowsWithoutAnimation;
    [Test]
    procedure TestAnimationReachesTheValueInAShownForm;
    [Test]
    procedure TestAnimatedOffShowsTheValueAtOnce;
    [Test]
    procedure TestStreaming;
  end;

  [TestFixture]
  TRatingBindingTests = class
  private
    FAdapter: TListBindSourceAdapter<TProductItem>;
    FBindings: TBindingsList;
    FForm: TForm;
    FItems: TObjectList<TProductItem>;
    FLink: TLinkControlToField;
    FRating: TS4YRating;
    FSource: TAdapterBindSource;

    // Helper: a click of the left button at X, as the mouse does
    procedure ClickAt(const X: Single);

    // Helper: binds the rating to the field Stars, with or without Track
    procedure Bind(const ATrack: Boolean);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestValueComesFromTheField;
    [Test]
    procedure TestValueFollowsTheCurrentRecord;
    [Test]
    procedure TestChangeOfTheUserGoesToTheFieldWithTrack;
    [Test]
    procedure TestChangeOfTheUserGoesToTheFieldWhenTheFocusIsLost;
    [Test]
    procedure TestValueFromTheLinkIsNotSentBack;
  end;

implementation

uses
  System.Math,
  System.Types,
  Fmx.Bind.Editors;

type
  // Reaches the protected members that the tests need
  TRatingAccess = class(TS4YRating)
  public
    procedure Down(const X: Single);
    procedure Move(const X: Single; const Pressed: Boolean);
    procedure Up(const X: Single);
    procedure Key(var AKey: Word; var AKeyChar: Char);
    procedure LoseFocus;
  end;

{ TProductItem }

constructor TProductItem.Create(const AName: string; const AStars: Single);
begin
  inherited Create;

  FName := AName;
  FStars := AStars;
end;

{ TRatingAccess }

procedure TRatingAccess.Down(const X: Single);
begin
  MouseDown(TMouseButton.mbLeft, [ssLeft], X, 5);
end;

procedure TRatingAccess.Key(var AKey: Word; var AKeyChar: Char);
begin
  KeyDown(AKey, AKeyChar, []);
end;

procedure TRatingAccess.LoseFocus;
begin
  DoExit;
end;

procedure TRatingAccess.Move(const X: Single; const Pressed: Boolean);
begin
  if Pressed then
  begin
    MouseMove([ssLeft], X, 5);
  end
  else
  begin
    MouseMove([], X, 5);
  end;
end;

procedure TRatingAccess.Up(const X: Single);
begin
  MouseUp(TMouseButton.mbLeft, [], X, 5);
end;

{ TChangeCounter }

procedure TChangeCounter.Handle(Sender: TObject);
begin
  Inc(FCount);
end;

{ TRatingTests }

procedure TRatingTests.ClickAt(const X: Single);
begin
  TRatingAccess(FRating).Down(X);
  TRatingAccess(FRating).Up(X);
end;

procedure TRatingTests.PressKey(AKey: Word; AKeyChar: Char);
var
  LKey: Word;
  LKeyChar: Char;
begin
  LKey := AKey;
  LKeyChar := AKeyChar;
  TRatingAccess(FRating).Key(LKey, LKeyChar);
end;

procedure TRatingTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 400, 300);
  FCounter := TChangeCounter.Create;

  FRating := TS4YRating.Create(FForm);
  FRating.Parent := FForm;
  // No animation: the displayed value is the value
  FRating.AnimationDuration := 0;
  FRating.OnChange := FCounter.Handle;
end;

procedure TRatingTests.TearDown;
begin
  FRating.OnChange := nil;
  FForm.Free;
  FCounter.Free;
end;

procedure TRatingTests.TestAllowClearOff;
begin
  FRating.AllowClear := False;
  FRating.Value := 3;

  ClickAt(60);

  Assert.AreEqual(3.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestArrowKeysUseTheStep;
begin
  FRating.Step := 0.5;
  FRating.Value := 2;

  PressKey(vkRight);
  Assert.AreEqual(2.5, Double(FRating.Value), 0.0001);

  PressKey(vkUp);
  Assert.AreEqual(3.0, Double(FRating.Value), 0.0001);

  PressKey(vkLeft);
  PressKey(vkDown);
  Assert.AreEqual(2.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestArrowKeysWithAnyValueStepUseATenth;
begin
  FRating.Step := 0;
  FRating.Value := 2;

  PressKey(vkRight);

  Assert.AreEqual(2.1, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestClickChoosesAWholeStar;
begin
  // The third star goes from 52 to 74 (stars of 22 with a space of 4)
  ClickAt(60);
  Assert.AreEqual(3.0, Double(FRating.Value), 0.0001);

  ClickAt(5);
  Assert.AreEqual(1.0, Double(FRating.Value), 0.0001);

  ClickAt(120);
  Assert.AreEqual(5.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestClickWithAnyValueStep;
begin
  FRating.Step := 0;

  // 8 pixels inside the third star: two stars and 8 / 22 of the third
  ClickAt(60);

  Assert.AreEqual(2 + 8 / 22, Double(FRating.Value), 0.001);
end;

procedure TRatingTests.TestClickWithHalfStep;
begin
  FRating.Step := 0.5;

  // The left half of the third star is the half star, the right half the whole one
  ClickAt(60);
  Assert.AreEqual(2.5, Double(FRating.Value), 0.0001);

  ClickAt(68);
  Assert.AreEqual(3.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestClickWithTenthStep;
begin
  FRating.Step := 0.1;

  ClickAt(60);

  Assert.AreEqual(2.4, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestDefaults;
begin
  Assert.AreEqual(0.0, Double(FRating.Value), 0.0001);
  Assert.AreEqual(5, FRating.MaxValue);
  Assert.AreEqual(1.0, Double(FRating.Step), 0.0001);
  Assert.AreEqual(4.0, Double(FRating.Spacing), 0.0001);
  Assert.IsTrue(FRating.AllowClear);
  Assert.IsTrue(FRating.AutoSize);
  Assert.IsFalse(FRating.ReadOnly);
  Assert.IsTrue(FRating.CanFocus);
end;

procedure TRatingTests.TestDisplayValueFollowsWithoutAnimation;
begin
  FRating.Value := 3.7;

  Assert.AreEqual(3.7, Double(FRating.DisplayValue), 0.0001);
end;

procedure TRatingTests.TestAnimationReachesTheValueInAShownForm;
var
  LForm: TForm;
  LRating: TS4YRating;
  LStart: Cardinal;
begin
  // With a scene the stars fill with an animation: the shown value has to arrive at the value
  LForm := TForm.CreateNew(nil);
  try
    LRating := TS4YRating.Create(LForm);
    LRating.Parent := LForm;
    LForm.Show;
    Application.ProcessMessages;
    Assert.IsNotNull(LRating.Scene);

    LRating.Value := 4.3;
    LStart := TThread.GetTickCount;

    while (Abs(LRating.DisplayValue - 4.3) > 0.001) and (TThread.GetTickCount - LStart < 2000) do
    begin
      Application.ProcessMessages;
      TThread.Sleep(5);
    end;

    Assert.AreEqual(4.3, Double(LRating.DisplayValue), 0.001);
  finally
    LForm.Free;
  end;
end;

procedure TRatingTests.TestAnimatedOffShowsTheValueAtOnce;
var
  LForm: TForm;
  LRating: TS4YRating;
begin
  LForm := TForm.CreateNew(nil);
  try
    LRating := TS4YRating.Create(LForm);
    LRating.Parent := LForm;
    LForm.Show;
    Application.ProcessMessages;
    LRating.Animated := False;

    LRating.Value := 4.3;

    Assert.AreEqual(4.3, Double(LRating.DisplayValue), 0.001);
  finally
    LForm.Free;
  end;
end;

procedure TRatingTests.TestDragFollowsThePointerAndDoesNotClear;
var
  LAccess: TRatingAccess;
begin
  LAccess := TRatingAccess(FRating);
  FRating.Value := 2;

  // The pointer goes down on the value that is already chosen, then moves to another one: no clear
  LAccess.Down(30);
  LAccess.Move(90, True);

  Assert.AreEqual(4.0, Double(FRating.Value), 0.0001);

  LAccess.Up(90);

  Assert.AreEqual(4.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestGapAfterAStarCountsAsItsEnd;
begin
  FRating.Step := 0.5;

  // 74 to 78 is the space after the third star
  ClickAt(76);

  Assert.AreEqual(3.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestHomeEndAndDigits;
begin
  FRating.Value := 2;

  PressKey(vkEnd);
  Assert.AreEqual(5.0, Double(FRating.Value), 0.0001);

  PressKey(vkHome);
  Assert.AreEqual(0.0, Double(FRating.Value), 0.0001);

  PressKey(0, '4');
  Assert.AreEqual(4.0, Double(FRating.Value), 0.0001);

  // A digit above the maximum is the maximum
  PressKey(0, '9');
  Assert.AreEqual(5.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestLeftOfTheFirstStarIsZero;
begin
  FRating.Value := 3;

  // The pointer dragged before the first star: not rated
  TRatingAccess(FRating).Down(60);
  TRatingAccess(FRating).Move(-10, True);
  TRatingAccess(FRating).Up(-10);

  Assert.AreEqual(0.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestLoweringMaxValueLowersTheValue;
begin
  FRating.Value := 5;

  FRating.MaxValue := 3;

  Assert.AreEqual(3.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestOnChangeFiresOncePerChange;
begin
  FRating.Value := 3;
  Assert.AreEqual(1, FCounter.Count);

  // The same value: nothing changed
  FRating.Value := 3;
  Assert.AreEqual(1, FCounter.Count);

  FRating.Value := 4;
  Assert.AreEqual(2, FCounter.Count);
end;

procedure TRatingTests.TestReadOnlyCannotBeFocused;
begin
  FRating.ReadOnly := True;

  Assert.IsFalse(FRating.CanFocus);

  FRating.ReadOnly := False;

  Assert.IsTrue(FRating.CanFocus);
end;

procedure TRatingTests.TestReadOnlyIgnoresTheKeys;
begin
  FRating.Value := 2;
  FRating.ReadOnly := True;

  PressKey(vkRight);
  PressKey(0, '5');

  Assert.AreEqual(2.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestReadOnlyIgnoresTheMouse;
begin
  FRating.Value := 2;
  FRating.ReadOnly := True;

  ClickAt(100);

  Assert.AreEqual(2.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestSameValueAgainClearsIt;
begin
  ClickAt(60);
  Assert.AreEqual(3.0, Double(FRating.Value), 0.0001);

  // Touching the same value again: not rated
  ClickAt(60);

  Assert.AreEqual(0.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestSizeFollowsTheStarSize;
begin
  FRating.StarSize := 30;

  Assert.AreEqual(5 * 30 + 4 * 4.0, Double(FRating.Width), 0.01);
  Assert.AreEqual(30.0, Double(FRating.Height), 0.01);

  FRating.Spacing := 10;

  Assert.AreEqual(5 * 30 + 4 * 10.0, Double(FRating.Width), 0.01);
end;

procedure TRatingTests.TestSizeFollowsTheStars;
begin
  FRating.MaxValue := 3;

  // Three stars of 22 with two spaces of 4
  Assert.AreEqual(3 * 22 + 2 * 4.0, Double(FRating.Width), 0.01);
  Assert.AreEqual(22.0, Double(FRating.Height), 0.01);
end;

procedure TRatingTests.TestSizeFromTheStyle;
begin
  FRating.ApplyStyleLookup;

  // The style of the platform gives the size of the star (22 on Windows)
  Assert.AreEqual(5 * 22 + 4 * 4.0, Double(FRating.Width), 0.01);
end;

procedure TRatingTests.TestStreaming;
var
  LLoaded: TS4YRating;
  LStream: TMemoryStream;
begin
  FRating.MaxValue := 7;
  FRating.Step := 0.1;
  FRating.Value := 3.4;
  FRating.ReadOnly := True;

  RegisterClass(TS4YRating);
  LStream := TMemoryStream.Create;
  try
    LStream.WriteComponent(FRating);
    LStream.Position := 0;
    LLoaded := TS4YRating.Create(nil);
    try
      LStream.ReadComponent(LLoaded);

      Assert.AreEqual(7, LLoaded.MaxValue);
      Assert.AreEqual(0.1, Double(LLoaded.Step), 0.0001);
      Assert.AreEqual(3.4, Double(LLoaded.Value), 0.0001);
      Assert.IsTrue(LLoaded.ReadOnly);
    finally
      LLoaded.Free;
    end;
  finally
    LStream.Free;
  end;
end;

procedure TRatingTests.TestValueFromTheCodeIsNotRounded;
begin
  FRating.Step := 1;

  FRating.Value := 4.37;

  Assert.AreEqual(4.37, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestValueIsKeptInTheRange;
begin
  FRating.Value := 9;
  Assert.AreEqual(5.0, Double(FRating.Value), 0.0001);

  FRating.Value := -2;
  Assert.AreEqual(0.0, Double(FRating.Value), 0.0001);
end;

procedure TRatingTests.TestValueKeepsItsDecimals;
begin
  FRating.Value := 2.25;

  Assert.AreEqual(2.25, Double(FRating.Value), 0.0001);
end;

{ TRatingBindingTests }

procedure TRatingBindingTests.Bind(const ATrack: Boolean);
begin
  FLink := TLinkControlToField.Create(FForm);
  FLink.Category := 'Quick Bindings';
  FLink.DataSource := FSource;
  FLink.FieldName := 'Stars';
  FLink.Control := FRating;
  FLink.Track := ATrack;
  FLink.Active := True;
end;

procedure TRatingBindingTests.ClickAt(const X: Single);
begin
  TRatingAccess(FRating).Down(X);
  TRatingAccess(FRating).Up(X);
end;

procedure TRatingBindingTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 400, 300);

  FRating := TS4YRating.Create(FForm);
  FRating.Parent := FForm;
  FRating.AnimationDuration := 0;

  FItems := TObjectList<TProductItem>.Create(True);
  FItems.Add(TProductItem.Create('Lamp', 2.5));
  FItems.Add(TProductItem.Create('Chair', 4.2));
  FAdapter := TListBindSourceAdapter<TProductItem>.Create(FForm, FItems, False);
  FSource := TAdapterBindSource.Create(FForm);
  FSource.Adapter := FAdapter;
  FSource.Active := True;

  FBindings := TBindingsList.Create(FForm);
end;

procedure TRatingBindingTests.TearDown;
begin
  FForm.Free;
  FItems.Free;
end;

procedure TRatingBindingTests.TestChangeOfTheUserGoesToTheFieldWhenTheFocusIsLost;
begin
  Bind(False);

  ClickAt(60);

  // Without Track the field is not changed yet
  Assert.AreEqual(2.5, Double(FItems[0].Stars), 0.0001);

  TRatingAccess(FRating).LoseFocus;
  FSource.Post;

  Assert.AreEqual(3.0, Double(FItems[0].Stars), 0.0001);
end;

procedure TRatingBindingTests.TestChangeOfTheUserGoesToTheFieldWithTrack;
begin
  Bind(True);

  // The third star: 3
  ClickAt(60);
  FSource.Post;

  Assert.AreEqual(3.0, Double(FItems[0].Stars), 0.0001);
end;

procedure TRatingBindingTests.TestValueComesFromTheField;
begin
  Bind(True);

  Assert.AreEqual(2.5, Double(FRating.Value), 0.0001);
end;

procedure TRatingBindingTests.TestValueFollowsTheCurrentRecord;
begin
  Bind(True);

  FSource.Next;

  Assert.AreEqual(4.2, Double(FRating.Value), 0.0001);

  FSource.Prior;

  Assert.AreEqual(2.5, Double(FRating.Value), 0.0001);
end;

procedure TRatingBindingTests.TestValueFromTheLinkIsNotSentBack;
begin
  Bind(True);

  FSource.Next;
  FSource.Prior;

  // The field gave the value: the dataset is not in edit mode because of it
  Assert.IsFalse(FSource.Editing);
  Assert.AreEqual(2.5, Double(FItems[0].Stars), 0.0001);
end;

initialization
  TDUnitX.RegisterTestFixture(TRatingTests);
  TDUnitX.RegisterTestFixture(TRatingBindingTests);

end.
