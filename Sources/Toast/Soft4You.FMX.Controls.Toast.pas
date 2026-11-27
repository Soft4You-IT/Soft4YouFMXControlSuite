unit Soft4You.FMX.Controls.Toast;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YToast - short messages that appear over the form and go away by themselves
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,

  FMX.Forms,

  Soft4You.FMX.Controls.Toast.Engine,
  Soft4You.FMX.Controls.Toast.Types;

type
  /// <summary>
  /// The event of a toast that has gone.
  /// </summary>
  TS4YToastCloseEvent = procedure(Sender: TObject; const AMessage: string) of object;

  /// <summary>
  /// Short text messages that appear over the form, stay for a few seconds and go away by themselves, for example "Saved".
  /// </summary>
  /// <remarks>
  /// The component is not visual. <c>Show</c> puts a message over the form that owns the component (or the active form, or the main form). The messages that arrive together are stacked, up to <c>MaxVisible</c>: the others wait for a place. A message has at most three lines. A tap or a click on a toast closes it, and on a desktop the time does not run while the mouse is over it.
  /// The toast is drawn by the form, so it is not seen when the application is in the background and it is under the native dialogs of the system. The default style is <c>S4YToastStyle</c>, with the parts background and message.
  /// </remarks>
  TS4YToast = class(TComponent)
  public const
    C_DEFAULT_ANIMATION_DURATION = 200;
    C_DEFAULT_DURATION = 3000;
    C_DEFAULT_MARGIN = 16;
    C_DEFAULT_SPACING = 8;
    C_NOTIFIER_NAME = 'S4YToastNotifier';
  strict private
    FAnimationDuration: Integer;
    FDuration: Integer;
    FHost: TS4YToastHost;
    FMargin: Single;
    FMaxVisible: Integer;
    FOnClose: TS4YToastCloseEvent;
    FPauseOnHover: Boolean;
    FPosition: TS4YToastPosition;
    FSpacing: Single;
    FUseNativeOnAndroid: Boolean;
    FWidth: Single;

    procedure HostClosed(const AMessage: string);
    function ResolveForm: TCommonCustomForm;
    procedure ShowNative(const AMessage: string; const ADuration: Integer);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    /// <summary>Shows a message over the active form (or the main form) with the default settings, without the need of a component on the form. It uses a component that it creates on the form the first time.</summary>
    class procedure Notify(const AMessage: string; const ADuration: Integer = -1);

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    /// <summary>Closes the visible toasts and forgets the ones that wait.</summary>
    procedure CloseAll;
    /// <summary>Shows a message. The duration is in milliseconds: -1 uses <c>Duration</c>, 0 keeps the toast until it is tapped or <c>CloseAll</c> is called. It does nothing at design time.</summary>
    procedure Show(const AMessage: string; const ADuration: Integer = -1);
  published
    /// <summary>The milliseconds of the animations of a toast (it fades in and out, and the others move when it goes). Zero: no animation.</summary>
    property AnimationDuration: Integer read FAnimationDuration write FAnimationDuration default C_DEFAULT_ANIMATION_DURATION;
    /// <summary>The milliseconds that a toast stays visible. Zero or less: until it is tapped.</summary>
    property Duration: Integer read FDuration write FDuration default C_DEFAULT_DURATION;
    /// <summary>The space between the toasts and the edges of the form.</summary>
    property Margin: Single read FMargin write FMargin;
    /// <summary>How many toasts are visible together at most. Zero: 3 on a desktop and 1 on a phone.</summary>
    property MaxVisible: Integer read FMaxVisible write FMaxVisible default 0;
    /// <summary>True: on a desktop the time of a toast does not run while the mouse is over it.</summary>
    property PauseOnHover: Boolean read FPauseOnHover write FPauseOnHover default True;
    /// <summary>Where the toasts appear on the form.</summary>
    property Position: TS4YToastPosition read FPosition write FPosition default tpAuto;
    /// <summary>The space between two toasts.</summary>
    property Spacing: Single read FSpacing write FSpacing;
    /// <summary>True: on Android <c>Show</c> uses the toast of the system (a text for 2 or 3.5 seconds, drawn by Android) instead of the one of the form. It is seen when the application is in the background and over the native dialogs, and the screen readers read it, but it has no position, stack, queue, width, animation or tap, and <c>OnClose</c> is not fired. On the other platforms it does nothing.</summary>
    property UseNativeOnAndroid: Boolean read FUseNativeOnAndroid write FUseNativeOnAndroid default False;
    /// <summary>The width of a toast. Zero: 360 on a desktop and the width of the form on a phone, without the margins.</summary>
    property Width: Single read FWidth write FWidth;

    /// <summary>A toast has gone: it expired, it was tapped or it was closed.</summary>
    property OnClose: TS4YToastCloseEvent read FOnClose write FOnClose;
  end;

implementation

uses
  {$IF DEFINED(ANDROID)}
  Androidapi.Helpers,
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.JavaTypes,
  Androidapi.JNI.Widget,
  FMX.Helpers.Android,
  {$ENDIF}
  System.SysUtils;

const
  C_AUTO_MAX_VISIBLE_DESKTOP = 3;
  C_AUTO_MAX_VISIBLE_MOBILE = 1;
  C_NATIVE_SHORT_LIMIT = 2500;

