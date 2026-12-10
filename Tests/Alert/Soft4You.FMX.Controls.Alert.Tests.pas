unit Soft4You.FMX.Controls.Alert.Tests;

{
  DUnitX tests for TS4YAlert: the defaults, the height that follows the title, the message and the action, the action at
  the right or below, the parts shown for the properties, the colors of the variants, the action button, the close button,
  OnClose that keeps the alert, the close with and without the animation, the alert shown again and the streaming.

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  System.Classes,
  System.SysUtils,
  DUnitX.TestFramework,
  FMX.Controls,
  FMX.Forms,
  FMX.Types,
  Soft4You.FMX.Controls.Alert,
  Soft4You.FMX.Controls.Alert.Types;

type
  // Counts the events and answers OnClose
  TAlertEventCounter = class
  private
    FActionCount: Integer;
    FCanClose: Boolean;
    FCloseCount: Integer;
  public
    constructor Create;

    procedure HandleAction(Sender: TObject);
    procedure HandleClose(Sender: TObject; var CanClose: Boolean);

    property ActionCount: Integer read FActionCount;
    property CanClose: Boolean read FCanClose write FCanClose;
    property CloseCount: Integer read FCloseCount;
  end;

  [TestFixture]
  TAlertTests = class
  private
    FAlert: TS4YAlert;
    FCounter: TAlertEventCounter;
    FForm: TForm;

    // Helper: clicks a part of the style, as a tap does
    procedure ClickPart(const AName: string);

    // Helper: a part of the style of the alert
    function Part(const AName: string): TControl;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestDefaults;
    [Test]
    procedure TestHeightFollowsTheText;
    [Test]
    procedure TestTitleAddsAHeight;
    [Test]
    procedure TestAutoHeightOffKeepsTheHeight;
    [Test]
    procedure TestAutoActionGoesBelowWhenNarrow;
    [Test]
    procedure TestActionPositionRightAndBelow;
    [Test]
    procedure TestPartsFollowTheProperties;
    [Test]
    procedure TestFilledVariantTakesTheColorOfTheKind;
    [Test]
    procedure TestTonalVariantIsATint;
    [Test]
    procedure TestActionButtonFiresOnAction;
    [Test]
    procedure TestCloseButtonClosesTheAlert;
    [Test]
    procedure TestOnCloseCanKeepTheAlert;
    [Test]
    procedure TestCloseWithoutAnimationHidesAtOnce;
    [Test]
    procedure TestCloseOfAnInvisibleAlertDoesNothing;
    [Test]
    procedure TestShownAgainWithItsHeight;
    [Test]
    procedure TestCloseAnimationInAShownForm;
    [Test]
    procedure TestStreaming;
  end;

implementation

uses
  System.UITypes,
  FMX.Objects;

const
  C_LONG_TEXT = 'Changes are kept on this device and sent when the server answers. This message is long enough to ' +
    'wrap on more lines when the alert is narrow.';

type
  // Clicks a control, as a tap does
  TControlAccess = class(TControl)
  public
    procedure DoClick;
  end;

  // Gives access to the parts of the style
  TAlertAccess = class(TS4YAlert)
  public
    function Part(const AName: string): TFmxObject;
  end;

procedure TControlAccess.DoClick;
begin
  Click;
end;

function TAlertAccess.Part(const AName: string): TFmxObject;
begin
  Result := FindStyleResource(AName);
end;

{ TAlertEventCounter }

constructor TAlertEventCounter.Create;
begin
  inherited Create;
  FCanClose := True;
end;

procedure TAlertEventCounter.HandleAction(Sender: TObject);
begin
  Inc(FActionCount);
end;

procedure TAlertEventCounter.HandleClose(Sender: TObject; var CanClose: Boolean);
begin
  Inc(FCloseCount);
  CanClose := FCanClose;
end;

{ TAlertTests }

procedure TAlertTests.ClickPart(const AName: string);
begin
  TControlAccess(Part(AName)).DoClick;
end;

function TAlertTests.Part(const AName: string): TControl;
begin
  Result := TAlertAccess(FAlert).Part(AName) as TControl;
  Assert.IsNotNull(Result, 'The style has no part ' + AName);
end;

procedure TAlertTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 800, 600);
  FCounter := TAlertEventCounter.Create;

  FAlert := TS4YAlert.Create(FForm);
  FAlert.Parent := FForm;
  FAlert.Width := 600;
  FAlert.Title := 'New version available';
  FAlert.Text := 'Version 2.4 adds the export to PDF.';
  FAlert.OnAction := FCounter.HandleAction;
  FAlert.OnClose := FCounter.HandleClose;
  FAlert.ApplyStyleLookup;
