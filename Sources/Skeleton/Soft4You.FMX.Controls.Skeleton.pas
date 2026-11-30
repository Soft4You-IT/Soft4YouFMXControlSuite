unit Soft4You.FMX.Controls.Skeleton;

{ *****************************************************************************
  Soft4You FMX Control Suite - FireMonkey (FMX) controls for Delphi
  TS4YSkeleton - a placeholder of grey shapes over a container while its data load
  Copyright (c) 2026 Carlo Marona (Soft4You)

  This Source Code Form is subject to the terms of the Mozilla Public
  License, v. 2.0. If a copy of the MPL was not distributed with this
  file, You can obtain one at https://mozilla.org/MPL/2.0/.
  ***************************************************************************** }

interface

uses
  System.Classes,
  System.Generics.Collections,
  System.Types,
  System.UITypes,

  FMX.Controls,
  FMX.Graphics,

  Soft4You.FMX.Controls.Skeleton.Engine,
  Soft4You.FMX.Controls.Skeleton.Types;

type
  TS4YSkeleton = class;

  /// <summary>
  /// The event of the skeleton for a control: it can change the shape that the skeleton has chosen for it.
  /// </summary>
  /// <remarks>
  /// AKind is the shape chosen by the rules and the class of the control (never sskAuto: it is already resolved), ALines the number of lines of a text (0: from the text of the control). Set AKind to sskSkip to leave the control without a shape.
  /// </remarks>
  TS4YSkeletonGetShapeEvent = procedure(Sender: TObject; const AControl: TControl; var AKind: TS4YSkeletonShapeKind;
    var ALines: Integer) of object;

  /// <summary>
  /// A rule of the skeleton for one control: the shape that it gets, instead of the one chosen from its class.
  /// </summary>
  TS4YSkeletonRule = class(TCollectionItem)
  strict private
    FControl: TControl;
    FCornerRadius: Integer;
    FKind: TS4YSkeletonShapeKind;
    FLines: Integer;

    procedure SetControl(const Value: TControl);
    procedure SetCornerRadius(const Value: Integer);
    procedure SetKind(const Value: TS4YSkeletonShapeKind);
    procedure SetLines(const Value: Integer);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;

    procedure Assign(Source: TPersistent); override;
  published
    /// <summary>The control of the target (or the container whose controls get the shape) that the rule is for.</summary>
    property Control: TControl read FControl write SetControl;
    /// <summary>The radius of the corners of a rectangle. -1: the one of the skeleton.</summary>
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default -1;
    /// <summary>The shape that the control gets.</summary>
    property Kind: TS4YSkeletonShapeKind read FKind write SetKind default sskRectangle;
    /// <summary>The number of lines of a text. 0: from the text of the control.</summary>
    property Lines: Integer read FLines write SetLines default 0;
  end;

  /// <summary>
  /// The rules of the skeleton for single controls.
  /// </summary>
  TS4YSkeletonRules = class(TOwnedCollection)
  strict private
    function GetItem(Index: Integer): TS4YSkeletonRule;
    function GetSkeleton: TS4YSkeleton;
    procedure SetItem(Index: Integer; const Value: TS4YSkeletonRule);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(const ASkeleton: TS4YSkeleton);

    /// <summary>The rule of the control, or nil.</summary>
    function Find(const AControl: TControl): TS4YSkeletonRule;

    property Items[Index: Integer]: TS4YSkeletonRule read GetItem write SetItem; default;
    property Skeleton: TS4YSkeleton read GetSkeleton;
  end;

  /// <summary>
  /// A rule of the skeleton for a class: all the controls of the class, and of the classes that derive from it, get the shape.
  /// </summary>
  TS4YSkeletonClassRule = class(TCollectionItem)
  strict private
    FControlClass: string;
    FCornerRadius: Integer;
    FKind: TS4YSkeletonShapeKind;
    FLines: Integer;

    procedure SetControlClass(const Value: string);
    procedure SetCornerRadius(const Value: Integer);
    procedure SetKind(const Value: TS4YSkeletonShapeKind);
    procedure SetLines(const Value: Integer);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;

    procedure Assign(Source: TPersistent); override;
  published
    /// <summary>The name of the class, for example TButton.</summary>
    property ControlClass: string read FControlClass write SetControlClass;
    /// <summary>The radius of the corners of a rectangle. -1: the one of the skeleton.</summary>
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default -1;
    /// <summary>The shape that the controls of the class get.</summary>
    property Kind: TS4YSkeletonShapeKind read FKind write SetKind default sskRectangle;
    /// <summary>The number of lines of a text. 0: from the text of the control.</summary>
    property Lines: Integer read FLines write SetLines default 0;
  end;

  /// <summary>
  /// The rules of the skeleton for classes of controls.
  /// </summary>
  TS4YSkeletonClassRules = class(TOwnedCollection)
  strict private
    function GetItem(Index: Integer): TS4YSkeletonClassRule;
    function GetSkeleton: TS4YSkeleton;
    procedure SetItem(Index: Integer; const Value: TS4YSkeletonClassRule);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(const ASkeleton: TS4YSkeleton);

    /// <summary>The first rule for the class of the control (or one of its ancestors), or nil.</summary>
    function Find(const AControl: TControl): TS4YSkeletonClassRule;

    property Items[Index: Integer]: TS4YSkeletonClassRule read GetItem write SetItem; default;
    property Skeleton: TS4YSkeleton read GetSkeleton;
  end;

  /// <summary>
  /// A shape that the skeleton draws besides the ones of the controls, tied to a control: it follows it when it moves or changes size.
  /// </summary>
  TS4YSkeletonManualShape = class(TCollectionItem)
  strict private
    FAnchor: TControl;
    FHeight: Integer;
    FKind: TS4YSkeletonShapeKind;
    FLeft: Integer;
    FLines: Integer;
    FTop: Integer;
    FUnits: TS4YSkeletonUnit;
    FWidth: Integer;

    procedure SetAnchor(const Value: TControl);
    procedure SetHeight(const Value: Integer);
    procedure SetKind(const Value: TS4YSkeletonShapeKind);
    procedure SetLeft(const Value: Integer);
    procedure SetLines(const Value: Integer);
    procedure SetTop(const Value: Integer);
    procedure SetUnits(const Value: TS4YSkeletonUnit);
    procedure SetWidth(const Value: Integer);
  protected
    function GetDisplayName: string; override;
  public
    constructor Create(Collection: TCollection); override;

    procedure Assign(Source: TPersistent); override;
  published
    /// <summary>The control that the position is relative to: its left top corner and, with percent, its size. Empty: the target.</summary>
    property Anchor: TControl read FAnchor write SetAnchor;
    /// <summary>The height, in pixels or in percent of the height of the anchor.</summary>
    property Height: Integer read FHeight write SetHeight default 16;
    /// <summary>The shape: sskRectangle, sskCircle or sskLines (sskLines splits the height in Lines lines).</summary>
    property Kind: TS4YSkeletonShapeKind read FKind write SetKind default sskRectangle;
    /// <summary>The distance from the left of the anchor, in pixels or in percent of its width.</summary>
    property Left: Integer read FLeft write SetLeft default 0;
    /// <summary>The number of lines of a sskLines shape.</summary>
    property Lines: Integer read FLines write SetLines default 3;
    /// <summary>The distance from the top of the anchor, in pixels or in percent of its height.</summary>
    property Top: Integer read FTop write SetTop default 0;
    /// <summary>Whether Left, Top, Width and Height are pixels or percent of the size of the anchor.</summary>
    property Units: TS4YSkeletonUnit read FUnits write SetUnits default suPixels;
    /// <summary>The width, in pixels or in percent of the width of the anchor.</summary>
    property Width: Integer read FWidth write SetWidth default 100;
  end;

  /// <summary>
  /// The manual shapes of the skeleton.
  /// </summary>
  TS4YSkeletonManualShapes = class(TOwnedCollection)
  strict private
    function GetItem(Index: Integer): TS4YSkeletonManualShape;
    function GetSkeleton: TS4YSkeleton;
    procedure SetItem(Index: Integer; const Value: TS4YSkeletonManualShape);
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(const ASkeleton: TS4YSkeleton);

    property Items[Index: Integer]: TS4YSkeletonManualShape read GetItem write SetItem; default;
    property Skeleton: TS4YSkeleton read GetSkeleton;
  end;

  /// <summary>
  /// A skeleton: grey shapes, with a band of light that crosses them, that take the place of the content of a container while its data are loaded, as the placeholders of the lists of the mobile apps.
  /// </summary>
  /// <remarks>
  /// The component is not visual. <c>Target</c> is the container to cover; <c>Active</c> shows and hides the skeleton, with a fade. The shapes are made from the controls of the target when the skeleton starts: a label gets lines (as many as its text takes, the last one shorter), a circle or an avatar a circle, any other control without controls inside a rounded rectangle, a container its controls. The controls are not touched: the skeleton is drawn by a control that is put over the target, on its parent, so that a container that lays out its controls (such as the flexbox) does not see it. At design time the command Show preview of the context menu of the component draws the skeleton still over the target, to set the rules and the shapes while they are seen.
  /// <c>Rules</c> and <c>ClassRules</c> choose another shape for a control or for a class, <c>OnGetShape</c> does it from the code, and <c>ManualShapes</c> add shapes tied to a control. The shimmer is the same for all the skeletons, so that the light is in step. The colors are automatic (light grey, or dark grey over a dark background) until they are set.
  /// </remarks>
  TS4YSkeleton = class(TComponent)
  public const
    C_DEFAULT_ANIMATION_DURATION = 1500;
    C_DEFAULT_CORNER_RADIUS = 4;
    C_DEFAULT_EMPTY_TEXT_LINES = 1;
    C_DEFAULT_FADE_DURATION = 200;
    C_DEFAULT_LAST_LINE_WIDTH = 60;
    C_DEFAULT_LINE_HEIGHT = 70;
    C_DEFAULT_MINIMUM_SIZE = 6;
  strict private
    FActive: Boolean;
    FAnimation: TS4YSkeletonAnimation;
    FAnimationDuration: Integer;
    FBackgroundColor: TAlphaColor;
    FBackgroundOpacity: Integer;
    FBaseColor: TAlphaColor;
    FBlockInput: Boolean;
    FClassRules: TS4YSkeletonClassRules;
    FCornerRadius: Integer;
    FCover: TS4YSkeletonCover;
    FDirection: TS4YSkeletonDirection;
    FEmptyTextLines: Integer;
    FFadeDuration: Integer;
    FHighlightColor: TAlphaColor;
    FLastLineWidth: Integer;
    FLayoutSignature: Int64;
    FLineHeight: Integer;
    FManualShapes: TS4YSkeletonManualShapes;
    FMinimumSize: Integer;
    FOnGetShape: TS4YSkeletonGetShapeEvent;
    FRules: TS4YSkeletonRules;
    FShapes: TArray<TS4YSkeletonShape>;
    FTarget: TControl;

    procedure Activate(const AFade: Boolean);
    procedure AddControl(const AControl: TControl; const AShapes: TList<TS4YSkeletonShape>);
    procedure AddLines(const AControl: TControl; const ALines, ARadius: Integer; const AShapes: TList<TS4YSkeletonShape>);
    procedure AddManualShapes(const AShapes: TList<TS4YSkeletonShape>);
    procedure AddShape(const ABounds: TRectF; const ACircle: Boolean; const ARadius: Single; const ASource: TControl;
      const AShapes: TList<TS4YSkeletonShape>);
    function AnchorBounds(const AAnchor: TControl): TRectF;
    procedure ApplyLook;
    function AutoKind(const AControl: TControl): TS4YSkeletonShapeKind;
    function BuildShapes: TArray<TS4YSkeletonShape>;
    procedure CoverTick(const ACover: TS4YSkeletonCover; const ACount: Integer);
    procedure Deactivate;
    function GetPreviewVisible: Boolean;
    function ControlSignature(const AControl: TControl): Int64;
    function GetShape(Index: Integer): TS4YSkeletonShape;
    function GetShapeCount: Integer;
    function IsDarkColor(const AColor: TAlphaColor): Boolean;
    function LocalBounds(const AControl: TControl): TRectF;
    function ResolveBackground: TAlphaColor;
    procedure ResolveShape(const AControl: TControl; out AKind: TS4YSkeletonShapeKind; out ALines, ARadius: Integer);
    procedure SetActive(const Value: Boolean);
    procedure SetAnimation(const Value: TS4YSkeletonAnimation);
    procedure SetAnimationDuration(const Value: Integer);
    procedure SetBackgroundColor(const Value: TAlphaColor);
    procedure SetBackgroundOpacity(const Value: Integer);
    procedure SetBaseColor(const Value: TAlphaColor);
    procedure SetBlockInput(const Value: Boolean);
    procedure SetClassRules(const Value: TS4YSkeletonClassRules);
    procedure SetCornerRadius(const Value: Integer);
    procedure SetDirection(const Value: TS4YSkeletonDirection);
    procedure SetEmptyTextLines(const Value: Integer);
    procedure SetHighlightColor(const Value: TAlphaColor);
    procedure SetLastLineWidth(const Value: Integer);
    procedure SetLineHeight(const Value: Integer);
    procedure SetManualShapes(const Value: TS4YSkeletonManualShapes);
    procedure SetMinimumSize(const Value: Integer);
    procedure SetRules(const Value: TS4YSkeletonRules);
    procedure SetTarget(const Value: TControl);
    procedure SyncCover;
    function TextLineCount(const AControl: TControl; out ALineHeight: Single): Integer;
  protected
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    /// <summary>Shows the skeleton over the target at design time, still and without the input blocked, so that the rules, the manual shapes and the look can be set while it is seen. It is not part of the form: nothing is saved. It does nothing at run time (use <c>Active</c>) or without a target.</summary>
    procedure ShowPreview;
    /// <summary>Hides the preview of the skeleton at design time.</summary>
    procedure HidePreview;
    /// <summary>Makes the shapes again from the controls of the target, for example after the text of a label has changed. It does nothing while the skeleton is not active.</summary>
    procedure Refresh;

    /// <summary>True while the preview is shown at design time.</summary>
    property PreviewVisible: Boolean read GetPreviewVisible;

    /// <summary>The number of shapes that the skeleton draws now.</summary>
    property ShapeCount: Integer read GetShapeCount;
    /// <summary>The shapes that the skeleton draws now, in the coordinates of the target.</summary>
    property Shapes[Index: Integer]: TS4YSkeletonShape read GetShape;
  published
    /// <summary>True: the skeleton is shown over the target. At design time it only keeps the value: the preview is shown with the command of the context menu of the component.</summary>
    property Active: Boolean read FActive write SetActive default False;
    /// <summary>How the shapes move: shimmer, pulse or nothing.</summary>
    property Animation: TS4YSkeletonAnimation read FAnimation write SetAnimation default saShimmer;
    /// <summary>The milliseconds that the shimmer takes to cross the target, or the pulse to go and come back.</summary>
    property AnimationDuration: Integer read FAnimationDuration write SetAnimationDuration default C_DEFAULT_ANIMATION_DURATION;
    /// <summary>The color of the background that hides the controls under the skeleton. Null (the default): the color of the form, or white.</summary>
    property BackgroundColor: TAlphaColor read FBackgroundColor write SetBackgroundColor default 0;
    /// <summary>The opacity of the background, in percent. Under 100 the controls show through.</summary>
    property BackgroundOpacity: Integer read FBackgroundOpacity write SetBackgroundOpacity default 100;
    /// <summary>The color of the shapes. Null (the default): light grey, or dark grey over a dark background.</summary>
    property BaseColor: TAlphaColor read FBaseColor write SetBaseColor default 0;
    /// <summary>True: the mouse and the touch do not reach the controls under the skeleton.</summary>
    property BlockInput: Boolean read FBlockInput write SetBlockInput default True;
    /// <summary>The rules for classes of controls.</summary>
    property ClassRules: TS4YSkeletonClassRules read FClassRules write SetClassRules;
    /// <summary>The radius of the corners of the rectangles.</summary>
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default C_DEFAULT_CORNER_RADIUS;
    /// <summary>The direction of the band of light of the shimmer.</summary>
    property Direction: TS4YSkeletonDirection read FDirection write SetDirection default sdLeftToRight;
    /// <summary>How many lines a text without characters gets.</summary>
    property EmptyTextLines: Integer read FEmptyTextLines write SetEmptyTextLines default C_DEFAULT_EMPTY_TEXT_LINES;
    /// <summary>The milliseconds of the fade when the skeleton appears and goes. Zero: no fade.</summary>
    property FadeDuration: Integer read FFadeDuration write FFadeDuration default C_DEFAULT_FADE_DURATION;
    /// <summary>The color of the band of light. Null (the default): a lighter grey, or a lighter dark grey.</summary>
    property HighlightColor: TAlphaColor read FHighlightColor write SetHighlightColor default 0;
    /// <summary>The width of the last line of a text of more lines, in percent of the width of the control.</summary>
    property LastLineWidth: Integer read FLastLineWidth write SetLastLineWidth default C_DEFAULT_LAST_LINE_WIDTH;
    /// <summary>The height of a line of a text, in percent of the height that the line takes.</summary>
    property LineHeight: Integer read FLineHeight write SetLineHeight default C_DEFAULT_LINE_HEIGHT;
    /// <summary>The shapes that the skeleton draws besides the ones of the controls.</summary>
    property ManualShapes: TS4YSkeletonManualShapes read FManualShapes write SetManualShapes;
    /// <summary>The shapes that are narrower or lower than this, in pixels, are not drawn.</summary>
    property MinimumSize: Integer read FMinimumSize write SetMinimumSize default C_DEFAULT_MINIMUM_SIZE;
    /// <summary>The rules for single controls.</summary>
    property Rules: TS4YSkeletonRules read FRules write SetRules;
    /// <summary>The container that the skeleton covers.</summary>
    property Target: TControl read FTarget write SetTarget;

    /// <summary>A shape has been chosen for a control: the event can change it.</summary>
    property OnGetShape: TS4YSkeletonGetShapeEvent read FOnGetShape write FOnGetShape;
  end;

