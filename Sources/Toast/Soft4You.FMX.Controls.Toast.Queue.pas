unit Soft4You.FMX.Controls.Toast.Queue;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YToast - queue of the messages, without the user interface
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Generics.Collections,

  Soft4You.FMX.Controls.Toast.Types;

type
  /// <summary>
  /// A message of the queue of the toasts. A class can derive from it to carry more data (the kind and the action of a snackbar).
  /// </summary>
  TS4YToastEntry = class
  private
    FClosing: Boolean;
    FCloseReason: TS4YToastCloseReason;
    FData: TObject;
    FDuration: Integer;
    FId: Integer;
    FMessage: string;
    FPaused: Boolean;
    FRemaining: Integer;
  public
    constructor Create(const AMessage: string; const ADuration: Integer);

    /// <summary>True when the toast is going away (its animation is running): the queue does not expire it again.</summary>
    property Closing: Boolean read FClosing write FClosing;
    /// <summary>Why the message goes away. The queue sets tcrTimeout when the time is over; whoever closes it sets the other reasons.</summary>
    property CloseReason: TS4YToastCloseReason read FCloseReason write FCloseReason;
    /// <summary>An object of the user interface tied to the message (the view of the toast). The queue does not own it.</summary>
    property Data: TObject read FData write FData;
    /// <summary>How many milliseconds the message stays visible. Zero or less: until it is closed.</summary>
    property Duration: Integer read FDuration;
    /// <summary>The number that identifies the message, from 1, unique in the application: every message takes the next one, also when it waits.</summary>
    property Id: Integer read FId;
    /// <summary>The text of the message.</summary>
    property Message: string read FMessage;
    /// <summary>True when the time does not run (the mouse is over the toast).</summary>
    property Paused: Boolean read FPaused write FPaused;
    /// <summary>The milliseconds left before the message expires.</summary>
    property Remaining: Integer read FRemaining;
  end;

  /// <summary>
  /// The event of the queue that tells about a message.
  /// </summary>
  TS4YToastEntryEvent = procedure(const AEntry: TS4YToastEntry) of object;

  /// <summary>
  /// The queue of the messages of a toast: the first <c>MaxVisible</c> are visible, the others wait for a place. It keeps the time of the visible ones.
  /// </summary>
  /// <remarks>
  /// The queue has no user interface: whoever uses it shows the messages when it tells (<c>OnShow</c>), calls <c>Advance</c> as the time goes, closes the messages that expire (<c>OnExpire</c>) and calls <c>Remove</c> when a message has gone, which gives its place to the next one.
  /// </remarks>
  TS4YToastQueue = class
  strict private
    FMaxVisible: Integer;
    FOnExpire: TS4YToastEntryEvent;
    FOnShow: TS4YToastEntryEvent;
    FPending: TObjectList<TS4YToastEntry>;
    FVisible: TObjectList<TS4YToastEntry>;

    function GetPendingCount: Integer;
    function GetVisible(Index: Integer): TS4YToastEntry;
    function GetVisibleCount: Integer;
    procedure SetMaxVisible(const Value: Integer);
    procedure ShowPending;
  public
    constructor Create;
    destructor Destroy; override;

    /// <summary>Adds a message: it becomes visible when there is a place, else it waits. Returns the entry, which is valid until it is removed.</summary>
    function Add(const AMessage: string; const ADuration: Integer): TS4YToastEntry; overload;
    /// <summary>Adds an entry that the caller has made (of a derived class): the queue owns it from now on. Returns the same entry.</summary>
    function Add(const AEntry: TS4YToastEntry): TS4YToastEntry; overload;
    /// <summary>Lets the time go by: the visible messages that are not paused lose the milliseconds, and the ones that reach zero are closed (<c>OnExpire</c>).</summary>
    procedure Advance(const AElapsed: Integer);
    /// <summary>Forgets the messages that wait for a place.</summary>
    procedure ClearPending;
    /// <summary>Takes a message that waits away from the queue and gives it to the caller, who frees it. Nil when no message that waits has the id.</summary>
    function ExtractPending(const AId: Integer): TS4YToastEntry;
    /// <summary>The visible message with the id, or nil.</summary>
    function FindVisible(const AId: Integer): TS4YToastEntry;
    /// <summary>Takes a visible message away and frees it, and shows the next one that waits. It does nothing for an entry that is not visible.</summary>
    procedure Remove(const AEntry: TS4YToastEntry);

    /// <summary>How many messages wait for a place.</summary>
    property PendingCount: Integer read GetPendingCount;
    /// <summary>How many messages are visible at most (at least 1).</summary>
    property MaxVisible: Integer read FMaxVisible write SetMaxVisible;
    /// <summary>The visible messages, the oldest first.</summary>
    property Visible[Index: Integer]: TS4YToastEntry read GetVisible;
    /// <summary>How many messages are visible.</summary>
    property VisibleCount: Integer read GetVisibleCount;

    /// <summary>A visible message has run out of time and must be closed. The queue has marked it as closing.</summary>
    property OnExpire: TS4YToastEntryEvent read FOnExpire write FOnExpire;
    /// <summary>A message has got a place and must be shown.</summary>
    property OnShow: TS4YToastEntryEvent read FOnShow write FOnShow;
  end;

