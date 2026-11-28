unit Soft4You.FMX.Controls.Snackbar;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YSnackbar - messages over the form with a kind, an icon and an action
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.SysUtils,

  Soft4You.FMX.Controls.Snackbar.Types,
  Soft4You.FMX.Controls.Toast.Engine,
  Soft4You.FMX.Controls.Toast.Queue,
  Soft4You.FMX.Controls.Toast.Types;

type
  /// <summary>
  /// The event of a snackbar whose action has been pressed.
  /// </summary>
  TS4YSnackbarActionEvent = procedure(Sender: TObject; const AId: Integer) of object;

  /// <summary>
  /// The event of a snackbar that has gone, with the reason.
  /// </summary>
  TS4YSnackbarCloseEvent = procedure(Sender: TObject; const AId: Integer; const AReason: TS4YToastCloseReason) of object;

  /// <summary>
  /// Messages that appear over the form, with a kind (information, success, warning, danger) that gives an icon and a color, and an optional action such as "Undo".
  /// </summary>
  /// <remarks>
  /// The component is not visual. <c>Show</c> puts a message over the form that owns the component (or the active form, or the main form) and returns a number that identifies it: <c>Close</c> closes it, also when it still waits for a place. The messages that arrive together are stacked, up to <c>MaxVisible</c>, as in <c>TS4YToast</c>.
  /// A snackbar has an icon and a colored bar for its kind, the message (at most three lines), the button of the action when there is one, and a close button (on a desktop). A tap or a click on the message closes it; on a phone it can also be dragged sideways. On a desktop the time does not run while the mouse is over it. On Android the message is announced to TalkBack.
  /// The snackbar is drawn by the form, so it is not seen when the application is in the background and it is under the native dialogs of the system. The default style is <c>S4YSnackbarStyle</c>.
  /// </remarks>
  TS4YSnackbar = class(TS4YCustomToast)
  public const
    C_DEFAULT_DURATION = 4000;
    C_NOTIFIER_NAME = 'S4YSnackbarNotifier';
  strict private
    FCloseButton: TS4YSnackbarCloseButton;
    FOnAction: TS4YSnackbarActionEvent;
    FOnClose: TS4YSnackbarCloseEvent;

    procedure HostViewCreated(const AView: TS4YToastView);
    procedure ViewAction(Sender: TObject);
    procedure ViewDismiss(Sender: TObject);
  protected
    procedure HostClosed(const AEntry: TS4YToastEntry; const AReason: TS4YToastCloseReason); override;
    procedure HostCreated(const AHost: TS4YToastHost); override;
  public
    /// <summary>Shows a message over the active form (or the main form) with the default settings, without the need of a component on the form. It uses a component that it creates on the form the first time. Returns the id of the message.</summary>
    class function Notify(const AMessage: string; const AKind: TS4YSnackbarKind = sbkInformation;
      const ADuration: Integer = -1; const AActionText: string = ''; const AAction: TProc = nil): Integer;

    constructor Create(AOwner: TComponent); override;

    /// <summary>Closes the message with the id: a visible one with its animation, one that waits at once. <c>OnClose</c> tells the reason tcrCommand. It does nothing for an id that is not in the queue, also one that has already gone.</summary>
    procedure Close(const AId: Integer);
    /// <summary>
    /// Shows a message and returns its id, or 0 when nothing is shown (at design time or without a form).
    /// The duration is in milliseconds: -1 uses <c>Duration</c>, 0 keeps the message until it is closed.
    /// When AActionText is not empty the message has an action button with that text: pressing it runs AAction (if it is not nil), fires <c>OnAction</c> and closes the message.
    /// </summary>
    function Show(const AMessage: string; const AKind: TS4YSnackbarKind = sbkInformation; const ADuration: Integer = -1;
      const AActionText: string = ''; const AAction: TProc = nil): Integer;
  published
    /// <summary>The milliseconds of the animations of a message (it fades in and out, and the others move when it goes). Zero: no animation.</summary>
    property AnimationDuration: Integer read FAnimationDuration write FAnimationDuration default TS4YCustomToast.C_DEFAULT_ANIMATION_DURATION;
    /// <summary>Whether the message has a close button. Automatic: on a desktop, not on a phone.</summary>
    property CloseButton: TS4YSnackbarCloseButton read FCloseButton write FCloseButton default sbcAuto;
    /// <summary>The milliseconds that a message stays visible. Zero or less: until it is closed.</summary>
    property Duration: Integer read FDuration write FDuration default C_DEFAULT_DURATION;
    /// <summary>The space between the messages and the edges of the form.</summary>
    property Margin: Single read FMargin write FMargin;
    /// <summary>How many messages are visible together at most. Zero: 3 on a desktop and 1 on a phone.</summary>
    property MaxVisible: Integer read FMaxVisible write FMaxVisible default 0;
    /// <summary>True: on a desktop the time of a message does not run while the mouse is over it.</summary>
    property PauseOnHover: Boolean read FPauseOnHover write FPauseOnHover default True;
    /// <summary>Where the messages appear on the form.</summary>
    property Position: TS4YToastPosition read FPosition write FPosition default tpAuto;
    /// <summary>The space between two messages.</summary>
    property Spacing: Single read FSpacing write FSpacing;
    /// <summary>The width of a message. Zero: 360 on a desktop and the width of the form on a phone, without the margins.</summary>
    property Width: Single read FWidth write FWidth;

    /// <summary>The user pressed the action of a message, after the code of the action ran. The message is closed afterwards.</summary>
    property OnAction: TS4YSnackbarActionEvent read FOnAction write FOnAction;
    /// <summary>A message has gone: it expired, the user closed it or pressed its action, or the code closed it. Tells its id and why.</summary>
    property OnClose: TS4YSnackbarCloseEvent read FOnClose write FOnClose;
  end;