implementation

uses
  System.Math,
  System.SysUtils,

  FMX.ActnList,
  FMX.Forms,
  FMX.Layouts,
  FMX.Objects,
  FMX.StdCtrls,
  FMX.Styles,
  FMX.TextLayout,
  FMX.Types;

const
  C_AVATAR_CLASS_NAME = 'TS4YAvatar';                // Not localize
  C_CARD_CLASS_NAME = 'TS4YCard';                    // Not localize
  C_DARK_BASE_COLOR = $FF3A3A3A;
  C_DARK_HIGHLIGHT_COLOR = $FF505050;
  C_DARK_LUMINANCE = 128;
  C_DEFAULT_FONT_SIZE = 14;
  C_LAYOUT_CHECK_TICKS = 15;
  C_LIGHT_BASE_COLOR = $FFE3E3E3;
  C_LIGHT_HIGHLIGHT_COLOR = $FFF4F4F4;
  C_MINIMUM_OPACITY = 0.01;
  C_STYLE_BACKGROUND = 'backgroundstyle';            // Not localize
  C_PERCENT = 100;
  C_TEXT_LINE_FACTOR = 1.4;
  C_TEXT_MAX_HEIGHT = 100000;

function ClassMatches(const AClass: TClass; const AName: string): Boolean;
var
  LClass: TClass;
