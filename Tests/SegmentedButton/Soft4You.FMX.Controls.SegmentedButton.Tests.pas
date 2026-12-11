unit Soft4You.FMX.Controls.SegmentedButton.Tests;

{
  DUnitX tests for TS4YSegmentedButton: the items, the choice of one item and of more items, OnChange, the mouse,
  the keys, the hint of each item, the size that follows the segments, the thumb, the streaming and the LiveBindings.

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
  Soft4You.FMX.Controls.SegmentedButton,
  Soft4You.FMX.Controls.SegmentedButton.Types;

type
  // The data that the segmented button is bound to
  TReportItem = class
  private
    FName: string;
    FPeriod: Integer;
  public
    constructor Create(const AName: string; const APeriod: Integer);

    property Name: string read FName write FName;
    property Period: Integer read FPeriod write FPeriod;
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
  TSegmentedButtonTests = class
  private
    FButton: TS4YSegmentedButton;
    FCounter: TChangeCounter;
    FForm: TForm;

    // Helper: adds an item for each text
    procedure AddItems(const ATexts: array of string);

    // Helper: a click of the left button in the middle of the item at AIndex
    procedure ClickItem(const AIndex: Integer);

    // Helper: presses a key on the segmented button
    procedure PressKey(AKey: Word; AKeyChar: Char = #0);

    // Helper: the middle of the item at AIndex, with segments of the same width
    function SegmentCenter(const AIndex: Integer): Single;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestDefaults;
    [Test]
    procedure TestItemDefaults;
    [Test]
    procedure TestAddWithBadge;
    [Test]
    procedure TestItemAssign;
    [Test]
    procedure TestItemIndexChoosesOneItem;
    [Test]
    procedure TestItemIndexMinusOneLeavesNoChoice;
    [Test]
    procedure TestItemIndexOutsideTheItems;
    [Test]
    procedure TestSelectedTrueUnchoosesTheOthers;
    [Test]
    procedure TestSelectedFalseOnTheChosenItem;
    [Test]
    procedure TestCodeCanChooseADisabledItem;
    [Test]
    procedure TestMultipleKeepsMoreItems;
    [Test]
    procedure TestItemIndexInMultipleUnchoosesTheOthers;
    [Test]
    procedure TestGoingToSingleKeepsTheFirst;
    [Test]
    procedure TestLoadedSingleWithMoreItemsKeepsTheFirst;
    [Test]
    procedure TestOnChangeFiresOncePerChange;
    [Test]
    procedure TestClickChoosesTheItem;
    [Test]
    procedure TestReleaseOnAnotherSegmentCancels;
    [Test]
    procedure TestClickOnADisabledItemDoesNothing;
    [Test]
    procedure TestClickInMultipleTogglesTheItem;
    [Test]
    procedure TestRightButtonDoesNothing;
    [Test]
    procedure TestArrowsChooseInSingle;
    [Test]
    procedure TestHomeAndEnd;
    [Test]
    procedure TestArrowsOnlyMoveInMultiple;
    [Test]
    procedure TestSpaceChoosesInSingle;
    [Test]
    procedure TestHintOfTheItem;
    [Test]
    procedure TestHintChangeHidesTheHintOnce;
    [Test]
    procedure TestAutoSizeEqualWidths;
    [Test]
    procedure TestContentWidthsDiffer;
    [Test]
    procedure TestAlignTopKeepsTheWidth;
    [Test]
    procedure TestThumbGoesToTheItemWithoutAnimation;
    [Test]
    procedure TestThumbReachesTheItemInAShownForm;
    [Test]
    procedure TestStreaming;
  end;

  [TestFixture]
  TSegmentedButtonBindingTests = class
  private
    FAdapter: TListBindSourceAdapter<TReportItem>;
    FBindings: TBindingsList;
    FButton: TS4YSegmentedButton;
    FForm: TForm;
    FItems: TObjectList<TReportItem>;
    FLink: TLinkControlToField;
    FSource: TAdapterBindSource;

    // Helper: binds the segmented button to the field Period, with or without Track
    procedure Bind(const ATrack: Boolean);

    // Helper: a click of the left button in the middle of the item at AIndex
    procedure ClickItem(const AIndex: Integer);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestItemIndexComesFromTheField;
    [Test]
    procedure TestItemIndexFollowsTheCurrentRecord;
    [Test]
    procedure TestChoiceOfTheUserGoesToTheFieldWithTrack;
    [Test]
    procedure TestChoiceOfTheUserGoesToTheFieldWhenTheFocusIsLost;
    [Test]
    procedure TestValueFromTheLinkIsNotSentBack;
  end;

implementation

uses
  System.Math,
  System.Types,
  Fmx.Bind.Editors;

const
  C_POINTER_Y = 5;

type
  // Reaches the protected members that the tests need
  TSegmentedButtonAccess = class(TS4YSegmentedButton)
  public
    procedure Down(const X: Single; const AButton: TMouseButton = TMouseButton.mbLeft);
    function HintShown: Boolean;
    function HintText: string;
    procedure Hover(const X: Single);
    procedure Key(var AKey: Word; var AKeyChar: Char);
    procedure LoseFocus;
    procedure Up(const X: Single; const AButton: TMouseButton = TMouseButton.mbLeft);
  end;

{ TReportItem }

constructor TReportItem.Create(const AName: string; const APeriod: Integer);
begin
  inherited Create;

  FName := AName;
  FPeriod := APeriod;
end;

{ TChangeCounter }

procedure TChangeCounter.Handle(Sender: TObject);
begin
  Inc(FCount);
end;

{ TSegmentedButtonAccess }

procedure TSegmentedButtonAccess.Down(const X: Single; const AButton: TMouseButton);
begin
  MouseDown(AButton, [ssLeft], X, C_POINTER_Y);
end;

function TSegmentedButtonAccess.HintShown: Boolean;
begin
  Result := HasHint;
end;

function TSegmentedButtonAccess.HintText: string;
begin
  Result := GetHintString;
end;

procedure TSegmentedButtonAccess.Hover(const X: Single);
begin
  MouseMove([], X, C_POINTER_Y);
end;

procedure TSegmentedButtonAccess.Key(var AKey: Word; var AKeyChar: Char);
begin
  KeyDown(AKey, AKeyChar, []);
end;

procedure TSegmentedButtonAccess.LoseFocus;
begin
  DoExit;
end;

procedure TSegmentedButtonAccess.Up(const X: Single; const AButton: TMouseButton);
begin
  MouseUp(AButton, [], X, C_POINTER_Y);
end;

{ TSegmentedButtonTests }

procedure TSegmentedButtonTests.AddItems(const ATexts: array of string);
begin
  for var I := 0 to High(ATexts) do
  begin
    FButton.Items.Add(ATexts[I]);
  end;
end;

procedure TSegmentedButtonTests.ClickItem(const AIndex: Integer);
begin
  TSegmentedButtonAccess(FButton).Down(SegmentCenter(AIndex));
  TSegmentedButtonAccess(FButton).Up(SegmentCenter(AIndex));
end;

procedure TSegmentedButtonTests.PressKey(AKey: Word; AKeyChar: Char);
var
  LKey: Word;
  LKeyChar: Char;
begin
  LKey := AKey;
  LKeyChar := AKeyChar;
  TSegmentedButtonAccess(FButton).Key(LKey, LKeyChar);
end;

function TSegmentedButtonTests.SegmentCenter(const AIndex: Integer): Single;
begin
  Result := FButton.Width * (AIndex + 0.5) / FButton.Items.Count;
end;

procedure TSegmentedButtonTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 400, 300);
  FCounter := TChangeCounter.Create;

  FButton := TS4YSegmentedButton.Create(FForm);
  FButton.Parent := FForm;
  // No animation: the thumb is at once on the chosen item
  FButton.AnimationDuration := 0;
  FButton.OnChange := FCounter.Handle;
end;

procedure TSegmentedButtonTests.TearDown;
begin
  FButton.OnChange := nil;
  FForm.Free;
  FCounter.Free;
end;

procedure TSegmentedButtonTests.TestAddWithBadge;
var
  LItem: TS4YSegmentedButtonItem;
begin
  LItem := FButton.Items.Add('Open', '9');

  Assert.AreEqual('Open', LItem.Text);
  Assert.AreEqual('9', LItem.Badge);

  LItem := FButton.Items.Add('All');

  Assert.AreEqual('All', LItem.Text);
  Assert.AreEqual('', LItem.Badge);
end;

procedure TSegmentedButtonTests.TestAlignTopKeepsTheWidth;
begin
  AddItems(['A', 'B']);

  FButton.Align := TAlignLayout.Top;

  // The parent gives the width, the style the height
  Assert.AreEqual(Double(FForm.ClientWidth), Double(FButton.Width), 0.01);
  Assert.AreEqual(32.0, Double(FButton.Height), 0.01);
end;

procedure TSegmentedButtonTests.TestArrowsChooseInSingle;
begin
  AddItems(['A', 'B', 'C']);
  FButton.Items[1].Enabled := False;
  FButton.ItemIndex := 0;

  // The disabled item is skipped
  PressKey(vkRight);
  Assert.AreEqual(2, FButton.ItemIndex);

  // At the end of the row the choice stays
  PressKey(vkDown);
  Assert.AreEqual(2, FButton.ItemIndex);

  PressKey(vkLeft);
  Assert.AreEqual(0, FButton.ItemIndex);
end;

procedure TSegmentedButtonTests.TestArrowsOnlyMoveInMultiple;
begin
  AddItems(['A', 'B', 'C']);
  FButton.SelectionMode := sbmMultiple;

  PressKey(vkRight);
  PressKey(vkRight);

  Assert.AreEqual(0, FButton.SelectedCount);
  Assert.AreEqual(0, FCounter.Count);

  // Space turns on the item of the focus ring, the second one, and then turns it off
  PressKey(0, ' ');
  Assert.IsTrue(FButton.Selected[1]);
  Assert.AreEqual(1, FButton.SelectedCount);

  PressKey(0, ' ');
  Assert.IsFalse(FButton.Selected[1]);
end;

procedure TSegmentedButtonTests.TestAutoSizeEqualWidths;
var
  LWidth: Single;
begin
  FButton.Items.Add('Everyone in the company');
  LWidth := FButton.Width;

  AddItems(['A', 'B']);

  // All the segments as wide as the widest one
  Assert.AreEqual(Double(3 * LWidth), Double(FButton.Width), 0.01);
  Assert.AreEqual(32.0, Double(FButton.Height), 0.01);
end;

procedure TSegmentedButtonTests.TestClickChoosesTheItem;
begin
  AddItems(['A', 'B', 'C']);

  ClickItem(2);
  Assert.AreEqual(2, FButton.ItemIndex);

  ClickItem(0);
  Assert.AreEqual(0, FButton.ItemIndex);
  Assert.AreEqual(1, FButton.SelectedCount);
end;

procedure TSegmentedButtonTests.TestClickInMultipleTogglesTheItem;
begin
  AddItems(['A', 'B', 'C']);
  FButton.SelectionMode := sbmMultiple;

  ClickItem(0);
  ClickItem(2);

  Assert.IsTrue(FButton.Selected[0]);
  Assert.IsTrue(FButton.Selected[2]);
  Assert.AreEqual(2, FButton.SelectedCount);

  ClickItem(0);

  Assert.IsFalse(FButton.Selected[0]);
  Assert.AreEqual(1, FButton.SelectedCount);
end;

procedure TSegmentedButtonTests.TestClickOnADisabledItemDoesNothing;
begin
  AddItems(['A', 'B', 'C']);
  FButton.ItemIndex := 0;
  FButton.Items[1].Enabled := False;

  ClickItem(1);

  Assert.AreEqual(0, FButton.ItemIndex);
end;

procedure TSegmentedButtonTests.TestCodeCanChooseADisabledItem;
begin
  AddItems(['A', 'B', 'C']);
  FButton.Items[1].Enabled := False;

  FButton.ItemIndex := 1;

  Assert.AreEqual(1, FButton.ItemIndex);
  Assert.IsTrue(FButton.Selected[1]);
end;

procedure TSegmentedButtonTests.TestContentWidthsDiffer;
var
  LWidth: Single;
begin
  FButton.Items.Add('Everyone in the company');
  LWidth := FButton.Width;
  AddItems(['A', 'B']);

  FButton.SegmentWidth := sbwContent;

  // Each segment as wide as its content: the short items take less than the long one
  Assert.IsTrue(FButton.Width < 3 * LWidth);
  Assert.IsTrue(FButton.Width > LWidth);
end;

procedure TSegmentedButtonTests.TestDefaults;
var
  LButton: TS4YSegmentedButton;
begin
  LButton := TS4YSegmentedButton.Create(nil);
  try
    Assert.AreEqual(0, LButton.Items.Count);
    Assert.AreEqual(-1, LButton.ItemIndex);
    Assert.AreEqual(0, LButton.SelectedCount);
    Assert.IsTrue(LButton.SelectionMode = sbmSingle);
    Assert.IsTrue(LButton.Variant = sbvTonal);
    Assert.IsTrue(LButton.SegmentWidth = sbwEqual);
    Assert.IsTrue(LButton.AutoSize);
    Assert.AreEqual(200, LButton.AnimationDuration);
    Assert.IsTrue(LButton.CanFocus);
  finally
    LButton.Free;
  end;
end;

procedure TSegmentedButtonTests.TestGoingToSingleKeepsTheFirst;
begin
  AddItems(['A', 'B', 'C']);
  FButton.SelectionMode := sbmMultiple;
  FButton.Selected[1] := True;
  FButton.Selected[2] := True;

  FButton.SelectionMode := sbmSingle;

  Assert.AreEqual(1, FButton.ItemIndex);
  Assert.AreEqual(1, FButton.SelectedCount);
end;

procedure TSegmentedButtonTests.TestHintChangeHidesTheHintOnce;
var
  LAccess: TSegmentedButtonAccess;
begin
  AddItems(['A', 'B', 'C', 'D']);
  FButton.Items[0].Hint := 'Hint A';
  FButton.Items[1].Hint := 'Hint B';
  FButton.Hint := 'Hint of the control';
  FButton.ShowHint := True;
  LAccess := TSegmentedButtonAccess(FButton);

  // Entering from no item changes the hint too: the first question of the form gets no hint
  LAccess.Hover(SegmentCenter(0));
  LAccess.HintShown;

  Assert.IsTrue(LAccess.HintShown);
  Assert.AreEqual('Hint A', LAccess.HintText);

  // Another hint: no hint for one question of the form, then the new one
  LAccess.Hover(SegmentCenter(1));

  Assert.IsFalse(LAccess.HintShown);
  Assert.IsTrue(LAccess.HintShown);
  Assert.AreEqual('Hint B', LAccess.HintText);

  // C and D show both the hint of the control: going from C to D the hint stays open
  LAccess.Hover(SegmentCenter(2));
  LAccess.HintShown;
  LAccess.Hover(SegmentCenter(3));

  Assert.IsTrue(LAccess.HintShown);
  Assert.AreEqual('Hint of the control', LAccess.HintText);
end;

procedure TSegmentedButtonTests.TestHintOfTheItem;
var
  LAccess: TSegmentedButtonAccess;
begin
  AddItems(['List', 'Grid']);
  FButton.Items[0].Hint := 'Show the items as a list';
  FButton.Hint := 'Hint of the control';
  FButton.ShowHint := True;
  LAccess := TSegmentedButtonAccess(FButton);

  LAccess.Hover(SegmentCenter(0));
  Assert.AreEqual('Show the items as a list', LAccess.HintText);

  // An item without a hint: the one of the control
  LAccess.Hover(SegmentCenter(1));
  Assert.AreEqual('Hint of the control', LAccess.HintText);
end;

procedure TSegmentedButtonTests.TestHomeAndEnd;
begin
  AddItems(['A', 'B', 'C', 'D']);
  FButton.Items[0].Enabled := False;
  FButton.Items[3].Enabled := False;
  FButton.ItemIndex := 1;

  // The first and the last enabled items
  PressKey(vkEnd);
  Assert.AreEqual(2, FButton.ItemIndex);

  PressKey(vkHome);
  Assert.AreEqual(1, FButton.ItemIndex);
end;

procedure TSegmentedButtonTests.TestItemAssign;
var
  LSource: TS4YSegmentedButtonItem;
  LTarget: TS4YSegmentedButtonItem;
begin
  LSource := FButton.Items.Add('Open', '9');
  LSource.Hint := 'The open tasks';
  LSource.ImageIndex := 3;
  LSource.Enabled := False;
  LSource.Tag := 42;
  LTarget := FButton.Items.Add;

  LTarget.Assign(LSource);

  Assert.AreEqual('Open', LTarget.Text);
  Assert.AreEqual('9', LTarget.Badge);
  Assert.AreEqual('The open tasks', LTarget.Hint);
  Assert.AreEqual(3, Integer(LTarget.ImageIndex));
  Assert.IsFalse(LTarget.Enabled);
  Assert.AreEqual(NativeInt(42), LTarget.Tag);
end;

procedure TSegmentedButtonTests.TestItemDefaults;
var
  LItem: TS4YSegmentedButtonItem;
begin
  LItem := FButton.Items.Add;

  Assert.AreEqual('', LItem.Text);
  Assert.AreEqual('', LItem.Badge);
  Assert.AreEqual('', LItem.Hint);
  Assert.IsTrue(LItem.Enabled);
  Assert.AreEqual(-1, Integer(LItem.ImageIndex));
  Assert.IsFalse(LItem.Selected);
  Assert.AreEqual(NativeInt(0), LItem.Tag);
end;

procedure TSegmentedButtonTests.TestItemIndexChoosesOneItem;
begin
  AddItems(['A', 'B', 'C']);

  FButton.ItemIndex := 1;

  Assert.AreEqual(1, FButton.ItemIndex);
  Assert.IsFalse(FButton.Selected[0]);
  Assert.IsTrue(FButton.Selected[1]);
  Assert.IsFalse(FButton.Selected[2]);
  Assert.AreEqual(1, FButton.SelectedCount);

  FButton.ItemIndex := 2;

  Assert.IsFalse(FButton.Selected[1]);
  Assert.IsTrue(FButton.Items[2].Selected);
end;

procedure TSegmentedButtonTests.TestItemIndexInMultipleUnchoosesTheOthers;
begin
  AddItems(['A', 'B', 'C']);
  FButton.SelectionMode := sbmMultiple;
  FButton.Selected[0] := True;
  FButton.Selected[1] := True;

  FButton.ItemIndex := 2;

  Assert.AreEqual(2, FButton.ItemIndex);
  Assert.AreEqual(1, FButton.SelectedCount);
end;

procedure TSegmentedButtonTests.TestItemIndexMinusOneLeavesNoChoice;
begin
  AddItems(['A', 'B', 'C']);
  FButton.ItemIndex := 1;

  FButton.ItemIndex := -1;

  Assert.AreEqual(-1, FButton.ItemIndex);
  Assert.AreEqual(0, FButton.SelectedCount);
end;

procedure TSegmentedButtonTests.TestItemIndexOutsideTheItems;
begin
  AddItems(['A', 'B', 'C']);
  FButton.ItemIndex := 1;

  FButton.ItemIndex := 7;

  Assert.AreEqual(-1, FButton.ItemIndex);
  Assert.AreEqual(0, FButton.SelectedCount);
end;

procedure TSegmentedButtonTests.TestLoadedSingleWithMoreItemsKeepsTheFirst;
const
  C_FORM_TEXT =
    'object LoadedButton: TS4YSegmentedButton' + sLineBreak +
    '  Items = <' + sLineBreak +
    '    item' + sLineBreak +
    '      Text = ''A''' + sLineBreak +
    '    end' + sLineBreak +
    '    item' + sLineBreak +
    '      Selected = True' + sLineBreak +
    '      Text = ''B''' + sLineBreak +
    '    end' + sLineBreak +
    '    item' + sLineBreak +
    '      Selected = True' + sLineBreak +
    '      Text = ''C''' + sLineBreak +
    '    end>' + sLineBreak +
    'end';
var
  LBinary: TMemoryStream;
  LLoaded: TS4YSegmentedButton;
  LText: TStringStream;
begin
  RegisterClass(TS4YSegmentedButton);
  LText := TStringStream.Create(C_FORM_TEXT);
  LBinary := TMemoryStream.Create;
  try
    ObjectTextToBinary(LText, LBinary);
    LBinary.Position := 0;
    LLoaded := TS4YSegmentedButton.Create(nil);
    try
      LBinary.ReadComponent(LLoaded);

      Assert.AreEqual(1, LLoaded.ItemIndex);
      Assert.AreEqual(1, LLoaded.SelectedCount);
    finally
      LLoaded.Free;
    end;
  finally
    LBinary.Free;
    LText.Free;
  end;
end;

procedure TSegmentedButtonTests.TestMultipleKeepsMoreItems;
begin
  AddItems(['A', 'B', 'C']);
  FButton.SelectionMode := sbmMultiple;

  FButton.Selected[2] := True;
  FButton.Selected[1] := True;

  Assert.AreEqual(2, FButton.SelectedCount);
  // ItemIndex is the first chosen item
  Assert.AreEqual(1, FButton.ItemIndex);
end;

procedure TSegmentedButtonTests.TestOnChangeFiresOncePerChange;
begin
  AddItems(['A', 'B', 'C']);

  FButton.ItemIndex := 1;
  Assert.AreEqual(1, FCounter.Count);

  // The same item: nothing changed
  FButton.ItemIndex := 1;
  Assert.AreEqual(1, FCounter.Count);

  ClickItem(2);
  Assert.AreEqual(2, FCounter.Count);

  ClickItem(2);
  Assert.AreEqual(2, FCounter.Count);
end;

procedure TSegmentedButtonTests.TestReleaseOnAnotherSegmentCancels;
var
  LAccess: TSegmentedButtonAccess;
begin
  AddItems(['A', 'B', 'C']);
  FButton.ItemIndex := 0;
  LAccess := TSegmentedButtonAccess(FButton);

  LAccess.Down(SegmentCenter(1));
  LAccess.Up(SegmentCenter(2));

  Assert.AreEqual(0, FButton.ItemIndex);
  Assert.AreEqual(1, FCounter.Count);
end;

procedure TSegmentedButtonTests.TestRightButtonDoesNothing;
var
  LAccess: TSegmentedButtonAccess;
begin
  AddItems(['A', 'B', 'C']);
  FButton.ItemIndex := 0;
  LAccess := TSegmentedButtonAccess(FButton);

  LAccess.Down(SegmentCenter(2), TMouseButton.mbRight);
  LAccess.Up(SegmentCenter(2), TMouseButton.mbRight);

  Assert.AreEqual(0, FButton.ItemIndex);
end;

procedure TSegmentedButtonTests.TestSelectedFalseOnTheChosenItem;
begin
  AddItems(['A', 'B', 'C']);
  FButton.ItemIndex := 1;

  FButton.Selected[1] := False;

  Assert.AreEqual(-1, FButton.ItemIndex);
  Assert.AreEqual(0, FButton.SelectedCount);
end;

procedure TSegmentedButtonTests.TestSelectedTrueUnchoosesTheOthers;
begin
  AddItems(['A', 'B', 'C']);
  FButton.ItemIndex := 0;

  FButton.Selected[2] := True;

  Assert.AreEqual(2, FButton.ItemIndex);
  Assert.IsFalse(FButton.Selected[0]);
  Assert.AreEqual(1, FButton.SelectedCount);
end;

procedure TSegmentedButtonTests.TestSpaceChoosesInSingle;
begin
  AddItems(['A', 'B', 'C']);
  // The focus ring stays on the third item when the choice is taken away
  FButton.ItemIndex := 2;
  FButton.ItemIndex := -1;

  PressKey(0, ' ');

  Assert.AreEqual(2, FButton.ItemIndex);
end;

procedure TSegmentedButtonTests.TestStreaming;
var
  LBinary: TMemoryStream;
  LLoaded: TS4YSegmentedButton;
  LText: TStringStream;
begin
  FButton.SelectionMode := sbmMultiple;
  FButton.Variant := sbvOutlined;
  FButton.SegmentWidth := sbwContent;
  FButton.AnimationDuration := 350;
  FButton.Items.Add('Open', '9');
  FButton.Items.Add('Done');
  FButton.Items.Add('All');
  FButton.Items[0].Hint := 'The open tasks';
  FButton.Items[0].ImageIndex := 2;
  FButton.Items[0].Tag := 7;
  FButton.Items[1].Enabled := False;
  FButton.Selected[0] := True;
  FButton.Selected[2] := True;

  RegisterClass(TS4YSegmentedButton);
  LBinary := TMemoryStream.Create;
  LText := TStringStream.Create;
  try
    LBinary.WriteComponent(FButton);

    // The choice is kept in the items, not in ItemIndex
    LBinary.Position := 0;
    ObjectBinaryToText(LBinary, LText);
    Assert.IsFalse(LText.DataString.Contains('ItemIndex'));

    LBinary.Position := 0;
    LLoaded := TS4YSegmentedButton.Create(nil);
    try
      LBinary.ReadComponent(LLoaded);

      Assert.IsTrue(LLoaded.SelectionMode = sbmMultiple);
      Assert.IsTrue(LLoaded.Variant = sbvOutlined);
      Assert.IsTrue(LLoaded.SegmentWidth = sbwContent);
      Assert.AreEqual(350, LLoaded.AnimationDuration);
      Assert.AreEqual(3, LLoaded.Items.Count);
      Assert.AreEqual('Open', LLoaded.Items[0].Text);
      Assert.AreEqual('9', LLoaded.Items[0].Badge);
      Assert.AreEqual('The open tasks', LLoaded.Items[0].Hint);
      Assert.AreEqual(2, Integer(LLoaded.Items[0].ImageIndex));
      Assert.AreEqual(NativeInt(7), LLoaded.Items[0].Tag);
      Assert.IsFalse(LLoaded.Items[1].Enabled);
      Assert.IsTrue(LLoaded.Selected[0]);
      Assert.IsFalse(LLoaded.Selected[1]);
      Assert.IsTrue(LLoaded.Selected[2]);
    finally
      LLoaded.Free;
    end;
  finally
    LText.Free;
    LBinary.Free;
  end;
end;

procedure TSegmentedButtonTests.TestThumbGoesToTheItemWithoutAnimation;
begin
  AddItems(['A', 'B', 'C']);

  FButton.ItemIndex := 2;
  Assert.AreEqual(2.0, Double(FButton.ThumbPosition), 0.0001);

  FButton.ItemIndex := 0;
  Assert.AreEqual(0.0, Double(FButton.ThumbPosition), 0.0001);

  // No item chosen: no thumb
  FButton.ItemIndex := -1;
  Assert.AreEqual(-1.0, Double(FButton.ThumbPosition), 0.0001);
end;

procedure TSegmentedButtonTests.TestThumbReachesTheItemInAShownForm;
var
  LButton: TS4YSegmentedButton;
  LForm: TForm;
  LStart: Cardinal;
begin
  // With a scene the thumb slides with an animation: it has to arrive at the chosen item
  LForm := TForm.CreateNew(nil);
  try
    LButton := TS4YSegmentedButton.Create(LForm);
    LButton.Parent := LForm;
    LButton.Items.Add('A');
    LButton.Items.Add('B');
    LButton.Items.Add('C');
    LButton.ItemIndex := 0;
    LForm.Show;
    Application.ProcessMessages;
    Assert.IsNotNull(LButton.Scene);

    LButton.ItemIndex := 2;
    LStart := TThread.GetTickCount;

    while (Abs(LButton.ThumbPosition - 2) > 0.001) and (TThread.GetTickCount - LStart < 2000) do
    begin
      Application.ProcessMessages;
      TThread.Sleep(5);
    end;

    Assert.AreEqual(2.0, Double(LButton.ThumbPosition), 0.001);
  finally
    LForm.Free;
  end;
end;

{ TSegmentedButtonBindingTests }

procedure TSegmentedButtonBindingTests.Bind(const ATrack: Boolean);
begin
  FLink := TLinkControlToField.Create(FForm);
  FLink.Category := 'Quick Bindings';
  FLink.DataSource := FSource;
  FLink.FieldName := 'Period';
  FLink.Control := FButton;
  FLink.Track := ATrack;
  FLink.Active := True;
end;

procedure TSegmentedButtonBindingTests.ClickItem(const AIndex: Integer);
var
  LX: Single;
begin
  LX := FButton.Width * (AIndex + 0.5) / FButton.Items.Count;
  TSegmentedButtonAccess(FButton).Down(LX);
  TSegmentedButtonAccess(FButton).Up(LX);
end;

procedure TSegmentedButtonBindingTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 400, 300);

  FButton := TS4YSegmentedButton.Create(FForm);
  FButton.Parent := FForm;
  FButton.AnimationDuration := 0;
  FButton.Items.Add('Day');
  FButton.Items.Add('Week');
  FButton.Items.Add('Month');

  FItems := TObjectList<TReportItem>.Create(True);
  FItems.Add(TReportItem.Create('Sales', 1));
  FItems.Add(TReportItem.Create('Costs', 2));
  FAdapter := TListBindSourceAdapter<TReportItem>.Create(FForm, FItems, False);
  FSource := TAdapterBindSource.Create(FForm);
  FSource.Adapter := FAdapter;
  FSource.Active := True;

  FBindings := TBindingsList.Create(FForm);
