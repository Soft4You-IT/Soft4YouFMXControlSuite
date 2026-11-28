unit Soft4You.FMX.Controls.Toast.Tests;

{
  DUnitX tests for TS4YToast: the queue of the messages (places, time, pause, promotion of the waiting ones) and
  the component over a form (views, MaxVisible, closing, OnClose, the limit of three lines).

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  System.Classes,
  DUnitX.TestFramework,
  FMX.Forms,
  FMX.Types,
  Soft4You.FMX.Controls.Toast,
  Soft4You.FMX.Controls.Toast.Engine,
  Soft4You.FMX.Controls.Toast.Queue,
  Soft4You.FMX.Controls.Toast.Types;

type
  // Counts the events of the queue
  TQueueListener = class
  private
    FExpired: Integer;
    FShown: Integer;
  public
    procedure HandleExpire(const AEntry: TS4YToastEntry);
    procedure HandleShow(const AEntry: TS4YToastEntry);

    property Expired: Integer read FExpired;
    property Shown: Integer read FShown;
  end;

  // Keeps the messages of OnClose
  TCloseListener = class
  private
    FMessages: TStringList;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Handle(Sender: TObject; const AMessage: string);

    property Messages: TStringList read FMessages;
  end;

  [TestFixture]
  TToastQueueTests = class
  private
    FListener: TQueueListener;
    FQueue: TS4YToastQueue;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestMessagesFillThePlacesThenWait;
    [Test]
    procedure TestMessageGetsPlaceWhenAnotherIsRemoved;
    [Test]
    procedure TestMessageExpiresWhenTimeIsOver;
    [Test]
    procedure TestMessageIsExpiredOnce;
    [Test]
    procedure TestPausedMessageDoesNotExpire;
    [Test]
    procedure TestZeroDurationNeverExpires;
    [Test]
    procedure TestMaxVisibleIsAtLeastOne;
    [Test]
    procedure TestRaisingMaxVisibleShowsWaitingMessages;
    [Test]
    procedure TestClearPendingForgetsWaitingMessages;
    [Test]
    procedure TestRemoveOfUnknownEntryDoesNothing;
    [Test]
    procedure TestIdsAreUniqueAndIncreasing;
    [Test]
    procedure TestExtractPendingGivesTheEntry;
    [Test]
    procedure TestFindVisibleByIdAndReasonOfTimeout;
  end;

  [TestFixture]
  TToastComponentTests = class
  private
    FForm: TForm;
    FToast: TS4YToast;

    // Helper: the views of the toasts that are on the form
    function CountViews: Integer;

    // Helper: the view that shows the message
    function FindView(const AMessage: string): TS4YToastView;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestDefaults;
    [Test]
    procedure TestShowAddsAView;
    [Test]
    procedure TestMaxVisibleLimitsTheViews;
    [Test]
    procedure TestCloseAllForgetsWaitingMessages;
    [Test]
    procedure TestCloseAllRemovesTheViews;
    [Test]
    procedure TestOnCloseTellsTheMessage;
    [Test]
    procedure TestViewsAreStackedAtTheBottom;
    [Test]
    procedure TestViewShowsAtMostThreeLines;
  end;

implementation

uses
  System.SysUtils;

{ TQueueListener }

procedure TQueueListener.HandleExpire(const AEntry: TS4YToastEntry);
begin
  Inc(FExpired);
end;

procedure TQueueListener.HandleShow(const AEntry: TS4YToastEntry);
begin
  Inc(FShown);
end;

{ TCloseListener }

constructor TCloseListener.Create;
begin
  inherited;

  FMessages := TStringList.Create;
end;

destructor TCloseListener.Destroy;
begin
  FMessages.Free;

  inherited;
end;

procedure TCloseListener.Handle(Sender: TObject; const AMessage: string);
begin
  FMessages.Add(AMessage);
end;

{ TToastQueueTests }

procedure TToastQueueTests.Setup;
begin
  FListener := TQueueListener.Create;
  FQueue := TS4YToastQueue.Create;
  FQueue.OnExpire := FListener.HandleExpire;
  FQueue.OnShow := FListener.HandleShow;
end;

procedure TToastQueueTests.TearDown;
begin
  FQueue.Free;
  FListener.Free;
end;

procedure TToastQueueTests.TestClearPendingForgetsWaitingMessages;
begin
  FQueue.MaxVisible := 1;
  FQueue.Add('One', 1000);
  FQueue.Add('Two', 1000);
  FQueue.ClearPending;

  Assert.AreEqual(0, FQueue.PendingCount);
  Assert.AreEqual(1, FQueue.VisibleCount);
end;

procedure TToastQueueTests.TestMaxVisibleIsAtLeastOne;
begin
  FQueue.MaxVisible := 0;

  Assert.AreEqual(1, FQueue.MaxVisible);
end;

procedure TToastQueueTests.TestMessageExpiresWhenTimeIsOver;
var
  LEntry: TS4YToastEntry;
begin
  LEntry := FQueue.Add('One', 1000);

  FQueue.Advance(600);
  Assert.AreEqual(0, FListener.Expired);
  Assert.AreEqual(400, LEntry.Remaining);

  FQueue.Advance(600);
  Assert.AreEqual(1, FListener.Expired);
  Assert.IsTrue(LEntry.Closing);
end;

procedure TToastQueueTests.TestMessageGetsPlaceWhenAnotherIsRemoved;
var
  LFirst: TS4YToastEntry;
begin
  FQueue.MaxVisible := 1;
  LFirst := FQueue.Add('One', 1000);
  FQueue.Add('Two', 1000);

  Assert.AreEqual(1, FQueue.PendingCount);

  FQueue.Remove(LFirst);

  Assert.AreEqual(0, FQueue.PendingCount);
  Assert.AreEqual(1, FQueue.VisibleCount);
  Assert.AreEqual('Two', FQueue.Visible[0].Message);
  Assert.AreEqual(2, FListener.Shown);
end;

procedure TToastQueueTests.TestMessageIsExpiredOnce;
begin
  FQueue.Add('One', 100);

  FQueue.Advance(200);
  FQueue.Advance(200);

  Assert.AreEqual(1, FListener.Expired);
end;

procedure TToastQueueTests.TestMessagesFillThePlacesThenWait;
begin
  FQueue.MaxVisible := 2;
  FQueue.Add('One', 1000);
  FQueue.Add('Two', 1000);
  FQueue.Add('Three', 1000);

  Assert.AreEqual(2, FQueue.VisibleCount);
  Assert.AreEqual(1, FQueue.PendingCount);
  Assert.AreEqual(2, FListener.Shown);
  Assert.AreEqual('One', FQueue.Visible[0].Message);
end;

procedure TToastQueueTests.TestPausedMessageDoesNotExpire;
var
  LEntry: TS4YToastEntry;
begin
  LEntry := FQueue.Add('One', 100);
  LEntry.Paused := True;

  FQueue.Advance(500);

  Assert.AreEqual(0, FListener.Expired);
  Assert.AreEqual(100, LEntry.Remaining);

  LEntry.Paused := False;
  FQueue.Advance(500);

  Assert.AreEqual(1, FListener.Expired);
end;

procedure TToastQueueTests.TestRaisingMaxVisibleShowsWaitingMessages;
begin
  FQueue.MaxVisible := 1;
  FQueue.Add('One', 1000);
  FQueue.Add('Two', 1000);
  FQueue.Add('Three', 1000);

  FQueue.MaxVisible := 3;

  Assert.AreEqual(3, FQueue.VisibleCount);
  Assert.AreEqual(0, FQueue.PendingCount);
end;

procedure TToastQueueTests.TestRemoveOfUnknownEntryDoesNothing;
var
  LEntry: TS4YToastEntry;
begin
  LEntry := TS4YToastEntry.Create('Other', 100);
  try
    FQueue.Add('One', 1000);
    FQueue.Remove(LEntry);

    Assert.AreEqual(1, FQueue.VisibleCount);
  finally
    LEntry.Free;
  end;
end;

procedure TToastQueueTests.TestExtractPendingGivesTheEntry;
var
  LEntry: TS4YToastEntry;
  LWaiting: TS4YToastEntry;
begin
  FQueue.MaxVisible := 1;
  FQueue.Add('One', 1000);
  LWaiting := FQueue.Add('Two', 1000);

  LEntry := FQueue.ExtractPending(LWaiting.Id);
  try
    Assert.AreSame(LWaiting, LEntry);
    Assert.AreEqual(0, FQueue.PendingCount);
    Assert.IsNull(FQueue.ExtractPending(LWaiting.Id));
    // A message that is visible is not taken away
    Assert.IsNull(FQueue.ExtractPending(FQueue.Visible[0].Id));
  finally
    LEntry.Free;
  end;
end;

procedure TToastQueueTests.TestFindVisibleByIdAndReasonOfTimeout;
var
  LEntry: TS4YToastEntry;
begin
  LEntry := FQueue.Add('One', 100);

  Assert.AreSame(LEntry, FQueue.FindVisible(LEntry.Id));
  Assert.IsNull(FQueue.FindVisible(LEntry.Id + 1000));

  FQueue.Advance(200);

  Assert.IsTrue(LEntry.CloseReason = tcrTimeout);
end;

procedure TToastQueueTests.TestIdsAreUniqueAndIncreasing;
var
  LFirst: TS4YToastEntry;
  LSecond: TS4YToastEntry;
begin
  FQueue.MaxVisible := 1;
  LFirst := FQueue.Add('One', 1000);
  LSecond := FQueue.Add('Two', 1000);

  // The message that waits has its id too
  Assert.IsTrue(LFirst.Id > 0);
  Assert.IsTrue(LSecond.Id > LFirst.Id);
end;

procedure TToastQueueTests.TestZeroDurationNeverExpires;
begin
  FQueue.Add('One', 0);

  FQueue.Advance(1000000);

  Assert.AreEqual(0, FListener.Expired);
end;

{ TToastComponentTests }

function TToastComponentTests.CountViews: Integer;

  procedure Count(const AParent: TFmxObject);
  var
    LIndex: Integer;
  begin
    for LIndex := 0 to AParent.ChildrenCount - 1 do
    begin
      if AParent.Children[LIndex] is TS4YToastView then
      begin
        Inc(Result);
      end;

      Count(AParent.Children[LIndex]);
    end;
  end;

begin
  Result := 0;
  Count(FForm);
end;

function TToastComponentTests.FindView(const AMessage: string): TS4YToastView;

  procedure Search(const AParent: TFmxObject);
  var
    LIndex: Integer;
  begin
    for LIndex := 0 to AParent.ChildrenCount - 1 do
    begin
      if (AParent.Children[LIndex] is TS4YToastView) and (TS4YToastView(AParent.Children[LIndex]).Message = AMessage) then
      begin
        Result := TS4YToastView(AParent.Children[LIndex]);
      end;

      Search(AParent.Children[LIndex]);
    end;
  end;

begin
  Result := nil;
  Search(FForm);
end;

procedure TToastComponentTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 600, 400);
  FToast := TS4YToast.Create(FForm);
  // No animation: the views go at once
  FToast.AnimationDuration := 0;