begin
  Result := False;
  LClass := AClass;

  while (LClass <> nil) and not Result do
  begin
    Result := SameText(LClass.ClassName, AName);
    LClass := LClass.ClassParent;
  end;
end;

{ TS4YSkeletonRule }

constructor TS4YSkeletonRule.Create(Collection: TCollection);
begin
  inherited;

  FCornerRadius := -1;
  FKind := sskRectangle;
end;

procedure TS4YSkeletonRule.Assign(Source: TPersistent);
begin
  if Source is TS4YSkeletonRule then
  begin
    FControl := TS4YSkeletonRule(Source).Control;
    FCornerRadius := TS4YSkeletonRule(Source).CornerRadius;
    FKind := TS4YSkeletonRule(Source).Kind;
    FLines := TS4YSkeletonRule(Source).Lines;
    Changed(False);
  end
  else
  begin
    inherited;
  end;
end;

function TS4YSkeletonRule.GetDisplayName: string;
begin
  if FControl <> nil then
  begin
    Result := FControl.Name;
  end
  else
  begin
    Result := inherited;
  end;
end;

procedure TS4YSkeletonRule.SetControl(const Value: TControl);
begin
  if FControl = Value then
  begin
    Exit;
  end;

  FControl := Value;

  // The skeleton is told when the control is freed
  if (FControl <> nil) and (TS4YSkeletonRules(Collection).Skeleton <> nil) then
  begin
    TS4YSkeletonRules(Collection).Skeleton.FreeNotification(FControl);
  end;

  Changed(False);
