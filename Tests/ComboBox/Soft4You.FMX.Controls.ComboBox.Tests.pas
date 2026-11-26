unit Soft4You.FMX.Controls.ComboBox.Tests;

{
  DUnitX tests for TS4YComboBox: the user cannot change the value when the
  control is read only or when its binding does not allow editing.

  Run with: DUnitX console runner or IDE Test Runner.
}

interface

uses
  System.Classes,
  System.UITypes,
  DUnitX.TestFramework,
  Soft4You.FMX.Controls.ComboBox;

type
  // A link of a binding that is or is not in edit mode, as the one of a view
  TFakeEditLink = class(TInterfacedObject, IObserver, ISingleCastObserver, IEditLinkObserver)
  strict private
    FActive: Boolean;
    FEditResult: Boolean;
    FIsReadOnly: Boolean;
    FOnObserverToggle: TObserverToggleEvent;
  public
    constructor Create(AEditResult, AIsReadOnly: Boolean);

    { IObserver }
    procedure Removed;
    function GetActive: Boolean;
    procedure SetActive(Value: Boolean);
    function GetOnObserverToggle: TObserverToggleEvent;
    procedure SetOnObserverToggle(AEvent: TObserverToggleEvent);

    { IEditLinkObserver }
    procedure Update;
    function Edit: Boolean;
    procedure Reset;
    procedure Modified;
    function IsModified: Boolean;
    function IsValidChar(AKey: Char): Boolean;
    function IsRequired: Boolean;
    function GetIsReadOnly: Boolean;
    procedure SetIsReadOnly(Value: Boolean);
    function GetIsEditing: Boolean;
    procedure BeginUpdate;
    procedure EndUpdate;
    function GetUpdating: Boolean;
    function GetFormatLink: IEditFormatLink;
  end;

  [TestFixture]
  TComboBoxTests = class
  private
    FCombo: TS4YComboBox;

    // Helper: sends a key to the control and returns what is left of it
    function PressKey(AKey: Word; AKeyChar: Char): Word;

    // Helper: turns the wheel one notch down; returns Handled
    function TurnWheel: Boolean;
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;

    [Test] procedure Test_ReadOnly_IsFalseByDefault;
    [Test] procedure Test_Wheel_ChangesTheValue;
    [Test] procedure Test_Wheel_ReadOnly_DoesNothingAndIsNotHandled;
    [Test] procedure Test_NavigationKey_ReadOnly_IsConsumed;
    [Test] procedure Test_Character_ReadOnly_IsConsumed;
    [Test] procedure Test_IsValueChangingKey_OnlyCharactersAndNavigation;
    [Test] procedure Test_Key_NotReadOnly_ChangesTheValue;
    [Test] procedure Test_DropDown_ReadOnly_DoesNotOpen;
    [Test] procedure Test_Code_ReadOnly_CanStillChangeTheValue;
    [Test] procedure Test_Link_InEditMode_ChangesTheValue;
    [Test] procedure Test_Link_NotInEditMode_BlocksTheWheel;
    [Test] procedure Test_Link_ReadOnly_BlocksTheWheel;
    [Test] procedure Test_Link_NotInEditMode_BlocksTheKeys;
  end;

implementation

uses
  System.SysUtils;

type
  // Gives access to the protected methods that the tests call
  TComboBoxAccess = class(TS4YComboBox)
  public
    function ChangesValue(AKey: Word; AKeyChar: Char): Boolean;
  end;

function TComboBoxAccess.ChangesValue(AKey: Word; AKeyChar: Char): Boolean;
begin
  Result := IsValueChangingKey(AKey, AKeyChar);
end;

{ TFakeEditLink }

constructor TFakeEditLink.Create(AEditResult, AIsReadOnly: Boolean);
begin
  inherited Create;

  FActive := True;
  FEditResult := AEditResult;
  FIsReadOnly := AIsReadOnly;
end;

procedure TFakeEditLink.BeginUpdate;
begin
end;

function TFakeEditLink.Edit: Boolean;
begin
  Result := FEditResult;
end;

procedure TFakeEditLink.EndUpdate;
begin
end;

function TFakeEditLink.GetActive: Boolean;
begin
  Result := FActive;
end;

function TFakeEditLink.GetFormatLink: IEditFormatLink;
begin
  Result := nil;
end;

function TFakeEditLink.GetIsEditing: Boolean;
begin
  Result := FEditResult;
end;

function TFakeEditLink.GetIsReadOnly: Boolean;
begin
  Result := FIsReadOnly;
end;

function TFakeEditLink.GetOnObserverToggle: TObserverToggleEvent;
begin
  Result := FOnObserverToggle;
end;

function TFakeEditLink.GetUpdating: Boolean;
begin
  Result := False;
end;

function TFakeEditLink.IsModified: Boolean;
begin
  Result := False;
end;

function TFakeEditLink.IsRequired: Boolean;
begin
  Result := False;
end;

function TFakeEditLink.IsValidChar(AKey: Char): Boolean;
begin
  Result := True;
end;

procedure TFakeEditLink.Modified;
begin
end;

procedure TFakeEditLink.Removed;
begin
end;

procedure TFakeEditLink.Reset;
begin
end;

procedure TFakeEditLink.SetActive(Value: Boolean);
begin
  FActive := Value;
end;

procedure TFakeEditLink.SetIsReadOnly(Value: Boolean);
begin
  FIsReadOnly := Value;
end;