end;

procedure TToastComponentTests.TearDown;
begin
  FForm.Free;
end;

procedure TToastComponentTests.TestCloseAllRemovesTheViews;
begin
  FToast.Show('One', 0);
  FToast.Show('Two', 0);

  FToast.CloseAll;

  Assert.AreEqual(0, CountViews);
end;

procedure TToastComponentTests.TestDefaults;
begin
  Assert.AreEqual(3000, FToast.Duration);
  Assert.AreEqual(0, FToast.MaxVisible);
  Assert.IsTrue(FToast.PauseOnHover);
  Assert.IsTrue(FToast.Position = tpAuto);
end;

procedure TToastComponentTests.TestMaxVisibleLimitsTheViews;
begin
  FToast.MaxVisible := 2;

  FToast.Show('One', 0);
  FToast.Show('Two', 0);
  FToast.Show('Three', 0);

  Assert.AreEqual(2, CountViews);
end;

procedure TToastComponentTests.TestOnCloseTellsTheMessage;
var
  LListener: TCloseListener;
begin
  LListener := TCloseListener.Create;
  try
    FToast.OnClose := LListener.Handle;
    FToast.Show('Saved', 0);

    FToast.CloseAll;

    Assert.AreEqual(1, LListener.Messages.Count);
    Assert.AreEqual('Saved', LListener.Messages[0]);
  finally
    FToast.OnClose := nil;
    LListener.Free;
  end;
