unit Soft4You.FMX.Controls.Card.Tests;

{
  DUnitX tests for TS4YCard: the content area, the parts of the header and of the footer filled with lists of
  controls (each in its own area), the elevation, the clickable card and the streaming of the form.

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  System.Classes,
  System.Types,
  DUnitX.TestFramework,
  FMX.Controls,
  FMX.Forms,
  FMX.StdCtrls,
  FMX.Types,
  Soft4You.FMX.Controls.Card;

type
  // Counts the clicks
  TClickCounter = class
  private
    FCount: Integer;
  public
    procedure Handle(Sender: TObject);

    property Count: Integer read FCount;
  end;

  [TestFixture]
  TCardTests = class
  private
    const
      C_CARD_WIDTH = 300;
      C_CARD_HEIGHT = 200;
    var
      FCard: TS4YCard;
      FForm: TForm;

    // Helper: the content area, the TS4YCardContent child of the card (the areas of the parts are plain TContent)
    function FindContent: TControl;

    // Helper: the position of the control in the coordinates of the card, whatever its parent is
    function PositionInCard(const AControl: TControl): TPointF;

    // Helper: a button of the given size, owned by the form and put on the card
    function AddButton(const AName: string; AWidth, AHeight: Single): TButton;

    // Helper: the part of the style with the given name
    function FindPart(const AName: string): TFmxObject;

    // Helper: compares with a tolerance, which the Single type needs
    procedure AssertNear(AExpected, AActual: Single);

    // Helper: sends a key to the card
    procedure PressKey(AKey: Word; AKeyChar: Char);
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;

    [Test] procedure Test_Defaults;
    [Test] procedure Test_ObjectAdded_GoesToTheContent;
    [Test] procedure Test_NoHeader_ContentStartsAtTheTop;
    [Test] procedure Test_Title_OpensTheHeaderAboveTheContent;
    [Test] procedure Test_Title_HeightFollowsTheFont;
    [Test] procedure Test_Subtitle_WrappedTextTakesMoreRoom;
    [Test] procedure Test_Footer_OnlyWithShowFooter;
    [Test] procedure Test_HeaderSeparator_OnlyWithContent;
    [Test] procedure Test_MenuButton_HiddenByDefault;
    [Test] procedure Test_MenuButton_AtTheEndOfTheHeader;
    [Test] procedure Test_MenuButton_EndControlsOnItsLeft;
    [Test] procedure Test_MenuButton_OpensTheHeader;
    [Test] procedure Test_MenuButton_ClickFiresTheEvent;
    [Test] procedure Test_MenuButton_ClickDoesNotClickTheCard;
    [Test] procedure Test_MenuButton_PopupPointIsUnderIt;
    [Test] procedure Test_HeaderEnd_ControlAtTheRightEdge;
    [Test] procedure Test_HeaderStart_ControlAtTheLeftEdge;
    [Test] procedure Test_HeaderEnd_ControlsInTheOrderOfTheList;
    [Test] procedure Test_HeaderControl_OpensTheHeader;
    [Test] procedure Test_Footer_ControlAtTheBottomRight;
    [Test] procedure Test_Control_OfTheForm_BecomesAChildOfTheCard;
    [Test] procedure Test_Control_GoesToTheAreaOfItsPart;
    [Test] procedure Test_Areas_ClipTheirControls;
    [Test] procedure Test_Footer_Hidden_HidesItsControls;
    [Test] procedure Test_Control_Removed_GoesBackToTheContent;
    [Test] procedure Test_Control_AlignBecomesNone;
    [Test] procedure Test_Control_InOnePartOnly;
    [Test] procedure Test_Control_Freed_LeavesTheList;
    [Test] procedure Test_Card_Freed_WithControls_DoesNotRaise;
    [Test] procedure Test_Elevation_ShowsOneShadow;
    [Test] procedure Test_Elevation_IsKeptInRange;
    [Test] procedure Test_Clickable_EnterClicks;
    [Test] procedure Test_NotClickable_EnterDoesNothing;
    [Test] procedure Test_Streaming_KeepsTheListsAndTheContent;
    [Test] procedure Test_Streaming_ControlsOfAllTheParts_GoToTheirAreas;
    [Test] procedure Test_Streaming_KeepsTheStandardProperties;
  end;

implementation

uses
  System.SysUtils,
  System.Math,
  System.UITypes,
  FMX.Objects;

type
  // Clicks a control, as a tap does
  TControlAccess = class(TControl)
  public
    procedure DoClick;
  end;

  // Gives access to the parts of the style
  TCardAccess = class(TS4YCard)
  public
    function Part(const AName: string): TFmxObject;
    procedure Press(var AKey: Word; var AKeyChar: Char);
  end;

procedure TControlAccess.DoClick;
begin
  Click;
end;

function TCardAccess.Part(const AName: string): TFmxObject;
begin
  Result := FindStyleResource(AName);
end;

procedure TCardAccess.Press(var AKey: Word; var AKeyChar: Char);
begin
  KeyDown(AKey, AKeyChar, []);
end;

{ TClickCounter }

procedure TClickCounter.Handle(Sender: TObject);
begin
  Inc(FCount);
end;

{ TCardTests }

function TCardTests.AddButton(const AName: string; AWidth, AHeight: Single): TButton;
begin
  Result := TButton.Create(FForm);
  Result.Name := AName;
  Result.SetBounds(0, 0, AWidth, AHeight);
  Result.Parent := FForm;
end;

procedure TCardTests.AssertNear(AExpected, AActual: Single);
begin
  Assert.AreEqual(Double(AExpected), Double(AActual), 0.5);
end;

function TCardTests.FindContent: TControl;
var
  LIndex: Integer;
begin
  Result := nil;

  for LIndex := 0 to FCard.ChildrenCount - 1 do
  begin
    if FCard.Children[LIndex].ClassName = 'TS4YCardContent' then
    begin
      Result := TControl(FCard.Children[LIndex]);
      Exit;
    end;
  end;
end;

function TCardTests.PositionInCard(const AControl: TControl): TPointF;
begin
  Result := FCard.AbsoluteToLocal(AControl.LocalToAbsolute(TPointF.Zero));
end;

function TCardTests.FindPart(const AName: string): TFmxObject;
begin
  Result := TCardAccess(FCard).Part(AName);
end;

procedure TCardTests.PressKey(AKey: Word; AKeyChar: Char);
var
  LKey: Word;
  LKeyChar: Char;
begin
  LKey := AKey;
  LKeyChar := AKeyChar;

  TCardAccess(FCard).Press(LKey, LKeyChar);
end;

procedure TCardTests.Setup;
begin
  FForm := TForm.CreateNew(nil);

  FCard := TS4YCard.Create(FForm);
  FCard.Name := 'Card1';
  FCard.SetBounds(0, 0, C_CARD_WIDTH, C_CARD_HEIGHT);
  FCard.Parent := FForm;
  FCard.ApplyStyleLookup;
end;

procedure TCardTests.TearDown;
begin
  FForm.Free;
end;

procedure TCardTests.Test_Card_Freed_WithControls_DoesNotRaise;
begin
  FCard.HeaderEndControls.Add(AddButton('ButtonEnd', 80, 24));
  FCard.FooterControls.Add(AddButton('ButtonFooter', 80, 24));
  FCard.ShowFooter := True;

  // The controls of the card are children of it, and go with it
  FCard.Free;
  FCard := nil;

  Assert.IsNull(FForm.FindComponent('Card1'));
  Assert.IsNull(FForm.FindComponent('ButtonEnd'));
end;

procedure TCardTests.Test_Clickable_EnterClicks;
var
  LCounter: TClickCounter;
begin
  LCounter := TClickCounter.Create;
  try
    FCard.OnClick := LCounter.Handle;
    FCard.Clickable := True;

    PressKey(vkReturn, #13);

    Assert.AreEqual(1, LCounter.Count);
  finally
    FCard.OnClick := nil;
    LCounter.Free;
  end;
end;

procedure TCardTests.Test_Control_AlignBecomesNone;
var
  LButton: TButton;
begin
  LButton := AddButton('Button1', 80, 24);
  LButton.Align := TAlignLayout.Client;

  FCard.HeaderEndControls.Add(LButton);

  Assert.IsTrue(LButton.Align = TAlignLayout.None);
end;

procedure TCardTests.Test_Control_Freed_LeavesTheList;
var
  LButton: TButton;
begin
  LButton := AddButton('Button1', 80, 24);
  FCard.HeaderEndControls.Add(LButton);
  Assert.AreEqual(1, FCard.HeaderEndControls.Count);

  LButton.Free;

  Assert.AreEqual(0, FCard.HeaderEndControls.Count);
end;

procedure TCardTests.Test_Control_InOnePartOnly;
var
  LButton: TButton;
begin
  LButton := AddButton('Button1', 80, 24);
  FCard.HeaderStartControls.Add(LButton);

  FCard.FooterControls.Add(LButton);

  Assert.AreEqual(0, FCard.HeaderStartControls.Count);
  Assert.AreEqual(1, FCard.FooterControls.Count);
end;

procedure TCardTests.Test_Control_OfTheForm_BecomesAChildOfTheCard;
var
  LButton: TButton;
begin
  LButton := AddButton('Button1', 80, 24);
  Assert.IsTrue(LButton.Parent = FForm);

  FCard.HeaderEndControls.Add(LButton);

  Assert.IsTrue(LButton.Parent <> FForm, 'The control is still a child of the form');
  Assert.IsTrue(LButton.Parent.Parent = FCard, 'The control is not in an area of the card');
end;

procedure TCardTests.Test_Control_GoesToTheAreaOfItsPart;
var
  LEnd: TButton;
  LFooter: TButton;
  LStart: TButton;
begin
  LStart := AddButton('ButtonStart', 40, 40);
  LEnd := AddButton('ButtonEnd', 40, 40);
  LFooter := AddButton('ButtonFooter', 40, 40);

  FCard.HeaderStartControls.Add(LStart);
  FCard.HeaderEndControls.Add(LEnd);
  FCard.FooterControls.Add(LFooter);

  // An area for each part, none of them the content
  Assert.IsTrue(LStart.Parent <> LEnd.Parent, 'Start and end share an area');
  Assert.IsTrue(LStart.Parent <> LFooter.Parent, 'Start and footer share an area');
  Assert.IsTrue(LEnd.Parent <> LFooter.Parent, 'End and footer share an area');
  Assert.IsTrue(LStart.Parent <> FindContent, 'The start control is in the content');
  Assert.IsTrue(LEnd.Parent <> FindContent, 'The end control is in the content');
  Assert.IsTrue(LFooter.Parent <> FindContent, 'The footer control is in the content');
end;

procedure TCardTests.Test_Areas_ClipTheirControls;
var
  LButton: TButton;
begin
  LButton := AddButton('Button1', 40, 40);
  FCard.FooterControls.Add(LButton);

  Assert.IsTrue(FindContent.ClipChildren, 'The content does not clip');
  Assert.IsTrue(TControl(LButton.Parent).ClipChildren, 'The area of the part does not clip');
end;

procedure TCardTests.Test_Footer_Hidden_HidesItsControls;
var
  LButton: TButton;
begin
  LButton := AddButton('Button1', 80, 24);
  FCard.FooterControls.Add(LButton);

  // The footer is off: the control does not stay over the content
  Assert.IsFalse(LButton.ParentedVisible, 'The footer control shows without the footer');

  FCard.ShowFooter := True;

  Assert.IsTrue(LButton.ParentedVisible, 'The footer control is hidden with the footer');

  FCard.ShowFooter := False;

  Assert.IsFalse(LButton.ParentedVisible, 'The footer control stays when the footer goes');
end;

procedure TCardTests.Test_Control_Removed_GoesBackToTheContent;
var
  LBefore: TPointF;
  LButton: TButton;
begin
  LButton := AddButton('Button1', 80, 24);
  FCard.HeaderEndControls.Add(LButton);
  LBefore := PositionInCard(LButton);

  FCard.HeaderEndControls.Remove(LButton);

  Assert.IsTrue(LButton.Parent = FindContent, 'The control did not go back to the content');
  AssertNear(LBefore.X, PositionInCard(LButton).X);
  AssertNear(LBefore.Y, PositionInCard(LButton).Y);
end;

procedure TCardTests.Test_Defaults;
begin
  Assert.IsFalse(FCard.ShowFooter);
  Assert.IsFalse(FCard.Clickable);
  Assert.AreEqual(TS4YCard.C_DEFAULT_ELEVATION, FCard.Elevation);
  Assert.IsTrue(FCard.CornerRadius < 0);
  Assert.AreEqual(0, FCard.HeaderStartControls.Count);
  Assert.AreEqual(0, FCard.HeaderEndControls.Count);
  Assert.AreEqual(0, FCard.FooterControls.Count);
end;

procedure TCardTests.Test_Elevation_IsKeptInRange;
begin
  FCard.Elevation := 9;
  Assert.AreEqual(TS4YCard.C_MAX_ELEVATION, FCard.Elevation);

  FCard.Elevation := -4;
  Assert.AreEqual(0, FCard.Elevation);
end;

procedure TCardTests.Test_Elevation_ShowsOneShadow;
var
  LLevel: Integer;
begin
  Assert.IsNotNull(FindPart('shadow1'), 'The style has no shadow1');

  for LLevel := 0 to TS4YCard.C_MAX_ELEVATION do
  begin
    FCard.Elevation := LLevel;

    Assert.AreEqual(LLevel = 1, TControl(FindPart('shadow1')).Visible, 'shadow1 at ' + IntToStr(LLevel));
    Assert.AreEqual(LLevel = 2, TControl(FindPart('shadow2')).Visible, 'shadow2 at ' + IntToStr(LLevel));
    Assert.AreEqual(LLevel = 3, TControl(FindPart('shadow3')).Visible, 'shadow3 at ' + IntToStr(LLevel));
  end;
end;

procedure TCardTests.Test_Footer_ControlAtTheBottomRight;
var
  LButton: TButton;
begin
  LButton := AddButton('Button1', 80, 24);
  FCard.FooterControls.Add(LButton);
  FCard.ShowFooter := True;

  AssertNear(C_CARD_WIDTH - FCard.FooterPadding.Right, PositionInCard(LButton).X + LButton.Width);
  Assert.IsTrue(PositionInCard(LButton).Y > C_CARD_HEIGHT / 2, 'The button is not in the lower half');
  Assert.IsTrue(PositionInCard(LButton).Y + LButton.Height <= C_CARD_HEIGHT, 'The button is outside the card');
end;

procedure TCardTests.Test_Footer_OnlyWithShowFooter;
var
  LContent: TControl;
  LWithout: Single;
begin
  LContent := FindContent;
  LWithout := LContent.Padding.Bottom;

  FCard.ShowFooter := True;

  Assert.IsTrue(LContent.Padding.Bottom > LWithout, 'The footer takes no room');

  FCard.ShowFooter := False;

  AssertNear(LWithout, LContent.Padding.Bottom);
end;

procedure TCardTests.Test_HeaderSeparator_OnlyWithContent;
var
  LLabel: TLabel;
begin
  FCard.Title := 'Orders';

  // A header alone: the line under it would lead nowhere
  Assert.IsFalse(TControl(FindPart('headerseparator')).Visible, 'The separator shows without content');

  LLabel := TLabel.Create(FForm);
  LLabel.Parent := FCard;

  Assert.IsTrue(TControl(FindPart('headerseparator')).Visible, 'The separator is hidden with content');

  LLabel.Free;

  Assert.IsFalse(TControl(FindPart('headerseparator')).Visible, 'The separator stays when the content goes');
end;

procedure TCardTests.Test_MenuButton_AtTheEndOfTheHeader;
var
  LPart: TControl;
begin
  FCard.ShowMenuButton := True;
  LPart := TControl(FindPart('menubutton'));

  Assert.IsTrue(LPart.Visible, 'The menu button is not shown');
  AssertNear(C_CARD_WIDTH - FCard.HeaderPadding.Right, PositionInCard(LPart).X + LPart.Width);
  Assert.IsTrue(PositionInCard(LPart).Y >= 0, 'The menu button is above the card');
end;

procedure TCardTests.Test_MenuButton_ClickDoesNotClickTheCard;
var
  LCounter: TClickCounter;
begin
  LCounter := TClickCounter.Create;
  try
    FCard.OnClick := LCounter.Handle;
    FCard.Clickable := True;
    FCard.ShowMenuButton := True;

    TControlAccess(FindPart('menubutton')).DoClick;

    // The menu button is a part of its own: its click is not the click of the card
    Assert.AreEqual(0, LCounter.Count);
  finally
    FCard.OnClick := nil;
    LCounter.Free;
  end;
end;

procedure TCardTests.Test_MenuButton_ClickFiresTheEvent;
var
  LCounter: TClickCounter;
begin
  LCounter := TClickCounter.Create;
  try
    FCard.OnMenuButtonClick := LCounter.Handle;
    FCard.ShowMenuButton := True;

    TControlAccess(FindPart('menubutton')).DoClick;

    Assert.AreEqual(1, LCounter.Count);
  finally
    FCard.OnMenuButtonClick := nil;
    LCounter.Free;
  end;
end;

procedure TCardTests.Test_MenuButton_EndControlsOnItsLeft;
var
  LButton: TButton;
  LPart: TControl;
begin
  LButton := AddButton('Button1', 60, 24);
  FCard.HeaderEndControls.Add(LButton);
  FCard.ShowMenuButton := True;
  LPart := TControl(FindPart('menubutton'));

  // The controls of the list keep their order, on the left of the menu button
  AssertNear(PositionInCard(LPart).X - FCard.ControlSpacing, PositionInCard(LButton).X + LButton.Width);
end;

procedure TCardTests.Test_MenuButton_HiddenByDefault;
begin
  Assert.IsFalse(FCard.ShowMenuButton);
  Assert.IsNotNull(FindPart('menubutton'), 'The style has no menu button');
  Assert.IsFalse(TControl(FindPart('menubutton')).Visible, 'The menu button shows by itself');
end;

procedure TCardTests.Test_MenuButton_OpensTheHeader;
var
  LContent: TControl;
  LWithout: Single;
begin
  LContent := FindContent;
  LWithout := LContent.Padding.Top;

  FCard.ShowMenuButton := True;

  Assert.IsTrue(LContent.Padding.Top > LWithout, 'The header does not open for the menu button');

  FCard.ShowMenuButton := False;

  AssertNear(LWithout, LContent.Padding.Top);
end;

procedure TCardTests.Test_MenuButton_PopupPointIsUnderIt;
var
  LPart: TControl;
  LPoint: TPointF;
begin
  FCard.ShowMenuButton := True;
  LPart := TControl(FindPart('menubutton'));
  LPoint := FCard.MenuButtonPopupPoint;

  AssertNear(LPart.LocalToScreen(TPointF.Create(0, LPart.Height)).Y, LPoint.Y);
  Assert.IsTrue(LPoint.Y > FCard.LocalToScreen(TPointF.Zero).Y, 'The point is not under the top of the card');
end;

procedure TCardTests.Test_HeaderControl_OpensTheHeader;
var
  LContent: TControl;
  LWithout: Single;
begin
  LContent := FindContent;
  LWithout := LContent.Padding.Top;

  FCard.HeaderStartControls.Add(AddButton('Button1', 40, 40));

  Assert.IsTrue(LContent.Padding.Top >= LWithout + 40, 'The header does not make room for the control');
end;

procedure TCardTests.Test_HeaderEnd_ControlAtTheRightEdge;
var
  LButton: TButton;
begin
  LButton := AddButton('Button1', 80, 24);

  FCard.HeaderEndControls.Add(LButton);

  AssertNear(C_CARD_WIDTH - FCard.HeaderPadding.Right, PositionInCard(LButton).X + LButton.Width);
  Assert.IsTrue(PositionInCard(LButton).Y >= 0, 'The button is above the card');
end;

procedure TCardTests.Test_HeaderEnd_ControlsInTheOrderOfTheList;
var
  LFirst: TButton;
  LSecond: TButton;
begin
  LFirst := AddButton('First', 60, 24);
  LSecond := AddButton('Second', 60, 24);

  FCard.HeaderEndControls.Add(LFirst);
  FCard.HeaderEndControls.Add(LSecond);

  Assert.IsTrue(PositionInCard(LFirst).X < PositionInCard(LSecond).X, 'The first control is not before the second');
  AssertNear(C_CARD_WIDTH - FCard.HeaderPadding.Right, PositionInCard(LSecond).X + LSecond.Width);
  AssertNear(PositionInCard(LFirst).X + LFirst.Width + FCard.ControlSpacing, PositionInCard(LSecond).X);
end;

procedure TCardTests.Test_HeaderStart_ControlAtTheLeftEdge;
var
  LButton: TButton;
begin
  LButton := AddButton('Button1', 40, 40);

  FCard.HeaderStartControls.Add(LButton);

  AssertNear(FCard.HeaderPadding.Left, PositionInCard(LButton).X);
end;

procedure TCardTests.Test_NoHeader_ContentStartsAtTheTop;
var
  LContent: TControl;
begin
  LContent := FindContent;

  AssertNear(FCard.ContentPadding.Top, LContent.Padding.Top);
end;

procedure TCardTests.Test_NotClickable_EnterDoesNothing;
var
  LCounter: TClickCounter;
begin
  LCounter := TClickCounter.Create;
  try
    FCard.OnClick := LCounter.Handle;

    PressKey(vkReturn, #13);

    Assert.AreEqual(0, LCounter.Count);
  finally
    FCard.OnClick := nil;
    LCounter.Free;
  end;
end;

procedure TCardTests.Test_ObjectAdded_GoesToTheContent;
var
  LButton: TButton;
begin
  LButton := TButton.Create(FForm);
  LButton.Parent := FCard;

  Assert.IsTrue(LButton.Parent = FindContent);
end;

procedure TCardTests.Test_Streaming_KeepsTheListsAndTheContent;
var
  LBinary: TMemoryStream;
  LButtonContent: TButton;
  LButtonEnd: TButton;
  LCard: TS4YCard;
  LLoaded: TForm;
begin
  RegisterFmxClasses([TS4YCard, TButton]);

  FCard.Title := 'Orders';
  FCard.Elevation := 2;

  LButtonContent := AddButton('ButtonContent', 80, 24);
  LButtonContent.Parent := FCard;
  LButtonEnd := AddButton('ButtonEnd', 60, 24);
  FCard.HeaderEndControls.Add(LButtonEnd);

  LBinary := TMemoryStream.Create;
  LLoaded := TForm.CreateNew(nil);
  try
    LBinary.WriteComponent(FForm);
    LBinary.Position := 0;
    LBinary.ReadComponent(LLoaded);

    LCard := LLoaded.FindComponent('Card1') as TS4YCard;

    Assert.IsNotNull(LCard, 'The card is not in the loaded form');
    Assert.AreEqual('Orders', LCard.Title);
    Assert.AreEqual(2, LCard.Elevation);
    Assert.AreEqual(1, LCard.HeaderEndControls.Count);
    Assert.IsTrue(LCard.HeaderEndControls[0].Control = LLoaded.FindComponent('ButtonEnd'),
      'The control of the list is not the loaded button');
    Assert.IsNotNull(LLoaded.FindComponent('ButtonContent'), 'The button of the content is missing');
    Assert.IsTrue((LLoaded.FindComponent('ButtonEnd') as TControl).Align = TAlignLayout.None);
  finally
    LLoaded.Free;
    LBinary.Free;
  end;
end;

procedure TCardTests.Test_Streaming_ControlsOfAllTheParts_GoToTheirAreas;
var
  LBinary: TMemoryStream;
  LCard: TS4YCard;
  LControl: TControl;
  LLoaded: TForm;
  LName: string;
begin
  RegisterFmxClasses([TS4YCard, TButton]);

  FCard.Title := 'Orders';
  FCard.ShowFooter := True;
  FCard.HeaderStartControls.Add(AddButton('ButtonStart', 40, 40));
  FCard.HeaderEndControls.Add(AddButton('ButtonEnd', 60, 24));
  FCard.FooterControls.Add(AddButton('ButtonFooter', 80, 24));

  LBinary := TMemoryStream.Create;
  LLoaded := TForm.CreateNew(nil);
  try
    LBinary.WriteComponent(FForm);
    LBinary.Position := 0;
    LBinary.ReadComponent(LLoaded);

    LCard := LLoaded.FindComponent('Card1') as TS4YCard;
    Assert.IsNotNull(LCard, 'The card is not in the loaded form');
    Assert.AreEqual(1, LCard.HeaderStartControls.Count);
    Assert.AreEqual(1, LCard.HeaderEndControls.Count);
    Assert.AreEqual(1, LCard.FooterControls.Count);

    for LName in ['ButtonStart', 'ButtonEnd', 'ButtonFooter'] do
    begin
      LControl := LLoaded.FindComponent(LName) as TControl;
      Assert.IsNotNull(LControl, LName + ' is missing');
      Assert.IsTrue(LControl.Parent.Parent = LCard, LName + ' is not in an area of the card');
    end;

    // Each control is in the area of its part, and the parts keep their controls
    Assert.IsTrue(LCard.HeaderStartControls[0].Control.Parent = (LLoaded.FindComponent('ButtonStart') as TControl).Parent);
    Assert.IsTrue(LCard.HeaderEndControls[0].Control.Parent = (LLoaded.FindComponent('ButtonEnd') as TControl).Parent);
    Assert.IsTrue(LCard.FooterControls[0].Control.Parent = (LLoaded.FindComponent('ButtonFooter') as TControl).Parent);
    Assert.IsTrue((LLoaded.FindComponent('ButtonStart') as TControl).Parent <>
      (LLoaded.FindComponent('ButtonFooter') as TControl).Parent);
    Assert.IsTrue((LLoaded.FindComponent('ButtonFooter') as TControl).ParentedVisible, 'The footer control is hidden');
  finally
    LLoaded.Free;
    LBinary.Free;
  end;
end;

procedure TCardTests.Test_Streaming_KeepsTheStandardProperties;
var
  LBinary: TMemoryStream;
  LCard: TS4YCard;
  LLoaded: TForm;
begin
  RegisterFmxClasses([TS4YCard]);

  FCard.Align := TAlignLayout.Top;
  FCard.Margins.Top := 12;
  FCard.Height := 120;
  FCard.Clickable := True;

  LBinary := TMemoryStream.Create;
  LLoaded := TForm.CreateNew(nil);
  try
    LBinary.WriteComponent(FForm);
    LBinary.Position := 0;
    LBinary.ReadComponent(LLoaded);

    LCard := LLoaded.FindComponent('Card1') as TS4YCard;

    // Published by the card: without them the form file does not keep them
    Assert.IsTrue(LCard.Align = TAlignLayout.Top, 'Align is lost');
    AssertNear(12, LCard.Margins.Top);
    AssertNear(120, LCard.Height);
    Assert.IsTrue(LCard.Clickable, 'Clickable is lost');
  finally
    LLoaded.Free;
    LBinary.Free;
  end;
end;

procedure TCardTests.Test_Subtitle_WrappedTextTakesMoreRoom;
var
  LContent: TControl;
  LOneLine: Single;
  LText: TText;
begin
  LText := FindPart('subtitle') as TText;
  Assert.IsNotNull(LText, 'The style has no subtitle');
  LText.WordWrap := True;
  LContent := FindContent;

  FCard.Subtitle := 'Short';
  LOneLine := LContent.Padding.Top;

  // A text that does not fit the width of the header is wrapped on more lines
  FCard.Subtitle := 'A subtitle that is much too long to stay on one line of a card that is only three hundred wide';

  Assert.IsTrue(LContent.Padding.Top > LOneLine, 'The wrapped text takes no more room');
end;

procedure TCardTests.Test_Title_HeightFollowsTheFont;
var
  LContent: TControl;
  LSmall: Single;
  LText: TText;
begin
  LText := FindPart('title') as TText;
  Assert.IsNotNull(LText, 'The style has no title');
  LContent := FindContent;

  FCard.Title := 'Orders';
  LSmall := LContent.Padding.Top;

  // A larger text (the font of the style, or the size that the accessibility gives) takes the room it needs
  LText.Font.Size := LText.Font.Size * 2;
  FCard.Title := 'Orders of the month';

  Assert.IsTrue(LContent.Padding.Top > LSmall, 'The header does not follow the font');
end;

procedure TCardTests.Test_Title_OpensTheHeaderAboveTheContent;
var
  LContent: TControl;
  LWithout: Single;
begin
  LContent := FindContent;
  LWithout := LContent.Padding.Top;

  FCard.Title := 'Orders';

  Assert.IsTrue(LContent.Padding.Top > LWithout, 'The header takes no room');
end;

initialization
  TDUnitX.RegisterTestFixture(TCardTests);

end.
