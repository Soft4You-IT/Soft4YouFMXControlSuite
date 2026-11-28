unit Soft4You.FMX.Controls.Snackbar.Tests;

{
  DUnitX tests for TS4YSnackbar: the ids, the kinds and their icons, the action, the close button, Close(Id) of a message
  that is shown and of one that waits, the reasons of the close and the swipe.

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  System.Classes,
  System.Generics.Collections,
  System.SysUtils,
  DUnitX.TestFramework,
  FMX.Controls,
  FMX.Forms,
  FMX.Objects,
  FMX.Types,
  Soft4You.FMX.Controls.Snackbar,
  Soft4You.FMX.Controls.Snackbar.Types,
  Soft4You.FMX.Controls.Snackbar.View,
  Soft4You.FMX.Controls.Toast.Types;

type
  // Keeps what the events tell
  TSnackbarListener = class
  private
    FActionCount: Integer;
    FActionIds: TList<Integer>;
    FCloseIds: TList<Integer>;
    FCloseReasons: TList<TS4YToastCloseReason>;
    FProcCount: Integer;
  public
    constructor Create;
    destructor Destroy; override;

    procedure HandleAction(Sender: TObject; const AId: Integer);
    procedure HandleClose(Sender: TObject; const AId: Integer; const AReason: TS4YToastCloseReason);
    procedure HandleProc;

    property ActionCount: Integer read FActionCount;
    property ActionIds: TList<Integer> read FActionIds;
    property CloseIds: TList<Integer> read FCloseIds;
    property CloseReasons: TList<TS4YToastCloseReason> read FCloseReasons;
    property ProcCount: Integer read FProcCount;
  end;

  [TestFixture]
  TSnackbarTests = class
  private
    FForm: TForm;
    FListener: TSnackbarListener;
    FSnackbar: TS4YSnackbar;

    // Helper: the number of views on the form
    function CountViews: Integer;

    // Helper: the view that shows the message
    function FindView(const AMessage: string): TS4YSnackbarView;

    // Helper: the part of the style of the view
    function Part(const AView: TS4YSnackbarView; const AName: string): TFmxObject;

    // Helper: clicks a part of the style of the view
    procedure ClickPart(const AView: TS4YSnackbarView; const AName: string);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestDefaults;
    [Test]
    procedure TestShowReturnsIncreasingIds;
    [Test]
    procedure TestShowAddsAViewOfTheKind;
    [Test]
    procedure TestEachKindHasAnIcon;
    [Test]
    procedure TestKindsHaveDifferentColors;
    [Test]
    procedure TestActionButtonOnlyWithActionText;
    [Test]
    procedure TestActionRunsOnceAndClosesTheMessage;
    [Test]
    procedure TestCloseButtonHidden;
    [Test]
    procedure TestCloseButtonShown;
    [Test]
    procedure TestCloseButtonDismisses;
    [Test]
    procedure TestTapDismisses;
    [Test]
    procedure TestCloseOfVisibleMessage;
    [Test]
    procedure TestCloseOfWaitingMessage;
    [Test]
    procedure TestCloseOfUnknownIdDoesNothing;
    [Test]
    procedure TestCloseAllDoesNotFireForWaitingMessages;
    [Test]
    procedure TestLongSwipeDismisses;
    [Test]
    procedure TestShortSwipeKeepsTheMessage;
  end;

implementation

uses
  System.Types,
  System.UITypes;

type
  // Reaches the protected members that the tests need
  TViewAccess = class(TS4YSnackbarView)
  public
    function PartByName(const AName: string): TFmxObject;
    procedure PressAt(const X, Y: Single);
    procedure MoveTo(const X, Y: Single);
    procedure ReleaseAt(const X, Y: Single);
    procedure Tap;
  end;

  TControlAccess = class(TControl)
  public
    procedure DoClick;
  end;

{ TViewAccess }

procedure TViewAccess.MoveTo(const X, Y: Single);
begin
  MouseMove([ssLeft], X, Y);
end;

function TViewAccess.PartByName(const AName: string): TFmxObject;
begin
  Result := FindStyleResource(AName);
end;

procedure TViewAccess.PressAt(const X, Y: Single);
begin
  MouseDown(TMouseButton.mbLeft, [ssLeft], X, Y);
end;

procedure TViewAccess.ReleaseAt(const X, Y: Single);
begin
  MouseUp(TMouseButton.mbLeft, [], X, Y);
end;

procedure TViewAccess.Tap;
begin
  Click;
end;

{ TControlAccess }

procedure TControlAccess.DoClick;
begin
  Click;
end;

{ TSnackbarListener }

constructor TSnackbarListener.Create;
begin
  inherited;

  FActionIds := TList<Integer>.Create;
  FCloseIds := TList<Integer>.Create;
  FCloseReasons := TList<TS4YToastCloseReason>.Create;
end;

destructor TSnackbarListener.Destroy;
begin
  FCloseReasons.Free;
  FCloseIds.Free;
  FActionIds.Free;

  inherited;
end;

procedure TSnackbarListener.HandleAction(Sender: TObject; const AId: Integer);
begin
  Inc(FActionCount);
  FActionIds.Add(AId);
end;

procedure TSnackbarListener.HandleClose(Sender: TObject; const AId: Integer; const AReason: TS4YToastCloseReason);
begin
  FCloseIds.Add(AId);
  FCloseReasons.Add(AReason);
end;

procedure TSnackbarListener.HandleProc;
begin
  Inc(FProcCount);
end;

{ TSnackbarTests }

procedure TSnackbarTests.ClickPart(const AView: TS4YSnackbarView; const AName: string);
begin
  TControlAccess(Part(AView, AName)).DoClick;
end;

function TSnackbarTests.CountViews: Integer;

  procedure Count(const AParent: TFmxObject);
  var
    LIndex: Integer;
  begin
    for LIndex := 0 to AParent.ChildrenCount - 1 do
    begin
      if AParent.Children[LIndex] is TS4YSnackbarView then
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

function TSnackbarTests.FindView(const AMessage: string): TS4YSnackbarView;

  procedure Search(const AParent: TFmxObject);
  var
    LIndex: Integer;
  begin
    for LIndex := 0 to AParent.ChildrenCount - 1 do
    begin
      if (AParent.Children[LIndex] is TS4YSnackbarView) and
        (TS4YSnackbarView(AParent.Children[LIndex]).Message = AMessage) then
      begin
        Result := TS4YSnackbarView(AParent.Children[LIndex]);
      end;

      Search(AParent.Children[LIndex]);
    end;
  end;

begin
  Result := nil;
  Search(FForm);
end;

function TSnackbarTests.Part(const AView: TS4YSnackbarView; const AName: string): TFmxObject;
begin
  Result := TViewAccess(AView).PartByName(AName);
end;

procedure TSnackbarTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(0, 0, 600, 400);
  FListener := TSnackbarListener.Create;
  FSnackbar := TS4YSnackbar.Create(FForm);
  // No animation: the views go at once
  FSnackbar.AnimationDuration := 0;
  FSnackbar.OnAction := FListener.HandleAction;
  FSnackbar.OnClose := FListener.HandleClose;
end;

procedure TSnackbarTests.TearDown;
begin
  FSnackbar.OnAction := nil;
  FSnackbar.OnClose := nil;
  FForm.Free;
  FListener.Free;
end;

procedure TSnackbarTests.TestActionButtonOnlyWithActionText;
var
  LWith: TS4YSnackbarView;
  LWithout: TS4YSnackbarView;
begin
  FSnackbar.MaxVisible := 2;

  FSnackbar.Show('Plain', sbkInformation, 0);
  FSnackbar.Show('Deleted', sbkInformation, 0, 'Undo');

  LWithout := FindView('Plain');
  LWith := FindView('Deleted');

  Assert.IsFalse(TControl(Part(LWithout, 'actionbutton')).Visible);
  Assert.IsTrue(TControl(Part(LWith, 'actionbutton')).Visible);
  Assert.AreEqual('Undo', TText(Part(LWith, 'actiontext')).Text);
end;

procedure TSnackbarTests.TestActionRunsOnceAndClosesTheMessage;
var
  LId: Integer;
  LView: TS4YSnackbarView;
begin
  LId := FSnackbar.Show('Deleted', sbkInformation, 0, 'Undo', FListener.HandleProc);
  LView := FindView('Deleted');

  ClickPart(LView, 'actionbutton');

  Assert.AreEqual(1, FListener.ProcCount);
  Assert.AreEqual(1, FListener.ActionCount);
  Assert.AreEqual(LId, FListener.ActionIds[0]);
  Assert.AreEqual(1, FListener.CloseReasons.Count);
  Assert.IsTrue(FListener.CloseReasons[0] = tcrAction);
  Assert.AreEqual(0, CountViews);
end;

procedure TSnackbarTests.TestCloseAllDoesNotFireForWaitingMessages;
begin
  FSnackbar.MaxVisible := 1;
  FSnackbar.Show('One', sbkInformation, 0);
  FSnackbar.Show('Two', sbkInformation, 0);

  FSnackbar.CloseAll;

  // Only the one that was shown tells that it has gone
  Assert.AreEqual(1, FListener.CloseIds.Count);
  Assert.AreEqual(0, CountViews);
end;

procedure TSnackbarTests.TestCloseButtonDismisses;
var
  LView: TS4YSnackbarView;
begin
  FSnackbar.CloseButton := sbcShow;
  FSnackbar.Show('Saved', sbkSuccess, 0);
  LView := FindView('Saved');

  ClickPart(LView, 'closebutton');

  Assert.IsTrue(FListener.CloseReasons[0] = tcrDismissed);
  Assert.AreEqual(0, CountViews);
end;

procedure TSnackbarTests.TestCloseButtonHidden;
begin
  FSnackbar.CloseButton := sbcHide;
  FSnackbar.Show('Saved', sbkSuccess, 0);

  Assert.IsFalse(TControl(Part(FindView('Saved'), 'closebutton')).Visible);
end;

procedure TSnackbarTests.TestCloseButtonShown;
begin
  FSnackbar.CloseButton := sbcShow;
  FSnackbar.Show('Saved', sbkSuccess, 0);

  Assert.IsTrue(TControl(Part(FindView('Saved'), 'closebutton')).Visible);
end;

procedure TSnackbarTests.TestCloseOfUnknownIdDoesNothing;
begin
  FSnackbar.Show('One', sbkInformation, 0);

  FSnackbar.Close(0);
  FSnackbar.Close(MaxInt);

  Assert.AreEqual(1, CountViews);
  Assert.AreEqual(0, FListener.CloseIds.Count);
end;

procedure TSnackbarTests.TestCloseOfVisibleMessage;
var
  LId: Integer;
begin
  LId := FSnackbar.Show('One', sbkInformation, 0);

  FSnackbar.Close(LId);

  Assert.AreEqual(0, CountViews);
  Assert.AreEqual(LId, FListener.CloseIds[0]);
  Assert.IsTrue(FListener.CloseReasons[0] = tcrCommand);

  // An id that has gone is ignored
  FSnackbar.Close(LId);

  Assert.AreEqual(1, FListener.CloseIds.Count);
end;

procedure TSnackbarTests.TestCloseOfWaitingMessage;
var
  LSecond: Integer;
begin
  FSnackbar.MaxVisible := 1;
  FSnackbar.Show('One', sbkInformation, 0);
  LSecond := FSnackbar.Show('Two', sbkInformation, 0);

  FSnackbar.Close(LSecond);

  Assert.AreEqual(1, CountViews);
  Assert.AreEqual(LSecond, FListener.CloseIds[0]);
  Assert.IsTrue(FListener.CloseReasons[0] = tcrCommand);
  Assert.IsNull(FindView('Two'));
end;

procedure TSnackbarTests.TestDefaults;
begin
  Assert.AreEqual(4000, FSnackbar.Duration);
  Assert.IsTrue(FSnackbar.CloseButton = sbcAuto);
  Assert.IsTrue(FSnackbar.Position = tpAuto);
end;

procedure TSnackbarTests.TestEachKindHasAnIcon;
var
  LKind: TS4YSnackbarKind;
  LMessage: string;
  LView: TS4YSnackbarView;
begin
  FSnackbar.MaxVisible := 4;

  for LKind := Low(TS4YSnackbarKind) to High(TS4YSnackbarKind) do
  begin
    FSnackbar.Show('Kind ' + IntToStr(Ord(LKind)), LKind, 0);
  end;

  for LKind := Low(TS4YSnackbarKind) to High(TS4YSnackbarKind) do
  begin
    LMessage := 'Kind ' + IntToStr(Ord(LKind));
    LView := FindView(LMessage);

    Assert.IsTrue(TPath(Part(LView, 'icon')).Data.Count > 0, 'The icon of ' + LMessage + ' is a path');
  end;

  Assert.IsTrue(TPath(Part(LView, 'closeicon')).Data.Count > 0, 'The cross is a path');
end;

procedure TSnackbarTests.TestKindsHaveDifferentColors;
var
  LKind: TS4YSnackbarKind;
  LColors: TList<TAlphaColor>;
begin
  FSnackbar.MaxVisible := 4;

  for LKind := Low(TS4YSnackbarKind) to High(TS4YSnackbarKind) do
  begin
    FSnackbar.Show('Kind ' + IntToStr(Ord(LKind)), LKind, 0);
  end;

  LColors := TList<TAlphaColor>.Create;
  try
    for LKind := Low(TS4YSnackbarKind) to High(TS4YSnackbarKind) do
    begin
      LColors.Add(TRectangle(Part(FindView('Kind ' + IntToStr(Ord(LKind))), 'accent')).Fill.Color);
    end;

    Assert.AreEqual(4, LColors.Count);
    Assert.IsFalse(LColors[0] = LColors[1]);
    Assert.IsFalse(LColors[1] = LColors[2]);
    Assert.IsFalse(LColors[2] = LColors[3]);
    Assert.IsFalse(LColors[0] = LColors[3]);
  finally
    LColors.Free;
  end;
end;

procedure TSnackbarTests.TestLongSwipeDismisses;
var
  LView: TViewAccess;
begin
  FSnackbar.Show('Swipe me', sbkInformation, 0);
  LView := TViewAccess(FindView('Swipe me'));

  LView.PressAt(20, 10);
  LView.MoveTo(20 + LView.Width * 0.6, 10);
  LView.ReleaseAt(20 + LView.Width * 0.6, 10);

  Assert.AreEqual(1, FListener.CloseReasons.Count);
  Assert.IsTrue(FListener.CloseReasons[0] = tcrDismissed);
  Assert.AreEqual(0, CountViews);
end;

procedure TSnackbarTests.TestShortSwipeKeepsTheMessage;
var
  LView: TViewAccess;
begin
  FSnackbar.Show('Swipe me', sbkInformation, 0);
  LView := TViewAccess(FindView('Swipe me'));

  LView.PressAt(20, 10);
  LView.MoveTo(20 + LView.Width * 0.2, 10);
  LView.ReleaseAt(20 + LView.Width * 0.2, 10);

  Assert.AreEqual(0, FListener.CloseReasons.Count);
  Assert.AreEqual(1, CountViews);
end;

procedure TSnackbarTests.TestShowAddsAViewOfTheKind;
var
  LView: TS4YSnackbarView;
begin
  FSnackbar.Show('Failed', sbkDanger, 0);

  LView := FindView('Failed');

  Assert.IsNotNull(LView);
  Assert.IsTrue(LView.Kind = sbkDanger);
end;

procedure TSnackbarTests.TestShowReturnsIncreasingIds;
var
  LFirst: Integer;
  LSecond: Integer;
begin
  LFirst := FSnackbar.Show('One', sbkInformation, 0);
  LSecond := FSnackbar.Show('Two', sbkInformation, 0);

  Assert.IsTrue(LFirst > 0);
  Assert.IsTrue(LSecond > LFirst);
end;

procedure TSnackbarTests.TestTapDismisses;
var
  LView: TViewAccess;
begin
  FSnackbar.Show('Tap me', sbkInformation, 0);
  LView := TViewAccess(FindView('Tap me'));

  LView.Tap;

  Assert.IsTrue(FListener.CloseReasons[0] = tcrDismissed);
  Assert.AreEqual(0, CountViews);
end;

initialization
  TDUnitX.RegisterTestFixture(TSnackbarTests);

end.
