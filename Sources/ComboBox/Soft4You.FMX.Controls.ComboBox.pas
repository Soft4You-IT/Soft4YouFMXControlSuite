unit Soft4You.FMX.Controls.ComboBox;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YComboBox - a TComboBox that can be read only, also through its binding
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.UITypes,
  FMX.ListBox;

type
  /// <summary>
  /// A <c>TComboBox</c> that can be made read only, and that respects the edit state of its binding.
  /// </summary>
  /// <remarks>
  /// The RTL <c>TComboBox</c> has no <c>ReadOnly</c> property and, depending on the Delphi version, does not check the
  /// bound link before changing the value: the mouse wheel (before Delphi 13.1), the click that opens the drop down and
  /// the choice inside it change the value, and through the binding the model, even when the view is not in edit mode.
  /// This control blocks every action of the user that would change the value (the mouse wheel, the drop down, the
  /// typing and the navigation keys) when <c>ReadOnly</c> is True and when it is bound to a link that does not allow
  /// editing. The value can still be changed by code and by the binding itself (<c>ItemIndex</c>).
  /// The default style is <c>S4YComboBoxstyle</c> and, when the style book has none, FMX uses the one of the <c>TComboBox</c>.
  /// </remarks>
  TS4YComboBox = class(TComboBox)
  strict private
    FReadOnly: Boolean;

    procedure SetReadOnly(const Value: Boolean);
  protected
    /// <summary>True if the user can change the value now: not read only, and not bound to a link that refuses the edit. At design time it is always True.</summary>
    function CanChangeValue: Boolean; virtual;

    /// <summary>True for the keys that would change the value: the characters and the navigation keys.</summary>
    function IsValueChangingKey(const AKey: Word; const AKeyChar: WideChar): Boolean; virtual;

    procedure KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState); override;
    procedure MouseWheel(Shift: TShiftState; WheelDelta: Integer; var Handled: Boolean); override;
  public
    /// <summary>Opens the drop down when the user can change the value; an open drop down can always be closed.</summary>
    procedure DropDown; override;
  published
    /// <summary>When True the user cannot change the value: the mouse wheel, the drop down and the keys do nothing. Setting it to True closes an open drop down. The default is False.</summary>
    property ReadOnly: Boolean read FReadOnly write SetReadOnly default False;
  end;

implementation

uses
  FMX.Types;

{ TS4YComboBox }

function TS4YComboBox.CanChangeValue: Boolean;
begin
  if csDesigning in ComponentState then
  begin
    Result := True;
  end
  else
  begin
    Result := not FReadOnly;

    // The link of a view that is not in edit mode refuses the edit: the same check that the RTL does for the keys and,
    // from Delphi 13.1, for the mouse wheel
    if Result and Observers.IsObserving(TObserverMapping.EditLinkID) then
    begin
      Result := not TLinkObservers.EditLinkIsReadOnly(Observers) and TLinkObservers.EditLinkEdit(Observers);
    end;
  end;
end;

procedure TS4YComboBox.DropDown;
begin
  // An open drop down can always be closed
  if DroppedDown or CanChangeValue then
  begin
    inherited;
  end;
end;

function TS4YComboBox.IsValueChangingKey(const AKey: Word; const AKeyChar: WideChar): Boolean;
begin
  Result := (AKeyChar > ' ') or (AKey in [vkHome, vkEnd, vkUp, vkDown, vkLeft, vkRight, vkPrior, vkNext]);
end;

procedure TS4YComboBox.KeyDown(var Key: Word; var KeyChar: System.WideChar; Shift: TShiftState);
begin
  if IsValueChangingKey(Key, KeyChar) and not CanChangeValue then
  begin
    Key := 0;
    KeyChar := #0;
  end
  else
  begin
    inherited;
  end;
end;

procedure TS4YComboBox.MouseWheel(Shift: TShiftState; WheelDelta: Integer; var Handled: Boolean);
begin
  if CanChangeValue then
  begin
    inherited;
  end
  else
  begin
    // Not handled: the wheel goes to the parent, which scrolls
    Handled := False;
  end;
end;

procedure TS4YComboBox.SetReadOnly(const Value: Boolean);
begin
  if FReadOnly = Value then
  begin
    Exit;
  end;

  FReadOnly := Value;

  // DropDown closes the drop down that is open
  if FReadOnly and DroppedDown then
  begin
    DropDown;
  end;
end;

initialization
  RegisterFMXClasses([TS4YComboBox]);

end.