end;

procedure TAlertTests.TearDown;
begin
  FAlert.OnAction := nil;
  FAlert.OnClose := nil;
  FForm.Free;
  FCounter.Free;
end;

procedure TAlertTests.TestActionButtonFiresOnAction;
begin
  FAlert.ActionText := 'Restart';

  ClickPart('actionbutton');

  Assert.AreEqual(1, FCounter.ActionCount);
  // The action does not close the alert
  Assert.AreEqual(0, FCounter.CloseCount);
  Assert.IsTrue(FAlert.Visible);
end;

procedure TAlertTests.TestActionPositionRightAndBelow;
var
  LRightHeight: Single;
begin
  FAlert.ActionText := 'Restart';
  FAlert.ActionPosition := apRight;
  LRightHeight := FAlert.Height;
  Assert.IsTrue(Part('actionbutton').Position.X > Part('message').Position.X + Part('message').Width - 0.5);

  FAlert.ActionPosition := apBelow;

  Assert.IsTrue(FAlert.Height > LRightHeight);
  Assert.IsTrue(Part('actionbutton').Position.Y >= Part('message').Position.Y + Part('message').Height - 0.5);
end;

procedure TAlertTests.TestAutoActionGoesBelowWhenNarrow;
var
  LWideHeight: Single;
begin
  FAlert.Text := 'Short message.';
  FAlert.ActionText := 'Restart';
  LWideHeight := FAlert.Height;
  Assert.IsTrue(Part('actionbutton').Position.Y < Part('message').Position.Y);

  FAlert.Width := 300;

  Assert.IsTrue(FAlert.Height > LWideHeight);
  Assert.IsTrue(Part('actionbutton').Position.Y >= Part('message').Position.Y + Part('message').Height - 0.5);
end;

procedure TAlertTests.TestAutoHeightOffKeepsTheHeight;
begin
  FAlert.AutoHeight := False;
  FAlert.Height := 150;

  FAlert.Text := C_LONG_TEXT;
  FAlert.Width := 300;

  Assert.AreEqual(150.0, Double(FAlert.Height), 0.01);
end;

procedure TAlertTests.TestCloseAnimationInAShownForm;
var
  LBelow: TControl;
  LHeight: Single;
  LStart: Cardinal;
begin
  // With Align Top the content below moves up while the height goes to zero
  FAlert.Align := TAlignLayout.Top;
  LBelow := TControl.Create(FForm);
  LBelow.Align := TAlignLayout.Top;
  LBelow.Height := 40;
  LBelow.Parent := FForm;
  FForm.Show;
  Application.ProcessMessages;
  LHeight := FAlert.Height;
  Assert.IsTrue(LHeight > 0);
  Assert.AreEqual(Double(LHeight), Double(LBelow.Position.Y), 0.5);

  FAlert.Close;

  Assert.IsTrue(FAlert.Closing);
  Assert.IsTrue(FAlert.Visible);
  LStart := TThread.GetTickCount;

  while FAlert.Closing and (TThread.GetTickCount - LStart < 2000) do
  begin
    Application.ProcessMessages;
    TThread.Sleep(5);
  end;

  Assert.IsFalse(FAlert.Closing);
  Assert.IsFalse(FAlert.Visible);
  Assert.AreEqual(0.0, Double(LBelow.Position.Y), 0.5);
  // The height is given back for when the alert is shown again
  Assert.AreEqual(Double(LHeight), Double(FAlert.Height), 0.5);
