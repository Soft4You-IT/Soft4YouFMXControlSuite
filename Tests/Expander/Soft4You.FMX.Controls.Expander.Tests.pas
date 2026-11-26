unit Soft4You.FMX.Controls.Expander.Tests;

{
  DUnitX tests for TS4YExpander: the height after expanding and collapsing, with and without the
  animation, and the state of the control when OnExpandedChanged fires.

  The expander is placed on a form because the animation needs a root: without it FMX jumps to the end
  of the animation at once. The animation is advanced by hand (ProcessTick), so no message loop is needed.

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  System.Classes,
  FMX.Ani,
  FMX.Forms,
  DUnitX.TestFramework,
  Soft4You.FMX.Controls.Expander;

type
  // Records what the handler of OnExpandedChanged finds
  TEventRecorder = class
  private
    FCount: Integer;
    FExpander: TS4YExpander;
    FHeightAtEvent: Single;
  public
    constructor Create(const AExpander: TS4YExpander);

    procedure Handle(Sender: TObject);

    property Count: Integer read FCount;
    property HeightAtEvent: Single read FHeightAtEvent;
  end;

  [TestFixture]
  TExpanderTests = class
  private
    const
      C_HEADER_HEIGHT = 30;
      C_EXPANDED_HEIGHT = 200;
    var
      FExpander: TS4YExpander;
      FForm: TForm;

    // Helper: the animation of the height, created when the first animation starts
    function FindHeightAnimation: TFloatAnimation;

    // Helper: advances the running animation by a fraction of its duration
    procedure Tick(AFraction: Single);

    // Helper: runs the animation to its end
    procedure FinishAnimation;

    // Helper: compares with a tolerance, which the Single type needs
    procedure AssertHeight(AExpected, AActual: Single);
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;

    [Test] procedure Test_NotAnimated_CollapseAndExpand_ChangeTheHeightAtOnce;
    [Test] procedure Test_NotAnimated_ManyCycles_KeepTheExpandedHeight;
    [Test] procedure Test_Animated_Collapse_StartsFromTheExpandedHeight;
    [Test] procedure Test_Animated_Collapse_GoesThroughTheIntermediateHeights;
    [Test] procedure Test_Animated_Collapse_EndsAtTheHeaderHeight;
    [Test] procedure Test_Animated_Expand_EndsAtTheExpandedHeight;
    [Test] procedure Test_Animated_ManyCycles_KeepTheExpandedHeight;
    [Test] procedure Test_Animated_ToggleWhileRunning_EndsExpanded;
    [Test] procedure Test_Animated_ToggleWhileRunning_EndsCollapsed;
    [Test] procedure Test_Animated_ContentIsVisibleWhileCollapsing_HiddenAfter;
    [Test] procedure Test_Animated_ClipChildren_IsRestored;
    [Test] procedure Test_Event_FiresOnce;
    [Test] procedure Test_Event_NotAnimated_FindsTheFinalHeight;
    [Test] procedure Test_Event_Expand_NotAnimated_FindsTheFinalHeight;
    [Test] procedure Test_Event_Animated_DoesNotFireWhileRunning;
    [Test] procedure Test_Event_Animated_FiresAtTheEnd_WithTheFinalHeight;
    [Test] procedure Test_Event_Animated_Expand_FindsTheFinalHeight;
    [Test] procedure Test_Event_Animated_ToggleWhileRunning_FiresOnce;
  end;

implementation

uses
  System.SysUtils,
  System.Math,
  FMX.Controls,
  FMX.Types;

{ TEventRecorder }

constructor TEventRecorder.Create(const AExpander: TS4YExpander);
begin
  inherited Create;

  FExpander := AExpander;
end;

procedure TEventRecorder.Handle(Sender: TObject);
begin
  Inc(FCount);
  FHeightAtEvent := FExpander.Height;
end;

{ TExpanderTests }

procedure TExpanderTests.AssertHeight(AExpected, AActual: Single);
begin
  Assert.AreEqual(Double(AExpected), Double(AActual), 0.5);
end;

procedure TExpanderTests.FinishAnimation;
var
  LAnimation: TFloatAnimation;
begin
  LAnimation := FindHeightAnimation;

  if (LAnimation <> nil) and LAnimation.Running then
  begin
    LAnimation.ProcessTick(LAnimation.Duration, LAnimation.Duration + 1);
  end;
end;

function TExpanderTests.FindHeightAnimation: TFloatAnimation;
var
  LIndex: Integer;
begin
  Result := nil;

  for LIndex := 0 to FExpander.ChildrenCount - 1 do
  begin
    if FExpander.Children[LIndex] is TFloatAnimation then
    begin
      Result := TFloatAnimation(FExpander.Children[LIndex]);
    end;
  end;
end;

procedure TExpanderTests.Setup;
begin
  FForm := TForm.CreateNew(nil);

  FExpander := TS4YExpander.Create(FForm);
  FExpander.HeaderHeight := C_HEADER_HEIGHT;
  FExpander.Width := 300;
  FExpander.Height := C_EXPANDED_HEIGHT;
  FExpander.AnimationDuration := 0.4;
  FExpander.Parent := FForm;
end;

procedure TExpanderTests.TearDown;
begin
  FForm.Free;
end;

procedure TExpanderTests.Tick(AFraction: Single);
var
  LAnimation: TFloatAnimation;
begin
  LAnimation := FindHeightAnimation;

  Assert.IsNotNull(LAnimation, 'The animation of the height does not exist');
  Assert.IsTrue(LAnimation.Running, 'The animation of the height is not running');

  LAnimation.ProcessTick(LAnimation.Duration * AFraction, LAnimation.Duration * AFraction);
end;

procedure TExpanderTests.Test_Animated_Collapse_EndsAtTheHeaderHeight;
begin
  FExpander.Animated := True;

  FExpander.IsExpanded := False;
  FinishAnimation;

  AssertHeight(C_HEADER_HEIGHT, FExpander.Height);
end;

procedure TExpanderTests.Test_Animated_Collapse_GoesThroughTheIntermediateHeights;
begin
  FExpander.Animated := True;

  FExpander.IsExpanded := False;
  Tick(0.5);

  Assert.IsTrue(FExpander.Height > C_HEADER_HEIGHT + 1, 'Still at the final height');
  Assert.IsTrue(FExpander.Height < C_EXPANDED_HEIGHT - 1, 'Still at the initial height');
end;

procedure TExpanderTests.Test_Animated_Collapse_StartsFromTheExpandedHeight;
begin
  FExpander.Animated := True;

  FExpander.IsExpanded := False;

  AssertHeight(C_EXPANDED_HEIGHT, FExpander.Height);
end;

procedure TExpanderTests.Test_Animated_ClipChildren_IsRestored;
begin
  FExpander.Animated := True;
  FExpander.ClipChildren := False;

  FExpander.IsExpanded := False;
  FinishAnimation;
  FExpander.IsExpanded := True;
  FinishAnimation;

  Assert.IsFalse(FExpander.ClipChildren);
end;

procedure TExpanderTests.Test_Animated_ContentIsVisibleWhileCollapsing_HiddenAfter;
var
  LContent: TControl;
  LIndex: Integer;
begin
  LContent := nil;

  for LIndex := 0 to FExpander.ChildrenCount - 1 do
  begin
    if (FExpander.Children[LIndex] is TControl) and (FExpander.Children[LIndex].ClassName = 'TContent') then
    begin
      LContent := TControl(FExpander.Children[LIndex]);
    end;
  end;

  Assert.IsNotNull(LContent, 'The content of the expander does not exist');

  FExpander.Animated := True;
  FExpander.IsExpanded := False;
  Tick(0.5);

  Assert.IsTrue(LContent.Visible, 'The content is hidden while the control is collapsing');

  FinishAnimation;

  Assert.IsFalse(LContent.Visible, 'The content is visible after the collapse');
end;

procedure TExpanderTests.Test_Animated_Expand_EndsAtTheExpandedHeight;
begin
  FExpander.Animated := True;
  FExpander.IsExpanded := False;
  FinishAnimation;

  FExpander.IsExpanded := True;
  FinishAnimation;

  AssertHeight(C_EXPANDED_HEIGHT, FExpander.Height);
end;

procedure TExpanderTests.Test_Animated_ManyCycles_KeepTheExpandedHeight;
var
  LCycle: Integer;
begin
  FExpander.Animated := True;

  for LCycle := 1 to 5 do
  begin
    FExpander.IsExpanded := False;
    FinishAnimation;
    AssertHeight(C_HEADER_HEIGHT, FExpander.Height);

    FExpander.IsExpanded := True;
    FinishAnimation;
    AssertHeight(C_EXPANDED_HEIGHT, FExpander.Height);
  end;
end;

procedure TExpanderTests.Test_Animated_ToggleWhileRunning_EndsCollapsed;
begin
  FExpander.Animated := True;

  // Collapse, expand halfway, collapse again
  FExpander.IsExpanded := False;
  Tick(0.5);
  FExpander.IsExpanded := True;
  Tick(0.3);
  FExpander.IsExpanded := False;
  FinishAnimation;

  AssertHeight(C_HEADER_HEIGHT, FExpander.Height);

  // And the expanded height is still the original one
  FExpander.IsExpanded := True;
  FinishAnimation;

  AssertHeight(C_EXPANDED_HEIGHT, FExpander.Height);
end;

procedure TExpanderTests.Test_Animated_ToggleWhileRunning_EndsExpanded;
begin
  FExpander.Animated := True;

  // Collapse, then expand again before the collapse ends
  FExpander.IsExpanded := False;
  Tick(0.5);
  FExpander.IsExpanded := True;
  FinishAnimation;

  AssertHeight(C_EXPANDED_HEIGHT, FExpander.Height);
end;

procedure TExpanderTests.Test_Event_Expand_NotAnimated_FindsTheFinalHeight;
var
  LRecorder: TEventRecorder;
begin
  LRecorder := TEventRecorder.Create(FExpander);
  try
    FExpander.IsExpanded := False;
    FExpander.OnExpandedChanged := LRecorder.Handle;

    FExpander.IsExpanded := True;

    // The height of the expanded control, not the one that the base class sets for a moment
    AssertHeight(C_EXPANDED_HEIGHT, LRecorder.HeightAtEvent);
  finally
    FExpander.OnExpandedChanged := nil;
    LRecorder.Free;
  end;
end;

procedure TExpanderTests.Test_Event_FiresOnce;
var
  LRecorder: TEventRecorder;
begin
  LRecorder := TEventRecorder.Create(FExpander);
  try
    FExpander.OnExpandedChanged := LRecorder.Handle;

    FExpander.IsExpanded := False;
    FExpander.IsExpanded := True;
    // The same value is not a change
    FExpander.IsExpanded := True;

    Assert.AreEqual(2, LRecorder.Count);
  finally
    FExpander.OnExpandedChanged := nil;
    LRecorder.Free;
  end;
end;

procedure TExpanderTests.Test_Event_Animated_DoesNotFireWhileRunning;
var
  LRecorder: TEventRecorder;
begin
  LRecorder := TEventRecorder.Create(FExpander);
  try
    FExpander.Animated := True;
    FExpander.OnExpandedChanged := LRecorder.Handle;

    FExpander.IsExpanded := False;
    Tick(0.5);

    Assert.AreEqual(0, LRecorder.Count);
  finally
    FExpander.OnExpandedChanged := nil;
    LRecorder.Free;
  end;
end;

procedure TExpanderTests.Test_Event_Animated_Expand_FindsTheFinalHeight;
var
  LRecorder: TEventRecorder;
begin
  LRecorder := TEventRecorder.Create(FExpander);
  try
    FExpander.Animated := True;
    FExpander.IsExpanded := False;
    FinishAnimation;
    FExpander.OnExpandedChanged := LRecorder.Handle;

    FExpander.IsExpanded := True;
    FinishAnimation;

    Assert.AreEqual(1, LRecorder.Count);
    AssertHeight(C_EXPANDED_HEIGHT, LRecorder.HeightAtEvent);
  finally
    FExpander.OnExpandedChanged := nil;
    LRecorder.Free;
  end;
end;

procedure TExpanderTests.Test_Event_Animated_FiresAtTheEnd_WithTheFinalHeight;
var
  LRecorder: TEventRecorder;
begin
  LRecorder := TEventRecorder.Create(FExpander);
  try
    FExpander.Animated := True;
    FExpander.OnExpandedChanged := LRecorder.Handle;

    FExpander.IsExpanded := False;
    FinishAnimation;

    Assert.AreEqual(1, LRecorder.Count);
    AssertHeight(C_HEADER_HEIGHT, LRecorder.HeightAtEvent);
  finally
    FExpander.OnExpandedChanged := nil;
    LRecorder.Free;
  end;
end;

procedure TExpanderTests.Test_Event_Animated_ToggleWhileRunning_FiresOnce;
var
  LRecorder: TEventRecorder;
begin
  LRecorder := TEventRecorder.Create(FExpander);
  try
    FExpander.Animated := True;
    FExpander.OnExpandedChanged := LRecorder.Handle;

    FExpander.IsExpanded := False;
    Tick(0.5);
    FExpander.IsExpanded := True;
    FinishAnimation;

    Assert.AreEqual(1, LRecorder.Count);
    AssertHeight(C_EXPANDED_HEIGHT, LRecorder.HeightAtEvent);
  finally
    FExpander.OnExpandedChanged := nil;
    LRecorder.Free;
  end;
end;

procedure TExpanderTests.Test_Event_NotAnimated_FindsTheFinalHeight;
var
  LRecorder: TEventRecorder;
begin
  LRecorder := TEventRecorder.Create(FExpander);
  try
    FExpander.OnExpandedChanged := LRecorder.Handle;

    FExpander.IsExpanded := False;

    // The height of the header, not the one that the base class sets for a moment
    AssertHeight(C_HEADER_HEIGHT, LRecorder.HeightAtEvent);
  finally
    FExpander.OnExpandedChanged := nil;
    LRecorder.Free;
  end;
end;

procedure TExpanderTests.Test_NotAnimated_CollapseAndExpand_ChangeTheHeightAtOnce;
begin
  FExpander.IsExpanded := False;

  AssertHeight(C_HEADER_HEIGHT, FExpander.Height);

  FExpander.IsExpanded := True;

  AssertHeight(C_EXPANDED_HEIGHT, FExpander.Height);
end;

procedure TExpanderTests.Test_NotAnimated_ManyCycles_KeepTheExpandedHeight;
var
  LCycle: Integer;
begin
  for LCycle := 1 to 5 do
  begin
    FExpander.IsExpanded := False;
    FExpander.IsExpanded := True;
  end;

  AssertHeight(C_EXPANDED_HEIGHT, FExpander.Height);
end;

initialization
  TDUnitX.RegisterTestFixture(TExpanderTests);

end.