end;

procedure TS4YSkeletonRule.SetCornerRadius(const Value: Integer);
begin
  FCornerRadius := Value;
  Changed(False);
end;

procedure TS4YSkeletonRule.SetKind(const Value: TS4YSkeletonShapeKind);
begin
  FKind := Value;
  Changed(False);
end;

procedure TS4YSkeletonRule.SetLines(const Value: Integer);
begin
  FLines := Max(Value, 0);
  Changed(False);
end;

{ TS4YSkeletonRules }

constructor TS4YSkeletonRules.Create(const ASkeleton: TS4YSkeleton);
begin
  inherited Create(ASkeleton, TS4YSkeletonRule);
end;

function TS4YSkeletonRules.Find(const AControl: TControl): TS4YSkeletonRule;
var
  LIndex: Integer;
begin
  Result := nil;

  for LIndex := 0 to Count - 1 do
  begin
    if Items[LIndex].Control = AControl then
    begin
      Result := Items[LIndex];
      Exit;
    end;
  end;
end;

function TS4YSkeletonRules.GetItem(Index: Integer): TS4YSkeletonRule;
begin
  Result := TS4YSkeletonRule(inherited Items[Index]);
end;

function TS4YSkeletonRules.GetSkeleton: TS4YSkeleton;
begin
  Result := TS4YSkeleton(GetOwner);
end;

procedure TS4YSkeletonRules.SetItem(Index: Integer; const Value: TS4YSkeletonRule);
begin
  inherited Items[Index] := Value;
end;

procedure TS4YSkeletonRules.Update(Item: TCollectionItem);
begin
  inherited;

  if Skeleton <> nil then
  begin
    Skeleton.Refresh;
  end;
end;

{ TS4YSkeletonClassRule }

constructor TS4YSkeletonClassRule.Create(Collection: TCollection);
begin
  inherited;

  FCornerRadius := -1;
  FKind := sskRectangle;
end;

procedure TS4YSkeletonClassRule.Assign(Source: TPersistent);
begin
  if Source is TS4YSkeletonClassRule then
  begin
    FControlClass := TS4YSkeletonClassRule(Source).ControlClass;
    FCornerRadius := TS4YSkeletonClassRule(Source).CornerRadius;
    FKind := TS4YSkeletonClassRule(Source).Kind;
    FLines := TS4YSkeletonClassRule(Source).Lines;
    Changed(False);
  end
  else
  begin
    inherited;
  end;
end;

function TS4YSkeletonClassRule.GetDisplayName: string;
begin
  if FControlClass <> '' then
  begin
    Result := FControlClass;
  end
  else
  begin
    Result := inherited;
  end;
end;

procedure TS4YSkeletonClassRule.SetControlClass(const Value: string);
begin
  FControlClass := Value;
  Changed(False);
end;

procedure TS4YSkeletonClassRule.SetCornerRadius(const Value: Integer);
begin
  FCornerRadius := Value;
  Changed(False);
end;

procedure TS4YSkeletonClassRule.SetKind(const Value: TS4YSkeletonShapeKind);
begin
  FKind := Value;
  Changed(False);
end;

procedure TS4YSkeletonClassRule.SetLines(const Value: Integer);
begin
  FLines := Max(Value, 0);
  Changed(False);
end;

{ TS4YSkeletonClassRules }

constructor TS4YSkeletonClassRules.Create(const ASkeleton: TS4YSkeleton);
begin
  inherited Create(ASkeleton, TS4YSkeletonClassRule);
end;

function TS4YSkeletonClassRules.Find(const AControl: TControl): TS4YSkeletonClassRule;
var
  LIndex: Integer;
begin
  Result := nil;

  for LIndex := 0 to Count - 1 do
  begin
    if (Items[LIndex].ControlClass <> '') and ClassMatches(AControl.ClassType, Items[LIndex].ControlClass) then
    begin
      Result := Items[LIndex];
      Exit;
    end;
  end;
end;

function TS4YSkeletonClassRules.GetItem(Index: Integer): TS4YSkeletonClassRule;
begin
  Result := TS4YSkeletonClassRule(inherited Items[Index]);
end;

function TS4YSkeletonClassRules.GetSkeleton: TS4YSkeleton;
begin
  Result := TS4YSkeleton(GetOwner);
end;

procedure TS4YSkeletonClassRules.SetItem(Index: Integer; const Value: TS4YSkeletonClassRule);
begin
  inherited Items[Index] := Value;
end;

procedure TS4YSkeletonClassRules.Update(Item: TCollectionItem);
begin
  inherited;

  if Skeleton <> nil then
  begin
    Skeleton.Refresh;
  end;
end;

{ TS4YSkeletonManualShape }

constructor TS4YSkeletonManualShape.Create(Collection: TCollection);
begin
  inherited;

  FHeight := 16;
  FKind := sskRectangle;
  FLines := 3;
  FWidth := 100;
end;

procedure TS4YSkeletonManualShape.Assign(Source: TPersistent);
begin
  if Source is TS4YSkeletonManualShape then
  begin
    FAnchor := TS4YSkeletonManualShape(Source).Anchor;
    FHeight := TS4YSkeletonManualShape(Source).Height;
    FKind := TS4YSkeletonManualShape(Source).Kind;
    FLeft := TS4YSkeletonManualShape(Source).Left;
    FLines := TS4YSkeletonManualShape(Source).Lines;
    FTop := TS4YSkeletonManualShape(Source).Top;
    FUnits := TS4YSkeletonManualShape(Source).Units;
    FWidth := TS4YSkeletonManualShape(Source).Width;
    Changed(False);
  end
  else
  begin
    inherited;
  end;
end;

function TS4YSkeletonManualShape.GetDisplayName: string;
begin
  if FAnchor <> nil then
  begin
    Result := FAnchor.Name;
  end
  else
  begin
    Result := inherited;
  end;
end;

procedure TS4YSkeletonManualShape.SetAnchor(const Value: TControl);
begin
  if FAnchor = Value then
  begin
    Exit;
  end;

  FAnchor := Value;

  // The skeleton is told when the control is freed
  if (FAnchor <> nil) and (TS4YSkeletonManualShapes(Collection).Skeleton <> nil) then
  begin
    TS4YSkeletonManualShapes(Collection).Skeleton.FreeNotification(FAnchor);
  end;

  Changed(False);
end;

procedure TS4YSkeletonManualShape.SetHeight(const Value: Integer);
begin
  FHeight := Value;
  Changed(False);