end;

procedure TToastComponentTests.TestShowAddsAView;
begin
  FToast.Show('Saved', 0);

  Assert.AreEqual(1, CountViews);
  Assert.IsNotNull(FindView('Saved'));
end;

procedure TToastComponentTests.TestViewShowsAtMostThreeLines;
var
  LHuge: string;
  LHugeView: TS4YToastView;
  LIndex: Integer;
  LLong: string;
  LLongView: TS4YToastView;
  LShortView: TS4YToastView;
begin
  // Words, because a text without spaces does not wrap
  LLong := '';
  LHuge := '';

  for LIndex := 1 to 30 do
  begin
    LLong := LLong + 'word ';
  end;

  for LIndex := 1 to 800 do
  begin
    LHuge := LHuge + 'word ';
  end;

  FToast.MaxVisible := 3;
  FToast.Width := 200;

  FToast.Show('Short', 0);
  FToast.Show(LLong, 0);
  FToast.Show(LHuge, 0);

  LShortView := FindView('Short');
  LLongView := FindView(LLong);
  LHugeView := FindView(LHuge);

  Assert.IsTrue(LLongView.Height > LShortView.Height, 'A long message takes more lines');
  Assert.IsTrue(Abs(LHugeView.Height - LLongView.Height) < 1, 'A huge message stops at three lines');
end;

procedure TToastComponentTests.TestViewsAreStackedAtTheBottom;
var
  LFirst: TS4YToastView;
  LSecond: TS4YToastView;
begin
  FToast.Position := tpBottom;

  FToast.Show('One', 0);
  FToast.Show('Two', 0);

  LFirst := FindView('One');
  LSecond := FindView('Two');

  // The first is the nearest to the bottom edge, the second goes above it
  Assert.IsTrue(LFirst.Position.Y > LSecond.Position.Y);
  Assert.IsTrue(LFirst.Position.Y + LFirst.Height <= FForm.ClientHeight);
end;

procedure TToastComponentTests.TestCloseAllForgetsWaitingMessages;
begin
  FToast.MaxVisible := 1;

  FToast.Show('One', 0);
  FToast.Show('Two', 0);

  Assert.IsNull(FindView('Two'));

  // CloseAll forgets the messages that wait, so none takes the place
  FToast.CloseAll;

  Assert.AreEqual(0, CountViews);
end;

initialization
  TDUnitX.RegisterTestFixture(TToastQueueTests);
  TDUnitX.RegisterTestFixture(TToastComponentTests);

end.
