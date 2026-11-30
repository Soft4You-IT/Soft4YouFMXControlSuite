unit Soft4You.FMX.Controls.Tooltip.Native;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  What the tooltip takes from the platform: its delay, and turning off the native tooltip
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

/// <summary>True while the user presses Esc. Only Windows knows it: elsewhere it is always False.</summary>
function IsEscapePressed: Boolean;

/// <summary>True while the user presses a mouse button or Esc, which hides the tooltip. Only Windows knows it: elsewhere it is always False.</summary>
function IsHideRequested: Boolean;

/// <summary>Turns off the native tooltip of the platform, which would show beside the one of the suite. It is turned on again by the platform when the mouse enters the next control with a hint, so it is called at each hint. Only Windows is known: elsewhere it does nothing.</summary>
procedure SuppressNativeHint;

/// <summary>The milliseconds that the platform waits before showing a tooltip: on Windows the double click time, elsewhere 500.</summary>
function SystemShowDelay: Integer;

implementation

{$IF DEFINED(MSWINDOWS)}
uses
  System.SysUtils,

  Winapi.CommCtrl,
  Winapi.Windows;

const
  C_NATIVE_HINT_CLASS = 'tooltips_class32';          // Not localize
  C_KEY_DOWN = $8000;

function TurnOffNativeHint(AWindow: HWND; ALParam: LPARAM): BOOL; stdcall;
var
  LClassName: array[0..63] of Char;
begin
  GetClassName(AWindow, LClassName, Length(LClassName));

  if string(LClassName) = C_NATIVE_HINT_CLASS then
  begin
    SendMessage(AWindow, TTM_ACTIVATE, 0, 0);
  end;

  Result := True;
end;

function IsEscapePressed: Boolean;
begin
  Result := (GetAsyncKeyState(VK_ESCAPE) and C_KEY_DOWN) <> 0;
end;

function IsHideRequested: Boolean;
begin
  Result := ((GetAsyncKeyState(VK_LBUTTON) and C_KEY_DOWN) <> 0) or ((GetAsyncKeyState(VK_RBUTTON) and C_KEY_DOWN) <> 0) or
    ((GetAsyncKeyState(VK_ESCAPE) and C_KEY_DOWN) <> 0);
end;

procedure SuppressNativeHint;
begin
  // The tooltip windows of the thread that shows the forms
  EnumThreadWindows(GetCurrentThreadId, @TurnOffNativeHint, 0);
end;

function SystemShowDelay: Integer;
begin
  Result := GetDoubleClickTime;
end;
{$ELSE}
const
  C_DEFAULT_SHOW_DELAY = 500;

function IsEscapePressed: Boolean;
begin
  Result := False;
end;

function IsHideRequested: Boolean;
begin
  Result := False;
end;

procedure SuppressNativeHint;
begin
end;

function SystemShowDelay: Integer;
begin
  Result := C_DEFAULT_SHOW_DELAY;
end;
{$ENDIF}

end.