implementation

uses
  {$IF DEFINED(ANDROID)}
  Androidapi.Helpers,
  Androidapi.JNI.App,
  Androidapi.JNI.GraphicsContentViewText,
  Androidapi.JNI.JavaTypes,
  FMX.Helpers.Android,
  {$ENDIF}
  FMX.Forms,

  Soft4You.FMX.Controls.Snackbar.View;

{$IF DEFINED(ANDROID)}
procedure AnnounceMessage(const AMessage: string);
var
  LMessage: string;
begin
  // The screen reader (TalkBack) reads the message: the view of the form is not announced by itself
  LMessage := AMessage;
  CallInUIThread(
    procedure
    begin
      TAndroidHelper.Activity.getWindow.getDecorView.announceForAccessibility(StrToJCharSequence(LMessage));
    end);
end;
{$ENDIF}

{ TS4YSnackbar }

constructor TS4YSnackbar.Create(AOwner: TComponent);
begin
  inherited;

  FDuration := C_DEFAULT_DURATION;
end;

procedure TS4YSnackbar.Close(const AId: Integer);
begin
  if Host <> nil then
  begin
    Host.Close(AId);
  end;
end;

procedure TS4YSnackbar.HostClosed(const AEntry: TS4YToastEntry; const AReason: TS4YToastCloseReason);
begin
  if Assigned(FOnClose) then
  begin
    FOnClose(Self, AEntry.Id, AReason);
  end;
end;

procedure TS4YSnackbar.HostCreated(const AHost: TS4YToastHost);
begin
  AHost.ViewClass := TS4YSnackbarView;
  AHost.OnViewCreated := HostViewCreated;
end;

procedure TS4YSnackbar.HostViewCreated(const AView: TS4YToastView);
var
  LView: TS4YSnackbarView;
begin
  LView := TS4YSnackbarView(AView);
  LView.OnAction := ViewAction;
  LView.OnDismiss := ViewDismiss;

  case FCloseButton of
    sbcShow:
      LView.CloseButtonVisible := True;
    sbcHide:
      LView.CloseButtonVisible := False;
  else
    {$IF DEFINED(IOS) OR DEFINED(ANDROID)}
    LView.CloseButtonVisible := False;
    {$ELSE}
    LView.CloseButtonVisible := True;
    {$ENDIF}
  end;

  {$IF DEFINED(ANDROID)}
  AnnounceMessage(AView.Entry.Message);
  {$ENDIF}
end;

class function TS4YSnackbar.Notify(const AMessage: string; const AKind: TS4YSnackbarKind; const ADuration: Integer;
  const AActionText: string; const AAction: TProc): Integer;
var
  LForm: TCommonCustomForm;
  LNotifier: TComponent;
begin
  Result := 0;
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

  if not (LNotifier is TS4YSnackbar) then
  begin
    LNotifier := TS4YSnackbar.Create(LForm);
    LNotifier.Name := C_NOTIFIER_NAME;
  end;

  Result := TS4YSnackbar(LNotifier).Show(AMessage, AKind, ADuration, AActionText, AAction);
end;

function TS4YSnackbar.Show(const AMessage: string; const AKind: TS4YSnackbarKind; const ADuration: Integer;
  const AActionText: string; const AAction: TProc): Integer;
var
  LHost: TS4YToastHost;
begin
  Result := 0;
  LHost := GetHost;

  if LHost <> nil then
  begin
    Result := LHost.Show(TS4YSnackbarEntry.Create(AMessage, ResolveDuration(ADuration), AKind, AActionText, AAction));
  end;
end;

procedure TS4YSnackbar.ViewAction(Sender: TObject);
var
  LEntry: TS4YSnackbarEntry;
begin
  LEntry := TS4YSnackbarEntry(TS4YToastView(Sender).Entry);

  if (LEntry = nil) or LEntry.Closing then
  begin
    Exit;
  end;

  if Assigned(LEntry.Action) then
  begin
    LEntry.Action();
  end;

  if Assigned(FOnAction) then
  begin
    FOnAction(Self, LEntry.Id);
  end;

  Host.CloseEntry(LEntry, tcrAction);
end;

procedure TS4YSnackbar.ViewDismiss(Sender: TObject);
var
  LEntry: TS4YToastEntry;
begin
  LEntry := TS4YToastView(Sender).Entry;

  if LEntry <> nil then
  begin
    Host.CloseEntry(LEntry, tcrDismissed);
  end;
end;

end.