end;

procedure TAlertTests.TestCloseButtonClosesTheAlert;
begin
  FAlert.Closable := True;
  FAlert.AnimationDuration := 0;

  ClickPart('closebutton');

  Assert.AreEqual(1, FCounter.CloseCount);
  Assert.IsFalse(FAlert.Visible);
end;

procedure TAlertTests.TestCloseOfAnInvisibleAlertDoesNothing;
begin
  FAlert.Visible := False;

  FAlert.Close;

  Assert.AreEqual(0, FCounter.CloseCount);
  Assert.IsFalse(FAlert.Closing);
end;

procedure TAlertTests.TestCloseWithoutAnimationHidesAtOnce;
begin
  FAlert.AnimationDuration := 0;

  FAlert.Close;

  Assert.AreEqual(1, FCounter.CloseCount);
  Assert.IsFalse(FAlert.Visible);
  Assert.IsFalse(FAlert.Closing);
end;

procedure TAlertTests.TestDefaults;
var
  LAlert: TS4YAlert;
begin
  LAlert := TS4YAlert.Create(nil);
  try
    Assert.AreEqual<TS4YAlertKind>(akInformation, LAlert.Kind);
    Assert.AreEqual<TS4YAlertVariant>(avTonal, LAlert.Variant);
    Assert.AreEqual<TS4YAlertActionPosition>(apAuto, LAlert.ActionPosition);
    Assert.AreEqual(TS4YAlert.C_DEFAULT_ANIMATION_DURATION, LAlert.AnimationDuration);
    Assert.IsTrue(LAlert.AutoHeight);
    Assert.IsFalse(LAlert.Closable);
    Assert.IsTrue(LAlert.ShowIcon);
    Assert.IsTrue(LAlert.ClipChildren);
    Assert.AreEqual('', LAlert.ActionText);
    Assert.AreEqual('', LAlert.Title);
    Assert.AreEqual('', LAlert.Text);
    Assert.AreEqual(360.0, Double(LAlert.Width), 0.01);
  finally
    LAlert.Free;
  end;
end;

procedure TAlertTests.TestFilledVariantTakesTheColorOfTheKind;
var
  LKindColor: TAlphaColor;
begin
  FAlert.Kind := akDanger;
  LKindColor := (Part('dangercolor') as TRectangle).Fill.Color;

  FAlert.Variant := avFilled;

  Assert.AreEqual<TAlphaColor>(LKindColor, (Part('background') as TRectangle).Fill.Color);
  Assert.AreEqual<TAlphaColor>(TAlphaColors.White, (Part('message') as TText).TextSettings.FontColor);
  Assert.AreEqual<TAlphaColor>(TAlphaColors.White, (Part('icon') as TPath).Fill.Color);
end;

procedure TAlertTests.TestHeightFollowsTheText;
var
  LShortHeight: Single;
begin
  LShortHeight := FAlert.Height;
  Assert.IsTrue(LShortHeight > 0);

  FAlert.Text := C_LONG_TEXT;
  FAlert.Width := 300;

  Assert.IsTrue(FAlert.Height > LShortHeight);
  // The message ends inside the alert
  Assert.IsTrue(Part('message').Position.Y + Part('message').Height <= FAlert.Height + 0.5);
end;

procedure TAlertTests.TestOnCloseCanKeepTheAlert;
begin
  FCounter.CanClose := False;

  FAlert.Close;

  Assert.AreEqual(1, FCounter.CloseCount);
  Assert.IsTrue(FAlert.Visible);
  Assert.IsFalse(FAlert.Closing);
end;