end;

procedure TS4YSkeletonManualShape.SetKind(const Value: TS4YSkeletonShapeKind);
begin
  FKind := Value;
  Changed(False);
end;

procedure TS4YSkeletonManualShape.SetLeft(const Value: Integer);
begin
  FLeft := Value;
  Changed(False);
end;

procedure TS4YSkeletonManualShape.SetLines(const Value: Integer);
begin
  FLines := Max(Value, 1);
  Changed(False);
end;

procedure TS4YSkeletonManualShape.SetTop(const Value: Integer);
begin
  FTop := Value;
  Changed(False);
end;

procedure TS4YSkeletonManualShape.SetUnits(const Value: TS4YSkeletonUnit);
begin
  FUnits := Value;
  Changed(False);
end;

procedure TS4YSkeletonManualShape.SetWidth(const Value: Integer);
begin
  FWidth := Value;
  Changed(False);
end;

{ TS4YSkeletonManualShapes }

constructor TS4YSkeletonManualShapes.Create(const ASkeleton: TS4YSkeleton);
begin
  inherited Create(ASkeleton, TS4YSkeletonManualShape);
end;

function TS4YSkeletonManualShapes.GetItem(Index: Integer): TS4YSkeletonManualShape;
begin
  Result := TS4YSkeletonManualShape(inherited Items[Index]);
end;

function TS4YSkeletonManualShapes.GetSkeleton: TS4YSkeleton;
begin
  Result := TS4YSkeleton(GetOwner);
end;

procedure TS4YSkeletonManualShapes.SetItem(Index: Integer; const Value: TS4YSkeletonManualShape);
begin
  inherited Items[Index] := Value;
end;

procedure TS4YSkeletonManualShapes.Update(Item: TCollectionItem);
begin
  inherited;

  if Skeleton <> nil then
  begin
    Skeleton.Refresh;
  end;
end;

{ TS4YSkeleton }

constructor TS4YSkeleton.Create(AOwner: TComponent);
begin
  inherited;

  FAnimation := saShimmer;
  FAnimationDuration := C_DEFAULT_ANIMATION_DURATION;
  FBackgroundOpacity := C_PERCENT;
  FBlockInput := True;
  FCornerRadius := C_DEFAULT_CORNER_RADIUS;
  FEmptyTextLines := C_DEFAULT_EMPTY_TEXT_LINES;
  FFadeDuration := C_DEFAULT_FADE_DURATION;
  FLastLineWidth := C_DEFAULT_LAST_LINE_WIDTH;
  FLineHeight := C_DEFAULT_LINE_HEIGHT;
  FMinimumSize := C_DEFAULT_MINIMUM_SIZE;

  FClassRules := TS4YSkeletonClassRules.Create(Self);
  FManualShapes := TS4YSkeletonManualShapes.Create(Self);
  FRules := TS4YSkeletonRules.Create(Self);
end;

destructor TS4YSkeleton.Destroy;
begin
  // The cover goes at once, without a fade
  if FCover <> nil then
  begin
    FCover.OnTick := nil;
    RemoveFreeNotification(FCover);
    FCover.Free;
    FCover := nil;
  end;

  FManualShapes.Free;
  FClassRules.Free;
  FRules.Free;

  inherited;
end;

procedure TS4YSkeleton.Activate(const AFade: Boolean);
begin
  if (FTarget = nil) or (FCover <> nil) or (FTarget.Parent = nil) then
  begin
    Exit;
  end;

  // The cover is not inside the target: a container that lays out its controls (the flexbox) would take it for one of its
  // items. It is a sibling put over it, with the same place and size
  FCover := TS4YSkeletonCover.Create(nil);
  FCover.Stored := False;
  FCover.Locked := True;
  FCover.OnTick := CoverTick;

  if AFade then
  begin
    FCover.Opacity := 0;
  end;

  FTarget.Parent.AddObject(FCover);
  FreeNotification(FCover);

  SyncCover;
  ApplyLook;
  Refresh;

  if AFade then
  begin
    FCover.Fade(True, FFadeDuration);
  end;
end;

procedure TS4YSkeleton.AddControl(const AControl: TControl; const AShapes: TList<TS4YSkeletonShape>);
var
  LIndex: Integer;
  LKind: TS4YSkeletonShapeKind;
  LLines: Integer;
  LRadius: Integer;
begin
  if (AControl = FCover) or not AControl.Visible or (AControl.Opacity < C_MINIMUM_OPACITY) then
  begin
    Exit;
  end;

  ResolveShape(AControl, LKind, LLines, LRadius);

  case LKind of
    sskChildren:
      begin
        for LIndex := 0 to AControl.ControlsCount - 1 do
        begin
          AddControl(AControl.Controls[LIndex], AShapes);
        end;
      end;
    sskRectangle:
      AddShape(LocalBounds(AControl), False, LRadius, AControl, AShapes);
    sskCircle:
      AddShape(LocalBounds(AControl), True, 0, AControl, AShapes);
    sskLines:
      AddLines(AControl, LLines, LRadius, AShapes);
  end;
end;

procedure TS4YSkeleton.AddLines(const AControl: TControl; const ALines, ARadius: Integer;
  const AShapes: TList<TS4YSkeletonShape>);
var
  LBar: Single;
  LBounds: TRectF;
  LCount: Integer;
  LIndex: Integer;
  LLineHeight: Single;
  LWidth: Single;
begin
  LBounds := LocalBounds(AControl);
  LCount := ALines;

  if LCount <= 0 then
  begin
    LCount := TextLineCount(AControl, LLineHeight);
  end
  else
  begin
    TextLineCount(AControl, LLineHeight);
  end;

  // A control that is lower than its lines gets the lines that fit
  LCount := Max(Min(LCount, Floor(LBounds.Height / Max(LLineHeight, 1) + 0.0001)), 1);
  LBar := LLineHeight * FLineHeight / C_PERCENT;

  for LIndex := 0 to LCount - 1 do
  begin
    LWidth := LBounds.Width;

    if (LCount > 1) and (LIndex = LCount - 1) then
    begin
      LWidth := LWidth * FLastLineWidth / C_PERCENT;
    end;

    AddShape(TRectF.Create(LBounds.Left, LBounds.Top + LIndex * LLineHeight + (LLineHeight - LBar) / 2,
      LBounds.Left + LWidth, LBounds.Top + LIndex * LLineHeight + (LLineHeight - LBar) / 2 + LBar), False,
      Min(ARadius, Round(LBar / 2)), AControl, AShapes);
  end;
end;

procedure TS4YSkeleton.AddManualShapes(const AShapes: TList<TS4YSkeletonShape>);
var
  LBar: Single;
  LBounds: TRectF;
  LIndex: Integer;
  LItem: TS4YSkeletonManualShape;
  LLine: Integer;
  LLineHeight: Single;
  LReference: TRectF;