procedure TFakeEditLink.SetOnObserverToggle(AEvent: TObserverToggleEvent);
begin
  FOnObserverToggle := AEvent;
end;

procedure TFakeEditLink.Update;
begin
end;

{ TComboBoxTests }

function TComboBoxTests.PressKey(AKey: Word; AKeyChar: Char): Word;
var
  LKey: Word;
  LKeyChar: Char;
begin
  LKey := AKey;
  LKeyChar := AKeyChar;

  TComboBoxAccess(FCombo).KeyDown(LKey, LKeyChar, []);

  Result := LKey;
end;

procedure TComboBoxTests.Setup;
begin
  FCombo := TS4YComboBox.Create(nil);
  FCombo.Items.Add('One');
  FCombo.Items.Add('Two');
  FCombo.Items.Add('Three');
  FCombo.ItemIndex := 0;
end;

procedure TComboBoxTests.TearDown;
begin
  FCombo.Free;
end;

function TComboBoxTests.TurnWheel: Boolean;
begin
  Result := False;

  TComboBoxAccess(FCombo).MouseWheel([], -120, Result);
end;

procedure TComboBoxTests.Test_Character_ReadOnly_IsConsumed;
var
  LKey: Word;
  LKeyChar: Char;
begin
  FCombo.ReadOnly := True;
  LKey := 0;
  LKeyChar := 'T';

  TComboBoxAccess(FCombo).KeyDown(LKey, LKeyChar, []);

  Assert.AreEqual(#0, LKeyChar);
  Assert.AreEqual(0, FCombo.ItemIndex);
end;

procedure TComboBoxTests.Test_Code_ReadOnly_CanStillChangeTheValue;
begin
  FCombo.ReadOnly := True;

  FCombo.ItemIndex := 2;

  Assert.AreEqual(2, FCombo.ItemIndex);
end;

procedure TComboBoxTests.Test_DropDown_ReadOnly_DoesNotOpen;
begin
  FCombo.ReadOnly := True;

  FCombo.DropDown;

  Assert.IsFalse(FCombo.DroppedDown);
end;

procedure TComboBoxTests.Test_Key_NotReadOnly_ChangesTheValue;
begin
  PressKey(vkDown, #0);

  Assert.AreEqual(1, FCombo.ItemIndex);
end;

procedure TComboBoxTests.Test_Link_InEditMode_ChangesTheValue;
begin
  FCombo.Observers.AddObserver(TObserverMapping.EditLinkID, TFakeEditLink.Create(True, False));

  Assert.IsTrue(TurnWheel);
  Assert.AreEqual(1, FCombo.ItemIndex);
end;

procedure TComboBoxTests.Test_Link_NotInEditMode_BlocksTheKeys;
begin
  FCombo.Observers.AddObserver(TObserverMapping.EditLinkID, TFakeEditLink.Create(False, False));

  Assert.AreEqual(Word(0), PressKey(vkDown, #0));
  Assert.AreEqual(0, FCombo.ItemIndex);
end;

procedure TComboBoxTests.Test_Link_NotInEditMode_BlocksTheWheel;
begin
  FCombo.Observers.AddObserver(TObserverMapping.EditLinkID, TFakeEditLink.Create(False, False));

  Assert.IsFalse(TurnWheel);
  Assert.AreEqual(0, FCombo.ItemIndex);
end;

procedure TComboBoxTests.Test_Link_ReadOnly_BlocksTheWheel;
begin
  FCombo.Observers.AddObserver(TObserverMapping.EditLinkID, TFakeEditLink.Create(True, True));

  Assert.IsFalse(TurnWheel);
  Assert.AreEqual(0, FCombo.ItemIndex);
end;

procedure TComboBoxTests.Test_NavigationKey_ReadOnly_IsConsumed;
begin
  FCombo.ReadOnly := True;

  Assert.AreEqual(Word(0), PressKey(vkDown, #0));
  Assert.AreEqual(0, FCombo.ItemIndex);
end;

procedure TComboBoxTests.Test_ReadOnly_IsFalseByDefault;
begin
  Assert.IsFalse(FCombo.ReadOnly);
end;

procedure TComboBoxTests.Test_IsValueChangingKey_OnlyCharactersAndNavigation;
begin
  Assert.IsTrue(TComboBoxAccess(FCombo).ChangesValue(0, 'a'));
  Assert.IsTrue(TComboBoxAccess(FCombo).ChangesValue(vkDown, #0));
  Assert.IsTrue(TComboBoxAccess(FCombo).ChangesValue(vkHome, #0));
  Assert.IsFalse(TComboBoxAccess(FCombo).ChangesValue(vkTab, #0));
  Assert.IsFalse(TComboBoxAccess(FCombo).ChangesValue(vkEscape, #0));
  Assert.IsFalse(TComboBoxAccess(FCombo).ChangesValue(vkReturn, #13));
end;

procedure TComboBoxTests.Test_Wheel_ChangesTheValue;
begin
  Assert.IsTrue(TurnWheel);
  Assert.AreEqual(1, FCombo.ItemIndex);
end;

procedure TComboBoxTests.Test_Wheel_ReadOnly_DoesNothingAndIsNotHandled;
begin
  FCombo.ReadOnly := True;

  Assert.IsFalse(TurnWheel);
  Assert.AreEqual(0, FCombo.ItemIndex);
end;

initialization
  TDUnitX.RegisterTestFixture(TComboBoxTests);

end.