procedure TAlertTests.TestPartsFollowTheProperties;
begin
  Assert.IsTrue(Part('icon').Visible);
  Assert.IsFalse(Part('closebutton').Visible);
  Assert.IsFalse(Part('actionbutton').Visible);
  Assert.IsTrue(Part('title').Visible);

  FAlert.ShowIcon := False;
  FAlert.Closable := True;
  FAlert.ActionText := 'Restart';
  FAlert.Title := '';

  Assert.IsFalse(Part('icon').Visible);
  Assert.IsTrue(Part('closebutton').Visible);
  Assert.IsTrue(Part('actionbutton').Visible);
  Assert.IsFalse(Part('title').Visible);
  // Without the icon the text starts at the left edge
  Assert.IsTrue(Part('message').Position.X < Part('icon').Width);
end;

procedure TAlertTests.TestShownAgainWithItsHeight;
var
  LHeight: Single;
begin
  FAlert.AnimationDuration := 0;
  LHeight := FAlert.Height;
  FAlert.Close;
  Assert.IsFalse(FAlert.Visible);

  FAlert.Visible := True;

  Assert.AreEqual(Double(LHeight), Double(FAlert.Height), 0.5);
  // It can be closed again
  FAlert.Close;
  Assert.AreEqual(2, FCounter.CloseCount);
  Assert.IsFalse(FAlert.Visible);
end;

procedure TAlertTests.TestStreaming;
var
  LLoaded: TS4YAlert;
  LStream: TMemoryStream;
begin
  FAlert.Kind := akWarning;
  FAlert.Variant := avFilled;
  FAlert.ActionText := 'Archive';
  FAlert.ActionPosition := apBelow;
  FAlert.AnimationDuration := 350;
  FAlert.AutoHeight := False;
  FAlert.Closable := True;
  FAlert.ShowIcon := False;

  RegisterClass(TS4YAlert);
  LStream := TMemoryStream.Create;
  try
    LStream.WriteComponent(FAlert);
    LStream.Position := 0;
    LLoaded := TS4YAlert.Create(nil);
    try
      LStream.ReadComponent(LLoaded);

      Assert.AreEqual<TS4YAlertKind>(akWarning, LLoaded.Kind);
      Assert.AreEqual<TS4YAlertVariant>(avFilled, LLoaded.Variant);
      Assert.AreEqual('New version available', LLoaded.Title);
      Assert.AreEqual('Version 2.4 adds the export to PDF.', LLoaded.Text);
      Assert.AreEqual('Archive', LLoaded.ActionText);
      Assert.AreEqual<TS4YAlertActionPosition>(apBelow, LLoaded.ActionPosition);
      Assert.AreEqual(350, LLoaded.AnimationDuration);
      Assert.IsFalse(LLoaded.AutoHeight);
      Assert.IsTrue(LLoaded.Closable);
      Assert.IsFalse(LLoaded.ShowIcon);
    finally
      LLoaded.Free;
    end;
  finally
    LStream.Free;
  end;
end;

procedure TAlertTests.TestTitleAddsAHeight;
var
  LTitleHeight: Single;
begin
  LTitleHeight := FAlert.Height;

  FAlert.Title := '';

  Assert.IsTrue(FAlert.Height < LTitleHeight);
end;

procedure TAlertTests.TestTonalVariantIsATint;
var
  LBackgroundColor: TAlphaColor;
  LKindColor: TAlphaColor;
begin
  FAlert.Kind := akSuccess;
  LKindColor := (Part('successcolor') as TRectangle).Fill.Color;
  LBackgroundColor := (Part('background') as TRectangle).Fill.Color;

  // A light tint, not the color of the kind, with the icon and the action in that color
  Assert.AreNotEqual<TAlphaColor>(LKindColor, LBackgroundColor);
  Assert.AreEqual<TAlphaColor>(LKindColor, (Part('icon') as TPath).Fill.Color);
  Assert.AreNotEqual<TAlphaColor>(TAlphaColors.White, (Part('message') as TText).TextSettings.FontColor);
end;

initialization
  TDUnitX.RegisterTestFixture(TAlertTests);

end.