begin
  for LIndex := 0 to FManualShapes.Count - 1 do
  begin
    LItem := FManualShapes[LIndex];
    LReference := AnchorBounds(LItem.Anchor);

    if LItem.Units = suPercent then
    begin
      LBounds := TRectF.Create(LReference.Left + LReference.Width * LItem.Left / C_PERCENT,
        LReference.Top + LReference.Height * LItem.Top / C_PERCENT, 0, 0);
      LBounds.Width := LReference.Width * LItem.Width / C_PERCENT;
      LBounds.Height := LReference.Height * LItem.Height / C_PERCENT;
    end
    else
    begin
      LBounds := TRectF.Create(LReference.Left + LItem.Left, LReference.Top + LItem.Top, 0, 0);
      LBounds.Width := LItem.Width;
      LBounds.Height := LItem.Height;
    end;

    case LItem.Kind of
      sskCircle:
        AddShape(LBounds, True, 0, nil, AShapes);
      sskLines:
        begin
          LLineHeight := LBounds.Height / Max(LItem.Lines, 1);
          LBar := LLineHeight * FLineHeight / C_PERCENT;

          for LLine := 0 to LItem.Lines - 1 do
          begin
            AddShape(TRectF.Create(LBounds.Left, LBounds.Top + LLine * LLineHeight + (LLineHeight - LBar) / 2,
              LBounds.Right, LBounds.Top + LLine * LLineHeight + (LLineHeight - LBar) / 2 + LBar), False,
              FCornerRadius, nil, AShapes);
          end;
        end;
    else
      AddShape(LBounds, False, FCornerRadius, nil, AShapes);
    end;
  end;
end;

procedure TS4YSkeleton.AddShape(const ABounds: TRectF; const ACircle: Boolean; const ARadius: Single;
  const ASource: TControl; const AShapes: TList<TS4YSkeletonShape>);
var
  LBounds: TRectF;
  LShape: TS4YSkeletonShape;
begin
  LBounds := ABounds;

  // A circle is as wide as the shortest side, in the middle of the bounds
  if ACircle and (ASource <> nil) then
  begin
    LBounds := TRectF.Create(ABounds.CenterPoint.X - Min(ABounds.Width, ABounds.Height) / 2,
      ABounds.CenterPoint.Y - Min(ABounds.Width, ABounds.Height) / 2, 0, 0);
    LBounds.Width := Min(ABounds.Width, ABounds.Height);
    LBounds.Height := LBounds.Width;
  end;

  if (LBounds.Width < FMinimumSize) or (LBounds.Height < FMinimumSize) then
  begin
    Exit;
  end;

  LShape.Bounds := LBounds;
  LShape.CornerRadius := ARadius;
  LShape.IsCircle := ACircle;
  LShape.Source := ASource;
  AShapes.Add(LShape);
end;

function TS4YSkeleton.AnchorBounds(const AAnchor: TControl): TRectF;
begin
  if AAnchor <> nil then
  begin
    Result := LocalBounds(AAnchor);
  end
  else if FTarget <> nil then
  begin
    Result := LocalBounds(FTarget);
  end
  else
  begin
    Result := TRectF.Empty;
  end;
end;

procedure TS4YSkeleton.ApplyLook;
var
  LBackground: TAlphaColor;
  LBase: TAlphaColor;
  LHighlight: TAlphaColor;
begin
  if FCover = nil then
  begin
    Exit;
  end;

  LBackground := ResolveBackground;
  LBase := FBaseColor;
  LHighlight := FHighlightColor;

  // Automatic colors: the ones of a light or of a dark background
  if LBase = TAlphaColors.Null then
  begin
    if IsDarkColor(LBackground) then
    begin
      LBase := C_DARK_BASE_COLOR;
    end
    else
    begin
      LBase := C_LIGHT_BASE_COLOR;
    end;
  end;

  if LHighlight = TAlphaColors.Null then
  begin
    if IsDarkColor(LBackground) then
    begin
      LHighlight := C_DARK_HIGHLIGHT_COLOR;
    end
    else
    begin
      LHighlight := C_LIGHT_HIGHLIGHT_COLOR;
    end;
  end;

  // The preview of the designer is still and does not take the mouse: the controls under it can be selected
  if csDesigning in ComponentState then
  begin
    FCover.HitTest := False;
    FCover.Configure(saNone, FDirection, FAnimationDuration, LBase, LHighlight, LBackground,
      FBackgroundOpacity / C_PERCENT);
  end
  else
  begin
    FCover.HitTest := FBlockInput;
    FCover.Configure(FAnimation, FDirection, FAnimationDuration, LBase, LHighlight, LBackground,
      FBackgroundOpacity / C_PERCENT);
  end;
end;

function TS4YSkeleton.AutoKind(const AControl: TControl): TS4YSkeletonShapeKind;
begin
  if (AControl is TCircle) or (AControl is TEllipse) or ClassMatches(AControl.ClassType, C_AVATAR_CLASS_NAME) then
  begin
    Result := sskCircle;
  end
  else if (AControl is TText) or (AControl is TLabel) then
  begin
    Result := sskLines;
  end
  else if ClassMatches(AControl.ClassType, C_CARD_CLASS_NAME) then
  begin
    // The card draws its texts in its style: it is a box, whose controls are not seen one by one
    Result := sskRectangle;
  end
  else if AControl.ControlsCount > 0 then
  begin
    Result := sskChildren;
  end
  else if AControl is TLayout then
  begin
    // A layout without controls draws nothing
    Result := sskSkip;
  end
  else
  begin
    Result := sskRectangle;
  end;
end;

function TS4YSkeleton.BuildShapes: TArray<TS4YSkeletonShape>;
var
  LIndex: Integer;
  LShapes: TList<TS4YSkeletonShape>;
begin
  LShapes := TList<TS4YSkeletonShape>.Create;
  try
    if FTarget <> nil then
    begin
      for LIndex := 0 to FTarget.ControlsCount - 1 do
      begin
        AddControl(FTarget.Controls[LIndex], LShapes);
      end;
    end;

    AddManualShapes(LShapes);
    Result := LShapes.ToArray;
  finally
    LShapes.Free;
  end;
end;

// The signature is a hash: it is meant to wrap around, so the overflow checks are off for it (the project can have them on)
{$IFOPT Q+}
  {$DEFINE S4Y_SKELETON_OVERFLOW_CHECKS_WERE_ON}
  {$Q-}
{$ENDIF}
function TS4YSkeleton.ControlSignature(const AControl: TControl): Int64;
var
  LIndex: Integer;
begin
  // A number that changes when a control moves, changes size or is shown or hidden: it is compared from time to time
  Result := Round(AControl.Position.X * 4) + Round(AControl.Position.Y * 8) * 31 + Round(AControl.Width * 4) * 961 +
    Round(AControl.Height * 4) * 29791;

  if AControl.Visible then
  begin
    Result := Result + 1;
  end;

  for LIndex := 0 to AControl.ControlsCount - 1 do
  begin
    Result := Result * 31 + ControlSignature(AControl.Controls[LIndex]);
  end;
