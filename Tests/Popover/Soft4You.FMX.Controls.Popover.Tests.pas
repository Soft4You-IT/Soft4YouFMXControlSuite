unit Soft4You.FMX.Controls.Popover.Tests;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  DUnitX tests of the popover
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
  System.UITypes,

  DUnitX.TestFramework,

  FMX.Controls,
  FMX.Forms,
  FMX.StdCtrls,
  FMX.Types,

  Soft4You.FMX.Controls.Popover,
  Soft4You.FMX.Controls.Popover.TestFrame,
  Soft4You.FMX.Controls.Popover.Types,
  Soft4You.FMX.Controls.Popover.View,
  Soft4You.FMX.Controls.Tooltip.Layer;

type
  // Keeps what the events of a popover tell
  TEventLog = class
  private
    FCanClose: Boolean;
    FCloseCount: Integer;
    FLastReason: TS4YPopoverCloseReason;
    FShowCount: Integer;
  public
    constructor Create;

    procedure BeforeClose(Sender: TObject; const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
    procedure Closed(Sender: TObject; const AReason: TS4YPopoverCloseReason);
    procedure CreateContent(Sender: TObject; var AContent: TS4YPopoverFrame);
    procedure Shown(Sender: TObject);

    property CanClose: Boolean read FCanClose write FCanClose;
    property CloseCount: Integer read FCloseCount;
    property LastReason: TS4YPopoverCloseReason read FLastReason;
    property ShowCount: Integer read FShowCount;
  end;

  [TestFixture]
  TPopoverTests = class
  private
    FButton: TButton;
    FForm: TForm;
    FLog: TEventLog;
    FPopover: TS4YPopover;

    // Helpers: what the popover put in the layer of the form
    function FindLayer: TS4YOverlayLayer;
    function FindVeil: TControl;
    function FindView: TS4YPopoverView;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestDefaults;
    [Test]
    procedure TestOpenWithoutContentRaises;
    [Test]
    procedure TestOpenShowsTheFrameBelowTheControl;
    [Test]
    procedure TestTheHeaderMakesTheBoxTaller;
    [Test]
    procedure TestStaysInsideTheForm;
    [Test]
    procedure TestCloseTakesTheFrameOut;
    [Test]
    procedure TestEventsTellTheReason;
    [Test]
    procedure TestBeforeCloseCanKeepItOpen;
    [Test]
    procedure TestFrameClosesThePopover;
    [Test]
    procedure TestOutsideClickCloses;
    [Test]
    procedure TestNoVeilWithoutCloseOnOutsideClick;
    [Test]
    procedure TestEscapeInTheFrameCloses;
    [Test]
    procedure TestCloseButtonCloses;
    [Test]
    procedure TestOnlyOneIsOpen;
    [Test]
    procedure TestCacheContentKeepsTheFrame;
    [Test]
    procedure TestWithoutCacheTheFrameIsMadeAgain;
    [Test]
    procedure TestOnCreateContentMakesTheFrame;
    [Test]
    procedure TestToggle;
    [Test]
    procedure TestOpenAtAPoint;
    [Test]
    procedure TestTheFrameKnowsTheTarget;
  end;

implementation

{ TEventLog }

procedure TEventLog.BeforeClose(Sender: TObject; const AReason: TS4YPopoverCloseReason; var CanClose: Boolean);
begin
  CanClose := FCanClose;
end;

procedure TEventLog.Closed(Sender: TObject; const AReason: TS4YPopoverCloseReason);
begin
  Inc(FCloseCount);
  FLastReason := AReason;
end;

constructor TEventLog.Create;
begin
  inherited;

  FCanClose := True;
end;

procedure TEventLog.CreateContent(Sender: TObject; var AContent: TS4YPopoverFrame);
begin
  AContent := TTestFrame.Create(TComponent(Sender));
end;

procedure TEventLog.Shown(Sender: TObject);
begin
  Inc(FShowCount);
end;

{ TPopoverTests }

function TPopoverTests.FindLayer: TS4YOverlayLayer;
var
  I: Integer;
begin
  Result := nil;

  for I := 0 to FForm.ChildrenCount - 1 do
  begin
    if FForm.Children[I] is TS4YOverlayLayer then
    begin
      Result := TS4YOverlayLayer(FForm.Children[I]);
    end;
  end;
end;

function TPopoverTests.FindVeil: TControl;
var
  LLayer: TS4YOverlayLayer;
  I: Integer;
begin
  Result := nil;
  LLayer := FindLayer;

  if LLayer = nil then
  begin
    Exit;
  end;

  for I := 0 to LLayer.ChildrenCount - 1 do
  begin
    if (LLayer.Children[I] is TControl) and (TControl(LLayer.Children[I]).TagString = 'S4YPopoverVeil') then
    begin
      Result := TControl(LLayer.Children[I]);
    end;
  end;
end;

function TPopoverTests.FindView: TS4YPopoverView;
var
  LLayer: TS4YOverlayLayer;
  I: Integer;
begin
  Result := nil;
  LLayer := FindLayer;

  if LLayer = nil then
  begin
    Exit;
  end;

  for I := 0 to LLayer.ChildrenCount - 1 do
  begin
    if LLayer.Children[I] is TS4YPopoverView then
    begin
      Result := TS4YPopoverView(LLayer.Children[I]);
    end;
  end;
end;

procedure TPopoverTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FForm.SetBounds(100, 100, 400, 450);
  FButton := TButton.Create(FForm);
  FButton.Parent := FForm;
  FButton.SetBounds(150, 100, 80, 24);
  FLog := TEventLog.Create;
  FPopover := TS4YPopover.Create(nil);
  FPopover.Animated := False;
  FPopover.ContentClass := TTestFrame;
  FPopover.OnBeforeClose := FLog.BeforeClose;
  FPopover.OnClose := FLog.Closed;
  FPopover.OnShow := FLog.Shown;
  FForm.Show;
  Application.ProcessMessages;
end;

procedure TPopoverTests.TearDown;
begin
  FPopover.Free;
  FForm.Free;
  FLog.Free;
end;

procedure TPopoverTests.TestBeforeCloseCanKeepItOpen;
begin
  FPopover.Open(FButton);
  FLog.CanClose := False;

  Assert.IsFalse(FPopover.Close);
  Assert.IsTrue(FPopover.IsOpen);
  Assert.AreEqual(0, FLog.CloseCount);

  FLog.CanClose := True;

  Assert.IsTrue(FPopover.Close);
  Assert.IsFalse(FPopover.IsOpen);
end;

procedure TPopoverTests.TestCacheContentKeepsTheFrame;
var
  LFirst: TS4YPopoverFrame;
begin
  FPopover.Open(FButton);
  LFirst := FPopover.Content;
  FPopover.Close;

  Assert.IsNotNull(FPopover.Content);

  FPopover.Open(FButton);

  Assert.AreSame(LFirst, FPopover.Content);
end;

procedure TPopoverTests.TestCloseButtonCloses;
var
  LView: TS4YPopoverView;
begin
  FPopover.Open(FButton);
  LView := FindView;

  // The click on the close button of the header
  LView.OnCloseClick(LView);

  Assert.IsFalse(FPopover.IsOpen);
  Assert.AreEqual(Ord(pcrCloseButton), Ord(FLog.LastReason));
end;

procedure TPopoverTests.TestCloseTakesTheFrameOut;
begin
  FPopover.Open(FButton);

  Assert.IsTrue(FPopover.Close);
  Assert.IsFalse(FPopover.IsOpen);
  Assert.IsNull(FPopover.Content.Parent);
  Assert.IsFalse(FindView.Visible);
  Assert.IsNull(FindVeil);
  Assert.IsNull(FPopover.Target);
end;

procedure TPopoverTests.TestDefaults;
var
  LFresh: TS4YPopover;
begin
  LFresh := TS4YPopover.Create(nil);
  try
    Assert.IsTrue(LFresh.Animated);
    Assert.AreEqual(120, LFresh.AnimationDuration);
    Assert.IsTrue(LFresh.CacheContent);
    Assert.IsTrue(LFresh.CloseOnOutsideClick);
    Assert.IsTrue(LFresh.ShowArrow);
    Assert.IsFalse(LFresh.IsOpen);
    Assert.IsNull(LFresh.Content);
  finally
    LFresh.Free;
  end;
end;

procedure TPopoverTests.TestEscapeInTheFrameCloses;
var
  LKey: Word;
  LKeyChar: WideChar;
begin
  FPopover.Open(FButton);
  LKey := vkEscape;
  LKeyChar := #0;

  FPopover.Content.KeyDown(LKey, LKeyChar, []);

  Assert.IsFalse(FPopover.IsOpen);
  Assert.AreEqual(Ord(pcrEscape), Ord(FLog.LastReason));
end;

procedure TPopoverTests.TestEventsTellTheReason;
begin
  FPopover.Open(FButton);

  Assert.AreEqual(1, FLog.ShowCount);

  FPopover.Close;

  Assert.AreEqual(1, FLog.CloseCount);
  Assert.AreEqual(Ord(pcrCode), Ord(FLog.LastReason));
end;

procedure TPopoverTests.TestFrameClosesThePopover;
begin
  FPopover.Open(FButton);

  // A button of the frame: "Apply"
  FPopover.Content.ClosePopover;

  Assert.IsFalse(FPopover.IsOpen);
  Assert.AreEqual(Ord(pcrCode), Ord(FLog.LastReason));
end;

procedure TPopoverTests.TestNoVeilWithoutCloseOnOutsideClick;
begin
  FPopover.CloseOnOutsideClick := False;
  FPopover.Open(FButton);

  Assert.IsNull(FindVeil);
end;

procedure TPopoverTests.TestOnCreateContentMakesTheFrame;
begin
  FPopover.ContentClass := nil;
  FPopover.OnCreateContent := FLog.CreateContent;
  FPopover.Open(FButton);

  Assert.IsNotNull(FPopover.Content);
  Assert.AreEqual(TTestFrame.ClassName, FPopover.Content.ClassName);
end;

procedure TPopoverTests.TestOnlyOneIsOpen;
var
  LSecond: TS4YPopover;
begin
  LSecond := TS4YPopover.Create(nil);
  try
    LSecond.Animated := False;
    LSecond.ContentClass := TTestFrame;
    FPopover.Open(FButton);
    LSecond.Open(FButton);

    Assert.IsFalse(FPopover.IsOpen);
    Assert.IsTrue(LSecond.IsOpen);
    Assert.AreEqual(Ord(pcrAnotherOpened), Ord(FLog.LastReason));
  finally
    LSecond.Free;
  end;
end;

procedure TPopoverTests.TestOpenAtAPoint;
var
  LView: TS4YPopoverView;
begin
  FPopover.OpenAt(FForm, TPointF.Create(200, 150));
  LView := FindView;

  Assert.IsTrue(FPopover.IsOpen);
  Assert.IsNull(FPopover.Target);
  Assert.IsTrue(LView.Position.Y >= 150, 'The box is not below the point');
end;

procedure TPopoverTests.TestOpenShowsTheFrameBelowTheControl;
var
  LView: TS4YPopoverView;
begin
  FPopover.Open(FButton);
  LView := FindView;

  Assert.IsTrue(FPopover.IsOpen);
  Assert.IsNotNull(LView);
  Assert.IsTrue(LView.Visible);
  Assert.AreSame(FButton, FPopover.Target);
  Assert.AreSame(TFmxObject(LView.ContentHost), FPopover.Content.Parent);
  Assert.IsTrue(FPopover.Content.Visible);
  Assert.IsTrue(LView.Position.Y >= FButton.AbsoluteRect.Bottom, 'The box is not below the control');
  Assert.IsNotNull(FindVeil);
end;

procedure TPopoverTests.TestOpenWithoutContentRaises;
var
  LButton: TButton;
  LPopover: TS4YPopover;
begin
  LButton := FButton;
  LPopover := FPopover;
  LPopover.ContentClass := nil;

  Assert.WillRaise(
    procedure
    begin
      LPopover.Open(LButton);
    end, EInvalidOperation);
  Assert.IsFalse(FPopover.IsOpen);
end;

procedure TPopoverTests.TestOutsideClickCloses;
var
  LVeil: TControl;
begin
  FPopover.Open(FButton);
  LVeil := FindVeil;

  Assert.IsNotNull(LVeil);

  LVeil.OnMouseDown(LVeil, TMouseButton.mbLeft, [ssLeft], 5, 5);

  Assert.IsFalse(FPopover.IsOpen);
  Assert.AreEqual(Ord(pcrOutsideClick), Ord(FLog.LastReason));
end;

procedure TPopoverTests.TestStaysInsideTheForm;
var
  LView: TS4YPopoverView;
begin
  FButton.SetBounds(FForm.ClientWidth - 90, 100, 80, 24);
  FPopover.Open(FButton);
  LView := FindView;

  Assert.IsTrue(LView.Position.X >= 0);
  Assert.IsTrue(LView.Position.X + LView.Width <= FForm.ClientWidth + 0.5, 'The box goes out of the form');
end;

procedure TPopoverTests.TestTheFrameKnowsTheTarget;
begin
  FPopover.Open(FButton);

  Assert.AreSame(FButton, FPopover.Content.Target);
  Assert.AreSame(FPopover, FPopover.Content.Popover);
end;

procedure TPopoverTests.TestTheHeaderMakesTheBoxTaller;
var
  LView: TS4YPopoverView;
begin
  // The frame of the tests has a title and the close button: the box is taller than the frame and its padding
  FPopover.Open(FButton);
  LView := FindView;

  Assert.IsTrue(LView.Height > FPopover.Content.Height + 40, 'There is no header');
  Assert.IsTrue(LView.Width > FPopover.Content.Width);
end;

procedure TPopoverTests.TestToggle;
begin
  FPopover.Toggle(FButton);

  Assert.IsTrue(FPopover.IsOpen);

  FPopover.Toggle(FButton);

  Assert.IsFalse(FPopover.IsOpen);
end;

procedure TPopoverTests.TestWithoutCacheTheFrameIsMadeAgain;
begin
  FPopover.CacheContent := False;
  FPopover.Open(FButton);
  FPopover.Close;

  Assert.IsNull(FPopover.Content);

  FPopover.Open(FButton);

  Assert.IsNotNull(FPopover.Content);
end;

initialization
  TDUnitX.RegisterTestFixture(TPopoverTests);

end.
