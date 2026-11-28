unit Soft4You.FMX.Controls.Snackbar.View;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YSnackbar - the message of the queue and the view of a snackbar
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.SysUtils,
  System.UITypes,

  FMX.Controls,
  FMX.Objects,
  FMX.Types,

  Soft4You.FMX.Controls.Snackbar.Types,
  Soft4You.FMX.Controls.Toast.Engine,
  Soft4You.FMX.Controls.Toast.Queue;

type
  /// <summary>
  /// A message of the queue of a snackbar: the toast message with a kind and an action.
  /// </summary>
  TS4YSnackbarEntry = class(TS4YToastEntry)
  strict private
    FAction: TProc;
    FActionText: string;
    FKind: TS4YSnackbarKind;
  public
    constructor Create(const AMessage: string; const ADuration: Integer; const AKind: TS4YSnackbarKind;
      const AActionText: string; const AAction: TProc);

    /// <summary>The code that runs when the user presses the action. It can be nil.</summary>
    property Action: TProc read FAction;
    /// <summary>The text of the action button. Empty: no button.</summary>
    property ActionText: string read FActionText;
    /// <summary>What the message says.</summary>
    property Kind: TS4YSnackbarKind read FKind;
  end;

  /// <summary>
  /// The view of a snackbar: an icon and a colored bar for its kind, the message, an action button and a close button, drawn by the style <c>S4YSnackbarStyle</c>.
  /// </summary>
  /// <remarks>
  /// The view is internal: the host of the toasts creates it. The user can drag it sideways to dismiss it: beyond 40 percent of its width it goes away, else it goes back to its place.
  /// The parts of the style are background, accent, icon, message, actionbutton (with actiontext inside), closebutton, and the hidden parts of the kinds: infocolor, successcolor, warningcolor and dangercolor (a rectangle whose fill is the color) and infoicon, successicon, warningicon and dangericon (a path whose data is the icon).
  /// </remarks>
  TS4YSnackbarView = class(TS4YToastView)
  strict private
    FAccent: TRectangle;
    FActionButton: TControl;
    FActionLabel: string;
    FActionText: TText;
    FCloseButton: TControl;
    FCloseButtonVisible: Boolean;
    FCloseIcon: TPath;
    FDragging: Boolean;
    FIcon: TPath;
    FKind: TS4YSnackbarKind;
    FOnAction: TNotifyEvent;
    FOnDismiss: TNotifyEvent;
    FOrigin: Single;
    FPressed: Boolean;
    FPressLeft: Single;
    FSuppressClick: Boolean;

    procedure ActionClick(Sender: TObject);
    procedure ApplyKind;
    procedure ApplyParts;
    procedure CloseClick(Sender: TObject);
    function PartWidth(const APart: TControl): Single;
    procedure SetCloseButtonVisible(const Value: Boolean);
    function TextWidth(const AText: TText; const AString: string): Single;
  protected
    procedure ApplyStyle; override;
    procedure Click; override;
    procedure FreeStyle; override;
    function GetDefaultStyleLookupName: string; override;
    function MinimumHeight: Single; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Single); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single); override;
    function ReservedWidth: Single; override;
  public
    procedure Setup(const AEntry: TS4YToastEntry); override;

    /// <summary>True: the close button of the style is shown.</summary>
    property CloseButtonVisible: Boolean read FCloseButtonVisible write SetCloseButtonVisible;
    /// <summary>What the message says.</summary>
    property Kind: TS4YSnackbarKind read FKind;

    /// <summary>The user pressed the action button.</summary>
    property OnAction: TNotifyEvent read FOnAction write FOnAction;
    /// <summary>The user closed the view: the close button or a swipe.</summary>
    property OnDismiss: TNotifyEvent read FOnDismiss write FOnDismiss;
  end;

implementation

uses
  System.Math,
  System.Types,

  FMX.Ani,
  FMX.Graphics,
  FMX.TextLayout;

{$IF DEFINED(IOS)}
{$R Soft4You.FMX.Controls.Snackbar.ios.res}
{$ELSEIF DEFINED(MACOS)}
{$R Soft4You.FMX.Controls.Snackbar.mac.res}
{$ELSEIF DEFINED(ANDROID)}
{$R Soft4You.FMX.Controls.Snackbar.android.res}
{$ELSEIF DEFINED(MSWINDOWS)}
{$R Soft4You.FMX.Controls.Snackbar.win.res}
{$ENDIF}