implementation

uses
  System.SyncObjs;

const
  C_DEFAULT_MAX_VISIBLE = 3;

var
  GLastId: Integer;

{ TS4YToastEntry }

constructor TS4YToastEntry.Create(const AMessage: string; const ADuration: Integer);
begin
  inherited Create;

  FCloseReason := tcrCommand;
  FDuration := ADuration;
  FId := TInterlocked.Increment(GLastId);
  FMessage := AMessage;
  FRemaining := ADuration;
end;

{ TS4YToastQueue }

constructor TS4YToastQueue.Create;
begin
  inherited Create;

  FMaxVisible := C_DEFAULT_MAX_VISIBLE;
  FPending := TObjectList<TS4YToastEntry>.Create(True);
  FVisible := TObjectList<TS4YToastEntry>.Create(True);
end;

destructor TS4YToastQueue.Destroy;
begin
  FVisible.Free;
  FPending.Free;

  inherited;
end;

function TS4YToastQueue.Add(const AMessage: string; const ADuration: Integer): TS4YToastEntry;
begin
  Result := Add(TS4YToastEntry.Create(AMessage, ADuration));
end;

function TS4YToastQueue.Add(const AEntry: TS4YToastEntry): TS4YToastEntry;
begin
  Result := AEntry;
  FPending.Add(Result);
  ShowPending;
end;

procedure TS4YToastQueue.Advance(const AElapsed: Integer);
var
  LEntries: TArray<TS4YToastEntry>;
  LEntry: TS4YToastEntry;
begin
  // The expiring of a message can change the list (the user closes it): the loop is on a copy
  LEntries := FVisible.ToArray;

  for LEntry in LEntries do
  begin
    if (LEntry.Duration > 0) and not LEntry.Closing and not LEntry.Paused then
    begin
      Dec(LEntry.FRemaining, AElapsed);

      if LEntry.FRemaining <= 0 then
      begin
        LEntry.FRemaining := 0;
        LEntry.Closing := True;
        LEntry.CloseReason := tcrTimeout;

        if Assigned(FOnExpire) then
        begin
          FOnExpire(LEntry);
        end;
      end;
    end;
  end;
end;

procedure TS4YToastQueue.ClearPending;
begin
  FPending.Clear;
end;

function TS4YToastQueue.ExtractPending(const AId: Integer): TS4YToastEntry;
var
  LEntry: TS4YToastEntry;
begin
  Result := nil;

  for LEntry in FPending do
  begin
    if LEntry.Id = AId then
    begin
      Result := FPending.Extract(LEntry);
      Exit;
    end;
  end;
end;

function TS4YToastQueue.FindVisible(const AId: Integer): TS4YToastEntry;
var
  LEntry: TS4YToastEntry;
begin
  Result := nil;

  for LEntry in FVisible do
  begin
    if LEntry.Id = AId then
    begin
      Result := LEntry;
      Exit;
    end;
  end;
end;

function TS4YToastQueue.GetPendingCount: Integer;
begin
  Result := FPending.Count;
end;

function TS4YToastQueue.GetVisible(Index: Integer): TS4YToastEntry;
begin
  Result := FVisible[Index];
end;

function TS4YToastQueue.GetVisibleCount: Integer;
begin
  Result := FVisible.Count;
end;

procedure TS4YToastQueue.Remove(const AEntry: TS4YToastEntry);
begin
  if FVisible.Remove(AEntry) < 0 then
  begin
    Exit;
  end;

  ShowPending;
end;

procedure TS4YToastQueue.SetMaxVisible(const Value: Integer);
begin
  if Value < 1 then
  begin
    FMaxVisible := 1;
  end
  else
  begin
    FMaxVisible := Value;
  end;

  ShowPending;
end;

procedure TS4YToastQueue.ShowPending;
var
  LEntry: TS4YToastEntry;
begin
  while (FPending.Count > 0) and (FVisible.Count < FMaxVisible) do
  begin
    LEntry := FPending.Extract(FPending[0]);
    FVisible.Add(LEntry);

    if Assigned(FOnShow) then
    begin
      FOnShow(LEntry);
    end;
  end;
end;

end.