end;

procedure TSegmentedButtonBindingTests.TearDown;
begin
  FForm.Free;
  FItems.Free;
end;

procedure TSegmentedButtonBindingTests.TestChoiceOfTheUserGoesToTheFieldWhenTheFocusIsLost;
begin
  Bind(False);

  ClickItem(2);

  // Without Track the field is not changed yet
  Assert.AreEqual(1, FItems[0].Period);

  TSegmentedButtonAccess(FButton).LoseFocus;
  FSource.Post;

  Assert.AreEqual(2, FItems[0].Period);
end;

procedure TSegmentedButtonBindingTests.TestChoiceOfTheUserGoesToTheFieldWithTrack;
begin
  Bind(True);

  ClickItem(0);
  FSource.Post;

  Assert.AreEqual(0, FItems[0].Period);
end;

procedure TSegmentedButtonBindingTests.TestItemIndexComesFromTheField;
begin
  Bind(True);

  Assert.AreEqual(1, FButton.ItemIndex);
end;

procedure TSegmentedButtonBindingTests.TestItemIndexFollowsTheCurrentRecord;
begin
  Bind(True);

  FSource.Next;

  Assert.AreEqual(2, FButton.ItemIndex);

  FSource.Prior;

  Assert.AreEqual(1, FButton.ItemIndex);
end;

procedure TSegmentedButtonBindingTests.TestValueFromTheLinkIsNotSentBack;
begin
  Bind(True);

  FSource.Next;
  FSource.Prior;

  // The field gave the index: the dataset is not in edit mode because of it
  Assert.IsFalse(FSource.Editing);
  Assert.AreEqual(1, FItems[0].Period);
end;

initialization
  TDUnitX.RegisterTestFixture(TSegmentedButtonTests);
  TDUnitX.RegisterTestFixture(TSegmentedButtonBindingTests);

end.