const
  C_ACTION_PADDING = 12;
  C_DISMISS_FRACTION = 0.4;
  C_DRAG_THRESHOLD = 8;
  C_MINIMUM_HEIGHT = 48;
  C_SPRING_BACK_SECONDS = 0.15;
  C_STYLE_ACCENT = 'accent';                         // Not localize
  C_STYLE_ACTION_BUTTON = 'actionbutton';            // Not localize
  C_STYLE_ACTION_TEXT = 'actiontext';                // Not localize
  C_STYLE_CLOSE_BUTTON = 'closebutton';              // Not localize
  C_STYLE_CLOSE_ICON = 'closeicon';                  // Not localize
  C_STYLE_ICON = 'icon';                             // Not localize
  C_STYLE_NAME = 'S4YSnackbarStyle';                 // Not localize
  // The icons of the kinds and the cross of the close button, as paths on a 24 x 24 square (Material icons: info, check
  // circle, warning, error and close). A style can give other icons with the hidden parts infoicon, successicon, warningicon
  // and dangericon, and another cross in the part closeicon.
  C_KIND_ICON_PATHS: array[TS4YSnackbarKind] of string = (
    'M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zM13,17h-2v-6h2v6zM13,9h-2L11,7h2v2z',
    'M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zM10,17l-5,-5 1.41,-1.41L10,14.17l7.59,-7.59L19,8l-9,9z',
    'M1,21h22L12,2 1,21zM13,18h-2v-2h2v2zM13,14h-2v-4h2v4z',
    'M12,2C6.48,2 2,6.48 2,12s4.48,10 10,10 10,-4.48 10,-10S17.52,2 12,2zM13,17h-2v-2h2v2zM13,13h-2L11,7h2v6z');
  C_CLOSE_ICON_PATH = 'M19,6.41L17.59,5 12,10.59 6.41,5 5,6.41 10.59,12 5,17.59 6.41,19 12,13.41 17.59,19 19,17.59 13.41,12z';
  C_KIND_COLORS: array[TS4YSnackbarKind] of TAlphaColor = ($FF2196F3, $FF4CAF50, $FFFF9800, $FFF44336);
  C_KIND_COLOR_PARTS: array[TS4YSnackbarKind] of string = ('infocolor', 'successcolor', 'warningcolor', 'dangercolor'); // Not localize
  C_KIND_ICON_PARTS: array[TS4YSnackbarKind] of string = ('infoicon', 'successicon', 'warningicon', 'dangericon');     // Not localize

{ TS4YSnackbarEntry }

constructor TS4YSnackbarEntry.Create(const AMessage: string; const ADuration: Integer; const AKind: TS4YSnackbarKind;
  const AActionText: string; const AAction: TProc);
begin
  inherited Create(AMessage, ADuration);

  FAction := AAction;
  FActionText := AActionText;
  FKind := AKind;
end;

{ TS4YSnackbarView }

procedure TS4YSnackbarView.ActionClick(Sender: TObject);
begin
  if Assigned(FOnAction) then
  begin
    FOnAction(Self);
  end;
end;

procedure TS4YSnackbarView.ApplyKind;
var
  LColor: TAlphaColor;
  LColorPart: TRectangle;
  LIconPart: TPath;
begin
  LColorPart := nil;
  LIconPart := nil;
  FindStyleResource<TRectangle>(C_KIND_COLOR_PARTS[FKind], LColorPart);
  FindStyleResource<TPath>(C_KIND_ICON_PARTS[FKind], LIconPart);

  if LColorPart <> nil then
  begin
    LColor := LColorPart.Fill.Color;
  end
  else
  begin
    LColor := C_KIND_COLORS[FKind];
  end;

  if FAccent <> nil then
  begin
    FAccent.Fill.Color := LColor;
  end;

  if FIcon <> nil then
  begin
    // The icon of the style when it has one for the kind, else the one of the unit
    if (LIconPart <> nil) and (LIconPart.Data.Count > 0) then
    begin
      FIcon.Data.Assign(LIconPart.Data);
    end
    else
    begin
      FIcon.Data.Data := C_KIND_ICON_PATHS[FKind];
    end;

    FIcon.Fill.Color := LColor;
  end;

  if FActionText <> nil then
  begin
    FActionText.TextSettings.FontColor := LColor;
  end;
end;

procedure TS4YSnackbarView.ApplyParts;
begin
  if FActionButton <> nil then
  begin
    FActionButton.Visible := FActionLabel <> '';

    if FActionButton.Visible and (FActionText <> nil) then
    begin
      FActionText.Text := FActionLabel;
      FActionButton.Width := TextWidth(FActionText, FActionLabel) + 2 * C_ACTION_PADDING;
    end;
  end;

  if FCloseButton <> nil then
  begin
    FCloseButton.Visible := FCloseButtonVisible;
  end;

  if (FCloseIcon <> nil) and (FCloseIcon.Data.Count = 0) then
  begin
    FCloseIcon.Data.Data := C_CLOSE_ICON_PATH;
  end;
end;

