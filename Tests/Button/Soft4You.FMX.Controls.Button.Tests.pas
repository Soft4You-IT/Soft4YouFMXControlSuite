unit Soft4You.FMX.Controls.Button.Tests;

{
  DUnitX tests for TS4YButton: the toggle and the group of a TSpeedButton, the
  Default and Cancel of a TButton, and the embedding in a TEdit.

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  System.Classes,
  System.UITypes,
  DUnitX.TestFramework,
  FMX.Forms,
  FMX.StdCtrls,
  Soft4You.FMX.Controls.Button;

type
  // Counts the clicks of a button
  TClickCounter = class
  public
    Count: Integer;

    procedure Clicked(Sender: TObject);
  end;

  [TestFixture]
  TButtonTests = class
  private
    FButton: TS4YButton;
    FClicks: TClickCounter;
    FForm: TForm;

    // Helper: a button in the form, with its own group
    function AddButton(const AGroupName: string): TS4YButton;

    // Helper: presses and releases the left button of the mouse on the button
    procedure ClickWithMouse(AButton: TS4YButton);

    // Helper: sends a key to the button
    procedure PressKey(AKey: Word; AKeyChar: Char);
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;

    [Test] procedure Test_Defaults;
    [Test] procedure Test_IsChecked_NeedsStaysPressed;
    [Test] procedure Test_IsChecked_FollowsIsPressed;
    [Test] procedure Test_Mouse_TogglesAStayPressedButton;
    [Test] procedure Test_Mouse_ADefaultButtonDoesNotStayDown;
    [Test] procedure Test_Space_TogglesAndClicks;
    [Test] procedure Test_Space_OnANormalButtonOnlyClicks;
    [Test] procedure Test_Group_PuttingOneDownReleasesTheOther;
    [Test] procedure Test_Group_ClickingTheDownButtonKeepsItDown;
    [Test] procedure Test_Group_OtherGroupsAreNotTouched;
    [Test] procedure Test_Group_NoGroupButtonsToggleIndependently;
    [Test] procedure Test_Default_TurnsOffTheToggle;
    [Test] procedure Test_Cancel_TurnsOffTheToggle;
    [Test] procedure Test_StaysPressed_TurnsOffDefaultAndCancel;
    [Test] procedure Test_Default_ClicksOnEnter;
    [Test] procedure Test_Cancel_ClicksOnEscape;
    [Test] procedure Test_NotDefault_DoesNotClickOnEnterFromTheDialog;
    [Test] procedure Test_EditControl_IsImplemented;
    [Test] procedure Test_InsideAnEdit_ItIsMovedIntoTheButtonsOfTheEdit;
    [Test] procedure Test_InsideAnEdit_ClickGivesTheFocusToTheEdit;
    [Test] procedure Test_InsideAnEdit_WithFocusOfItsOwn_TakesTheFocus;
  end;

implementation

uses
  System.SysUtils,
  System.Types,
  FMX.Controls,
  FMX.Edit,
  FMX.Types;

type
  // Gives access to the protected methods that the tests call
  TButtonAccess = class(TS4YButton)
  public
    procedure DoAfterDialogKey(var AKey: Word);
    procedure DoMouseDown;
    procedure DoMouseUp;
  end;

procedure TButtonAccess.DoAfterDialogKey(var AKey: Word);
begin
  AfterDialogKey(AKey, []);
end;

procedure TButtonAccess.DoMouseDown;
begin
  MouseDown(TMouseButton.mbLeft, [ssLeft], 5, 5);
end;

procedure TButtonAccess.DoMouseUp;
begin
  MouseUp(TMouseButton.mbLeft, [], 5, 5);
end;

{ TClickCounter }

procedure TClickCounter.Clicked(Sender: TObject);
begin
  Inc(Count);
end;

{ TButtonTests }

function TButtonTests.AddButton(const AGroupName: string): TS4YButton;
begin
  Result := TS4YButton.Create(FForm);
  Result.Width := 50;
  Result.Height := 20;
  Result.StaysPressed := True;
  Result.GroupName := AGroupName;
  Result.Parent := FForm;
end;

procedure TButtonTests.ClickWithMouse(AButton: TS4YButton);
begin
  TButtonAccess(AButton).DoMouseDown;
  TButtonAccess(AButton).DoMouseUp;
end;

procedure TButtonTests.PressKey(AKey: Word; AKeyChar: Char);
var
  LKey: Word;
  LKeyChar: Char;
begin
  LKey := AKey;
  LKeyChar := AKeyChar;

  FButton.KeyDown(LKey, LKeyChar, []);
end;

procedure TButtonTests.Setup;
begin
  FForm := TForm.CreateNew(nil);
  FClicks := TClickCounter.Create;
  FButton := TS4YButton.Create(FForm);
  FButton.Width := 50;
  FButton.Height := 20;
  FButton.OnClick := FClicks.Clicked;
  FButton.Parent := FForm;
end;

procedure TButtonTests.TearDown;
begin
  FForm.Free;
  FClicks.Free;
end;

procedure TButtonTests.Test_Cancel_ClicksOnEscape;
var
  LKey: Word;
begin
  FButton.Cancel := True;
  LKey := vkEscape;

  TButtonAccess(FButton).DoAfterDialogKey(LKey);

  Assert.AreEqual(1, FClicks.Count);
  Assert.AreEqual(0, Integer(LKey));
end;

procedure TButtonTests.Test_Cancel_TurnsOffTheToggle;
begin
  FButton.StaysPressed := True;
  FButton.GroupName := 'Tools';

  FButton.Cancel := True;

  Assert.IsFalse(FButton.StaysPressed);
  Assert.AreEqual('', FButton.GroupName);
end;

procedure TButtonTests.Test_Default_ClicksOnEnter;
var
  LKey: Word;
begin
  FButton.Default := True;
  LKey := vkReturn;

  TButtonAccess(FButton).DoAfterDialogKey(LKey);

  Assert.AreEqual(1, FClicks.Count);
  Assert.AreEqual(0, Integer(LKey));
end;

procedure TButtonTests.Test_Default_TurnsOffTheToggle;
begin
  FButton.StaysPressed := True;

  FButton.Default := True;

  Assert.IsFalse(FButton.StaysPressed);
end;

procedure TButtonTests.Test_Defaults;
begin
  Assert.IsTrue(FButton.CanFocus);
  Assert.IsFalse(FButton.StaysPressed);
  Assert.IsFalse(FButton.IsChecked);
  Assert.IsFalse(FButton.Default);
  Assert.IsFalse(FButton.Cancel);
  Assert.AreEqual('', FButton.GroupName);
end;

procedure TButtonTests.Test_EditControl_IsImplemented;
var
  LEditControl: IEditControl;
begin
  Assert.IsTrue(Supports(FButton, IEditControl, LEditControl));
  Assert.AreSame(TObject(FButton), TObject(LEditControl.GetControl));
end;

procedure TButtonTests.Test_Group_ClickingTheDownButtonKeepsItDown;
var
  LFirst: TS4YButton;
begin
  LFirst := AddButton('Tools');

  ClickWithMouse(LFirst);
  ClickWithMouse(LFirst);

  Assert.IsTrue(LFirst.IsChecked);
end;

procedure TButtonTests.Test_Group_NoGroupButtonsToggleIndependently;
var
  LFirst: TS4YButton;
  LSecond: TS4YButton;
begin
  LFirst := AddButton('');
  LSecond := AddButton('');

  ClickWithMouse(LFirst);
  ClickWithMouse(LSecond);
  Assert.IsTrue(LFirst.IsChecked);
  Assert.IsTrue(LSecond.IsChecked);

  ClickWithMouse(LFirst);
  Assert.IsFalse(LFirst.IsChecked);
  Assert.IsTrue(LSecond.IsChecked);
end;

procedure TButtonTests.Test_Group_OtherGroupsAreNotTouched;
var
  LFirst: TS4YButton;
  LOther: TS4YButton;
begin
  LFirst := AddButton('Tools');
  LOther := AddButton('Views');

  ClickWithMouse(LOther);
  ClickWithMouse(LFirst);

  Assert.IsTrue(LFirst.IsChecked);
  Assert.IsTrue(LOther.IsChecked);
end;

procedure TButtonTests.Test_Group_PuttingOneDownReleasesTheOther;
var
  LFirst: TS4YButton;
  LSecond: TS4YButton;
begin
  LFirst := AddButton('Tools');
  LSecond := AddButton('Tools');

  ClickWithMouse(LFirst);
  Assert.IsTrue(LFirst.IsChecked);

  ClickWithMouse(LSecond);
  Assert.IsTrue(LSecond.IsChecked);
  Assert.IsFalse(LFirst.IsChecked);
end;

procedure TButtonTests.Test_IsChecked_FollowsIsPressed;
begin
  FButton.StaysPressed := True;

  FButton.IsChecked := True;
  Assert.IsTrue(FButton.IsPressed);

  FButton.IsPressed := False;
  Assert.IsFalse(FButton.IsChecked);
end;

procedure TButtonTests.Test_IsChecked_NeedsStaysPressed;
begin
  FButton.IsChecked := True;

  Assert.IsFalse(FButton.IsChecked);
end;

procedure TButtonTests.Test_Mouse_ADefaultButtonDoesNotStayDown;
begin
  FButton.Default := True;

  ClickWithMouse(FButton);

  Assert.IsFalse(FButton.IsChecked);
end;

procedure TButtonTests.Test_Mouse_TogglesAStayPressedButton;
begin
  FButton.StaysPressed := True;

  ClickWithMouse(FButton);
  Assert.IsTrue(FButton.IsChecked);

  ClickWithMouse(FButton);
  Assert.IsFalse(FButton.IsChecked);
end;

procedure TButtonTests.Test_NotDefault_DoesNotClickOnEnterFromTheDialog;
var
  LKey: Word;
begin
  LKey := vkReturn;

  TButtonAccess(FButton).DoAfterDialogKey(LKey);

  Assert.AreEqual(0, FClicks.Count);
  Assert.AreEqual(Integer(vkReturn), Integer(LKey));
end;

procedure TButtonTests.Test_Space_OnANormalButtonOnlyClicks;
begin
  PressKey(0, ' ');

  Assert.AreEqual(1, FClicks.Count);
  Assert.IsFalse(FButton.IsChecked);
end;

procedure TButtonTests.Test_Space_TogglesAndClicks;
begin
  FButton.StaysPressed := True;

  PressKey(0, ' ');
  Assert.IsTrue(FButton.IsChecked);
  Assert.AreEqual(1, FClicks.Count);

  PressKey(0, ' ');
  Assert.IsFalse(FButton.IsChecked);
  Assert.AreEqual(2, FClicks.Count);
end;

procedure TButtonTests.Test_StaysPressed_TurnsOffDefaultAndCancel;
begin
  FButton.Default := True;
  FButton.StaysPressed := True;
  Assert.IsFalse(FButton.Default);

  FButton.StaysPressed := False;
  FButton.Cancel := True;
  FButton.StaysPressed := True;
  Assert.IsFalse(FButton.Cancel);
end;

procedure TButtonTests.Test_InsideAnEdit_ClickGivesTheFocusToTheEdit;
var
  LEdit: TEdit;
begin
  LEdit := TEdit.Create(FForm);
  LEdit.Parent := FForm;
  FButton.Parent := LEdit;
  FButton.CanFocus := False;
  FButton.CanParentFocus := True;
  Assert.IsFalse(LEdit.IsFocused);

  ClickWithMouse(FButton);

  Assert.IsTrue(LEdit.IsFocused);
end;

procedure TButtonTests.Test_InsideAnEdit_ItIsMovedIntoTheButtonsOfTheEdit;
var
  LEdit: TEdit;
begin
  LEdit := TEdit.Create(FForm);
  LEdit.Parent := FForm;

  FButton.Parent := LEdit;

  Assert.IsTrue(FButton.Parent is TContentEdit);
  Assert.AreSame(TObject(LEdit.ButtonsContent), TObject(FButton.Parent));
  Assert.AreSame(TObject(LEdit), TObject(TContentEdit(FButton.Parent).Edit));
end;

procedure TButtonTests.Test_InsideAnEdit_WithFocusOfItsOwn_TakesTheFocus;
var
  LEdit: TEdit;
begin
  LEdit := TEdit.Create(FForm);
  LEdit.Parent := FForm;
  FButton.Parent := LEdit;
  FButton.CanFocus := True;

  ClickWithMouse(FButton);

  Assert.IsFalse(LEdit.IsFocused);
end;

initialization
  TDUnitX.RegisterTestFixture(TButtonTests);

end.