end;
{$IFDEF S4Y_SKELETON_OVERFLOW_CHECKS_WERE_ON}
  {$Q+}
{$ENDIF}

procedure TS4YSkeleton.CoverTick(const ACover: TS4YSkeletonCover; const ACount: Integer);
begin
  if FTarget = nil then
  begin
    Exit;
  end;

  SyncCover;

  // The layout of the target can change without the skeleton being told
  if (ACount mod C_LAYOUT_CHECK_TICKS = 0) and (ControlSignature(FTarget) <> FLayoutSignature) then
  begin
    Refresh;
  end;
end;

procedure TS4YSkeleton.Deactivate;
begin
  if FCover = nil then
  begin
    Exit;
  end;

  // The cover fades out and frees itself: from now on it is not ours
  FCover.OnTick := nil;
  RemoveFreeNotification(FCover);
  FCover.Fade(False, FFadeDuration);
  FCover := nil;
  FShapes := nil;
end;

function TS4YSkeleton.GetPreviewVisible: Boolean;
begin
  Result := (csDesigning in ComponentState) and (FCover <> nil);
end;

function TS4YSkeleton.GetShape(Index: Integer): TS4YSkeletonShape;
begin
  Result := FShapes[Index];
end;

function TS4YSkeleton.GetShapeCount: Integer;
begin
  Result := Length(FShapes);
end;

function TS4YSkeleton.IsDarkColor(const AColor: TAlphaColor): Boolean;
var
  LColor: TAlphaColorRec;
begin
  LColor := TAlphaColorRec(AColor);
  Result := (LColor.R * 299 + LColor.G * 587 + LColor.B * 114) div 1000 < C_DARK_LUMINANCE;
end;

function TS4YSkeleton.LocalBounds(const AControl: TControl): TRectF;
var
  LOrigin: TPointF;
  LReference: TControl;
begin
  // In the coordinates of the cover, whatever the parent of the control is (a scroll box, a flexbox item...)
  if FCover <> nil then
  begin
    LReference := FCover;
  end
  else
  begin
    LReference := FTarget;
  end;

  LOrigin := LReference.AbsoluteToLocal(AControl.LocalToAbsolute(TPointF.Zero));
  Result := TRectF.Create(LOrigin.X, LOrigin.Y, LOrigin.X + AControl.Width, LOrigin.Y + AControl.Height);
end;

procedure TS4YSkeleton.Loaded;
begin
  inherited;

  if FActive and not (csDesigning in ComponentState) then
  begin
    Activate(True);
  end;
end;

procedure TS4YSkeleton.Notification(AComponent: TComponent; Operation: TOperation);
var
  LIndex: Integer;
begin
  inherited;

  if Operation <> opRemove then
  begin
    Exit;
  end;

  if AComponent = FTarget then
  begin
    // The target goes: the cover, which is a sibling and does not go with it, goes at once
    if FCover <> nil then
    begin
      FCover.OnTick := nil;
      RemoveFreeNotification(FCover);
      FCover.Free;
      FCover := nil;
    end;

    FShapes := nil;
    FTarget := nil;
  end
  else if AComponent = FCover then
  begin
    FCover := nil;
    FShapes := nil;
  end
  else
  begin
    // A control of a rule or of a manual shape is freed: the item does not name it any more
    for LIndex := 0 to FRules.Count - 1 do
    begin
      if FRules[LIndex].Control = AComponent then
      begin
        FRules[LIndex].Control := nil;
      end;
    end;

    for LIndex := 0 to FManualShapes.Count - 1 do
    begin
      if FManualShapes[LIndex].Anchor = AComponent then
      begin
        FManualShapes[LIndex].Anchor := nil;
      end;
    end;
  end;
end;

procedure TS4YSkeleton.HidePreview;
begin
  if not (csDesigning in ComponentState) or (FCover = nil) then
  begin
    Exit;
  end;

  // At once, without a fade: the preview is not part of the form
  FCover.OnTick := nil;
  RemoveFreeNotification(FCover);
  FCover.Free;
  FCover := nil;
  FShapes := nil;
end;

procedure TS4YSkeleton.Refresh;
begin
  if FCover = nil then
  begin
    Exit;
  end;

  SyncCover;
  FShapes := BuildShapes;
  FLayoutSignature := ControlSignature(FTarget);
  FCover.SetShapes(FShapes);
end;

function TS4YSkeleton.ResolveBackground: TAlphaColor;
var
  LPart: TFmxObject;
  LRoot: TObject;
  LStyle: TFmxObject;
begin
  Result := TAlphaColors.White;

  if FBackgroundColor <> TAlphaColors.Null then
  begin
    Result := FBackgroundColor;
    Exit;
  end;

  if (FTarget = nil) or (FTarget.Root = nil) then
  begin
    Exit;
  end;

  // The color of the form that the target is on: its fill, if it has one, else the background of the active style
  LRoot := FTarget.Root.GetObject;

  if not (LRoot is TCustomForm) then
  begin
    Exit;
  end;

  if TCustomForm(LRoot).Fill.Kind = TBrushKind.Solid then
  begin
    Result := TCustomForm(LRoot).Fill.Color;
    Exit;
  end;

  LStyle := TStyleManager.ActiveStyleForScene(TCustomForm(LRoot));

  if LStyle <> nil then
  begin
    LPart := LStyle.FindStyleResource(C_STYLE_BACKGROUND);

    if (LPart is TShape) and (TShape(LPart).Fill.Kind = TBrushKind.Solid) then
    begin
      Result := TShape(LPart).Fill.Color;
    end;
  end;
end;

procedure TS4YSkeleton.ResolveShape(const AControl: TControl; out AKind: TS4YSkeletonShapeKind;
  out ALines, ARadius: Integer);
var
  LClassRule: TS4YSkeletonClassRule;
  LRule: TS4YSkeletonRule;
begin
  AKind := sskAuto;
  ALines := 0;
  ARadius := FCornerRadius;

  // The rule of the control wins over the one of its class
  LRule := FRules.Find(AControl);
  LClassRule := FClassRules.Find(AControl);

  if LRule <> nil then
  begin
    AKind := LRule.Kind;
    ALines := LRule.Lines;

    if LRule.CornerRadius >= 0 then
    begin
      ARadius := LRule.CornerRadius;
    end;
  end
  else if LClassRule <> nil then
  begin
    AKind := LClassRule.Kind;
    ALines := LClassRule.Lines;

    if LClassRule.CornerRadius >= 0 then
    begin
      ARadius := LClassRule.CornerRadius;
    end;
  end;

  if AKind = sskAuto then
  begin
    AKind := AutoKind(AControl);
  end;

  if Assigned(FOnGetShape) then
  begin
    FOnGetShape(Self, AControl, AKind, ALines);

    if AKind = sskAuto then
    begin
      AKind := AutoKind(AControl);
    end;
  end;