procedure TS4YSnackbarView.ApplyStyle;
begin
  inherited;

  FindStyleResource<TRectangle>(C_STYLE_ACCENT, FAccent);
  FindStyleResource<TPath>(C_STYLE_ICON, FIcon);
  FindStyleResource<TControl>(C_STYLE_ACTION_BUTTON, FActionButton);
  FindStyleResource<TText>(C_STYLE_ACTION_TEXT, FActionText);
  FindStyleResource<TControl>(C_STYLE_CLOSE_BUTTON, FCloseButton);
  FindStyleResource<TPath>(C_STYLE_CLOSE_ICON, FCloseIcon);

  if FActionButton <> nil then
  begin
    FActionButton.HitTest := True;
    FActionButton.OnClick := ActionClick;
  end;

  if FCloseButton <> nil then
  begin
    FCloseButton.HitTest := True;
    FCloseButton.OnClick := CloseClick;
  end;

  ApplyKind;
  ApplyParts;
end;

procedure TS4YSnackbarView.Click;
begin
  // The click that ends a swipe is not a tap
  if not FSuppressClick then
  begin
    inherited;
  end;
end;

procedure TS4YSnackbarView.CloseClick(Sender: TObject);
begin
  if Assigned(FOnDismiss) then
  begin
    FOnDismiss(Self);
  end;
end;

procedure TS4YSnackbarView.FreeStyle;
begin
  FAccent := nil;
  FActionButton := nil;
  FActionText := nil;
  FCloseButton := nil;
  FCloseIcon := nil;
  FIcon := nil;

  inherited;
end;

function TS4YSnackbarView.GetDefaultStyleLookupName: string;
begin
  Result := C_STYLE_NAME;
end;

function TS4YSnackbarView.MinimumHeight: Single;
begin
  Result := C_MINIMUM_HEIGHT;
end;

procedure TS4YSnackbarView.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  inherited;

  if Button = TMouseButton.mbLeft then
  begin
    FPressed := True;
    FDragging := False;
    FOrigin := Position.X;
    // The pointer in the coordinates of the parent: it does not change when the view moves under it
    FPressLeft := Position.X + X;
  end;
end;

procedure TS4YSnackbarView.MouseMove(Shift: TShiftState; X, Y: Single);
var
  LDelta: Single;
begin
  inherited;

  if not FPressed then
  begin
    Exit;
  end;

  LDelta := Position.X + X - FPressLeft;

  if not FDragging and (Abs(LDelta) > C_DRAG_THRESHOLD) then
  begin
    FDragging := True;
    HoldLeft := True;
    Capture;
  end;

  if FDragging then
  begin
    Position.X := FOrigin + LDelta;
    Opacity := Max(0, 1 - Abs(LDelta) / Max(Width, 1));
  end;
end;

procedure TS4YSnackbarView.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Single);
var
  LDismiss: Boolean;
begin
  FSuppressClick := FDragging;
  try
    inherited;
  finally
    FSuppressClick := False;
  end;

  if FDragging then
  begin
    FDragging := False;
    ReleaseCapture;
    LDismiss := Abs(Position.X - FOrigin) > Width * C_DISMISS_FRACTION;

    if LDismiss then
    begin
      // The host fades the view out from where it is
      if Assigned(FOnDismiss) then
      begin
        FOnDismiss(Self);
      end;
    end
    else
    begin
      TAnimator.AnimateFloat(Self, 'Position.X', FOrigin, C_SPRING_BACK_SECONDS);
      TAnimator.AnimateFloat(Self, 'Opacity', 1, C_SPRING_BACK_SECONDS);
      HoldLeft := False;
    end;
  end;

  FPressed := False;
end;

function TS4YSnackbarView.PartWidth(const APart: TControl): Single;
begin
  if (APart <> nil) and APart.Visible then
  begin
    Result := APart.Width + APart.Margins.Left + APart.Margins.Right;
  end
  else
  begin
    Result := 0;
  end;
end;

function TS4YSnackbarView.ReservedWidth: Single;
begin
  Result := inherited + PartWidth(FAccent) + PartWidth(FIcon) + PartWidth(FCloseButton) + PartWidth(FActionButton);
end;

procedure TS4YSnackbarView.SetCloseButtonVisible(const Value: Boolean);
begin
  FCloseButtonVisible := Value;

  if FCloseButton <> nil then
  begin
    FCloseButton.Visible := Value;
  end;
end;

procedure TS4YSnackbarView.Setup(const AEntry: TS4YToastEntry);
begin
  inherited;

  if AEntry is TS4YSnackbarEntry then
  begin
    FActionLabel := TS4YSnackbarEntry(AEntry).ActionText;
    FKind := TS4YSnackbarEntry(AEntry).Kind;
  end;
end;

function TS4YSnackbarView.TextWidth(const AText: TText; const AString: string): Single;
var
  LLayout: TTextLayout;
begin
  // The width that the text takes in one line with the font of the style
  LLayout := TTextLayoutManager.DefaultTextLayout.Create;
  try
    LLayout.BeginUpdate;
    try
      LLayout.Text := AString;
      LLayout.Font.Assign(AText.Font);
      LLayout.WordWrap := False;
      LLayout.MaxSize := TPointF.Create(10000, 10000);
    finally
      LLayout.EndUpdate;
    end;

    Result := Ceil(LLayout.TextWidth);
  finally
    LLayout.Free;
  end;
end;

end.