{ TS4YToast }

constructor TS4YToast.Create(AOwner: TComponent);
begin
  inherited;

  FAnimationDuration := C_DEFAULT_ANIMATION_DURATION;
  FDuration := C_DEFAULT_DURATION;
  FMargin := C_DEFAULT_MARGIN;
  FPauseOnHover := True;
  FPosition := tpAuto;
  FSpacing := C_DEFAULT_SPACING;
end;

destructor TS4YToast.Destroy;
begin
  if FHost <> nil then
  begin
    FHost.OnClosed := nil;
    FHost.RemoveFreeNotification(Self);
  end;

  inherited;
end;

procedure TS4YToast.CloseAll;
begin
  if FHost <> nil then
  begin
    FHost.CloseAll;
  end;
end;

procedure TS4YToast.HostClosed(const AMessage: string);
begin
  if Assigned(FOnClose) then
  begin
    FOnClose(Self, AMessage);
  end;
end;

class procedure TS4YToast.Notify(const AMessage: string; const ADuration: Integer);
var
  LForm: TCommonCustomForm;
  LNotifier: TComponent;
begin
  LForm := Screen.ActiveForm;

  if LForm = nil then
  begin
    LForm := Application.MainForm;
  end;

  if LForm = nil then
  begin
    Exit;
  end;

  // One component for the form, kept until the form goes
  LNotifier := LForm.FindComponent(C_NOTIFIER_NAME);

  if not (LNotifier is TS4YToast) then
  begin
    LNotifier := TS4YToast.Create(LForm);
    LNotifier.Name := C_NOTIFIER_NAME;
  end;

  TS4YToast(LNotifier).Show(AMessage, ADuration);
end;

procedure TS4YToast.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited;

  // The host goes with its form
  if (Operation = opRemove) and (AComponent = FHost) then
  begin
    FHost := nil;
  end;
end;

function TS4YToast.ResolveForm: TCommonCustomForm;
begin
  Result := nil;

  if Owner is TCommonCustomForm then
  begin
    Result := TCommonCustomForm(Owner);
  end;

  if (Result = nil) and (Screen <> nil) then
  begin
    Result := Screen.ActiveForm;
  end;

  if Result = nil then
  begin
    Result := Application.MainForm;
  end;
end;

procedure TS4YToast.Show(const AMessage: string; const ADuration: Integer);
var
  LDuration: Integer;
  LForm: TCommonCustomForm;
begin
  if csDesigning in ComponentState then
  begin
    Exit;
  end;

  if ADuration < 0 then
  begin
    LDuration := FDuration;
  end
  else
  begin
    LDuration := ADuration;
  end;

  {$IF DEFINED(ANDROID)}
  if FUseNativeOnAndroid then
  begin
    ShowNative(AMessage, LDuration);
    Exit;
  end;
  {$ENDIF}

  LForm := ResolveForm;

  if LForm = nil then
  begin
    Exit;
  end;

  // The host is tied to a form: with another form the old one goes
  if (FHost <> nil) and (FHost.Form <> LForm) then
  begin
    FHost.OnClosed := nil;
    FHost.RemoveFreeNotification(Self);
    FHost.Free;
    FHost := nil;
  end;

  if FHost = nil then
  begin
    FHost := TS4YToastHost.Create(LForm);
    FHost.FreeNotification(Self);
    FHost.OnClosed := HostClosed;
  end;

  FHost.AnimationDuration := FAnimationDuration;
  FHost.Margin := FMargin;
  FHost.PauseOnHover := FPauseOnHover;
  FHost.Position := FPosition;
  FHost.Spacing := FSpacing;
  FHost.Width := FWidth;

  if FMaxVisible > 0 then
  begin
    FHost.MaxVisible := FMaxVisible;
  end
  else
  begin
    {$IF DEFINED(IOS) OR DEFINED(ANDROID)}
    FHost.MaxVisible := C_AUTO_MAX_VISIBLE_MOBILE;
    {$ELSE}
    FHost.MaxVisible := C_AUTO_MAX_VISIBLE_DESKTOP;
    {$ENDIF}
  end;

  FHost.Show(AMessage, LDuration);
end;

procedure TS4YToast.ShowNative(const AMessage: string; const ADuration: Integer);
{$IF DEFINED(ANDROID)}
var
  LLength: Integer;
  LMessage: string;
begin
  // The toast of Android lasts 2 or 3.5 seconds: the long one when the duration is longer than 2.5 seconds or has no end
  LMessage := AMessage;

  if (ADuration <= 0) or (ADuration > C_NATIVE_SHORT_LIMIT) then
  begin
    LLength := TJToast.JavaClass.LENGTH_LONG;
  end
  else
  begin
    LLength := TJToast.JavaClass.LENGTH_SHORT;
  end;

  // The toast is made in the thread of the interface
  CallInUIThread(
    procedure
    begin
      TJToast.JavaClass.makeText(TAndroidHelper.Context, StrToJCharSequence(LMessage), LLength).show;
    end);
end;
{$ELSE}
begin
  // Only Android has a toast of the system
end;
{$ENDIF}

end.