end;

procedure TS4YSkeleton.ShowPreview;
begin
  // The cover is not owned by the form and not stored: it is only drawn, and nothing of it goes to the .fmx
  if csDesigning in ComponentState then
  begin
    Activate(False);
  end;
end;

procedure TS4YSkeleton.SetActive(const Value: Boolean);
begin
  if FActive = Value then
  begin
    Exit;
  end;

  FActive := Value;

  // While the form loads the skeleton starts in Loaded; at design time it only keeps the value
  if (csLoading in ComponentState) or (csDesigning in ComponentState) then
  begin
    Exit;
  end;

  if FActive then
  begin
    Activate(True);
  end
  else
  begin
    Deactivate;
  end;
end;

procedure TS4YSkeleton.SetAnimation(const Value: TS4YSkeletonAnimation);
begin
  FAnimation := Value;
  ApplyLook;
end;

procedure TS4YSkeleton.SetAnimationDuration(const Value: Integer);
begin
  FAnimationDuration := Max(Value, 1);
  ApplyLook;
end;

procedure TS4YSkeleton.SetBackgroundColor(const Value: TAlphaColor);
begin
  FBackgroundColor := Value;
  ApplyLook;
end;

procedure TS4YSkeleton.SetBackgroundOpacity(const Value: Integer);
begin
  FBackgroundOpacity := EnsureRange(Value, 0, C_PERCENT);
  ApplyLook;
end;

procedure TS4YSkeleton.SetBaseColor(const Value: TAlphaColor);
begin
  FBaseColor := Value;
  ApplyLook;
end;

procedure TS4YSkeleton.SetBlockInput(const Value: Boolean);
begin
  FBlockInput := Value;
  ApplyLook;
end;

procedure TS4YSkeleton.SetClassRules(const Value: TS4YSkeletonClassRules);
begin
  FClassRules.Assign(Value);
end;

procedure TS4YSkeleton.SetCornerRadius(const Value: Integer);
begin
  FCornerRadius := Max(Value, 0);
  Refresh;
end;

procedure TS4YSkeleton.SetDirection(const Value: TS4YSkeletonDirection);
begin
  FDirection := Value;
  ApplyLook;
end;

procedure TS4YSkeleton.SetEmptyTextLines(const Value: Integer);
begin
  FEmptyTextLines := Max(Value, 1);
  Refresh;
end;

procedure TS4YSkeleton.SetHighlightColor(const Value: TAlphaColor);
begin
  FHighlightColor := Value;
  ApplyLook;
end;

procedure TS4YSkeleton.SetLastLineWidth(const Value: Integer);
begin
  FLastLineWidth := EnsureRange(Value, 1, C_PERCENT);
  Refresh;
end;

procedure TS4YSkeleton.SetLineHeight(const Value: Integer);
begin
  FLineHeight := EnsureRange(Value, 10, C_PERCENT);
  Refresh;
end;

procedure TS4YSkeleton.SetManualShapes(const Value: TS4YSkeletonManualShapes);
begin
  FManualShapes.Assign(Value);
end;

procedure TS4YSkeleton.SetMinimumSize(const Value: Integer);
begin
  FMinimumSize := Max(Value, 0);
  Refresh;
end;

procedure TS4YSkeleton.SetRules(const Value: TS4YSkeletonRules);
begin
  FRules.Assign(Value);
end;

procedure TS4YSkeleton.SetTarget(const Value: TControl);
begin
  if FTarget = Value then
  begin
    Exit;
  end;

  if FCover <> nil then
  begin
    Deactivate;
  end;

  FTarget := Value;

  if FTarget <> nil then
  begin
    FTarget.FreeNotification(Self);
  end;

  if FActive and not (csLoading in ComponentState) and not (csDesigning in ComponentState) then
  begin
    Activate(True);
  end;
end;

procedure TS4YSkeleton.SyncCover;
begin
  if (FCover = nil) or (FTarget = nil) then
  begin
    Exit;
  end;

  // The cover is over the target, on the same parent, with its place and its size
  if FTarget.Parent <> FCover.Parent then
  begin
    if FTarget.Parent <> nil then
    begin
      FTarget.Parent.AddObject(FCover);
    end;
  end;

  if FCover.Index < FCover.Parent.ChildrenCount - 1 then
  begin
    FCover.BringToFront;
  end;

  FCover.Visible := FTarget.Visible;

  if (FCover.Position.X <> FTarget.Position.X) or (FCover.Position.Y <> FTarget.Position.Y) or
    (FCover.Width <> FTarget.Width) or (FCover.Height <> FTarget.Height) then
  begin
    FCover.SetBounds(FTarget.Position.X, FTarget.Position.Y, FTarget.Width, FTarget.Height);
  end;
end;

function TS4YSkeleton.TextLineCount(const AControl: TControl; out ALineHeight: Single): Integer;
var
  LCaption: ICaption;
  LFont: TFont;
  LLayout: TTextLayout;
  LSettings: ITextSettings;
  LText: string;
  LWidth: Single;
  LWrap: Boolean;
begin
  LFont := nil;
  LText := '';
  LWrap := False;

  if AControl is TText then
  begin
    LFont := TText(AControl).Font;
    LText := TText(AControl).Text;
    LWrap := TText(AControl).WordWrap;
  end
  else
  begin
    // The labels and the other controls with a text implement these interfaces (the label is not a TTextControl)
    if Supports(AControl, ICaption, LCaption) then
    begin
      LText := LCaption.Text;
    end;

    if Supports(AControl, ITextSettings, LSettings) then
    begin
      LFont := LSettings.ResultingTextSettings.Font;
      LWrap := LSettings.ResultingTextSettings.WordWrap;
    end;
  end;

  // A control that has no text (or font) is measured as a line of the default size
  if LFont = nil then
  begin
    ALineHeight := Ceil(C_DEFAULT_FONT_SIZE * C_TEXT_LINE_FACTOR);
    Result := FEmptyTextLines;
    Exit;
  end;

  LWidth := Max(AControl.Width, 1);
  LLayout := TTextLayoutManager.DefaultTextLayout.Create;
  try
    LLayout.BeginUpdate;
    try
      LLayout.Font.Assign(LFont);
      LLayout.WordWrap := LWrap;
      LLayout.MaxSize := TPointF.Create(LWidth, C_TEXT_MAX_HEIGHT);
      LLayout.Text := 'Wg';
    finally
      LLayout.EndUpdate;
    end;

    ALineHeight := Ceil(LLayout.TextHeight);

    if LText = '' then
    begin
      Result := FEmptyTextLines;
      Exit;
    end;

    LLayout.BeginUpdate;
    try
      LLayout.Text := LText;
    finally
      LLayout.EndUpdate;
    end;

    Result := Max(Round(LLayout.TextHeight / Max(ALineHeight, 1)), 1);
  finally
    LLayout.Free;
  end;
end;

end.
