# TS4YTooltip for FireMonkey

![TS4YTooltip](../Screenshots/tooltip.png)

The tooltips of the application: a box with an arrow that shows the `Hint` of the controls, with a title and a text, in place of the native tooltip of the platform.

- **One for the whole application**: put a `TS4YTooltip` in a form, a frame or a data module (or create it in the code with `Application` as owner) and every control that has a `Hint` shows it. The controls need nothing else, and no list of controls has to be kept.
- **Title and text**: the hint can be `Title|Text`; without the bar it is only the text.
- **It goes where there is room**: below the control, above if it does not fit, or on the sides; it is moved inside the form and the arrow keeps pointing at the control.
- **What the platform does, the tooltip does**: it uses `Hint`, `ShowHint`, `ParentShowHint` and `Application.ShowHint` as every tooltip does, and the delay of the platform (on Windows the double click time).
- **Look from the style**: colors, corners, fonts, space and size of the arrow come from a style `S4YTooltipStyle` for each platform.

Unit: `Soft4You.FMX.Controls.Tooltip` (in `Sources\Tooltip`).

## Installation

`TS4YTooltip` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `SuiteD`: see the README in the root of the repository. It appears in the Tool Palette page **Soft4You FMX Controls Suite**.

Add the folder `Sources\Tooltip` to the Delphi library path to compile your own projects with the unit. The style is linked into the package (`{$R *.win.res}` or `*.mac.res` in the unit): the packages compile it from the `.rc` file into the folder `Resources`, which your projects need in the library path.

## Files

| File | Content |
|---|---|
| `Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.pas` | The component |
| `Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Types.pas` | `TS4YTooltipPlacement` and `TS4YTooltipAnchor` |
| `Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Placement.pas` | Where the tooltip goes: the calculation, with no components |
| `Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.View.pas` | The box of the tooltip |
| `Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Layer.pas` | The layer over the form, shared with the popover |
| `Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Native.pas` | What is taken from the platform: the delay, and turning off the native tooltip |
| `Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Strings.pas` | The texts that the user can see |
| `Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Register.pas` | Registration in the Tool Palette |
| `Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.<Platform>.style` and `.rc` | The style `S4YTooltipStyle` for Windows, macOS, Android and iOS, and the resource script that links it |
| `Graphics\Tooltip` | Icon of the Tool Palette |
| `Tests\Tooltip` | DUnitX tests |

## Use

Put a `TS4YTooltip` in a form and write the hints of the controls: that is all.

```delphi
SaveButton.Hint := 'Save|Saves the document to the disk';   // title and text
SaveButton.ShowHint := True;

NameEdit.Hint := 'The name of the customer';                  // only the text
NameEdit.ShowHint := True;
```

To create it in the code, for the whole application:

```delphi
Tooltip := TS4YTooltip.Create(Application);
Tooltip.MaxWidth := 280;
```

To change the texts just before the tooltip appears, or not to show it:

```delphi
procedure TMainForm.TooltipBeforeShow(Sender: TObject; const AControl: TControl; var ATitle, AText: string;
  var Allow: Boolean);
begin
  if AControl = ReadOnlyEdit then
  begin
    Allow := False;
  end
  else
  begin
    AText := AText + ' (' + FormatDateTime('hh:nn', Now) + ')';
  end;
end;
```

## Properties

| Property | Default | Meaning |
|---|---|---|
| `Active` | `True` | The tooltip of the application is this one. Only one can be active: another one that becomes active raises an exception. `False` gives the hints back to the platform |
| `Anchor` | `tanControl` | What the tooltip is placed against: the rectangle of the control, or the point of the mouse cursor (`tanCursor`), which is better for large controls such as a grid or a memo |
| `Animated` | `True` | The tooltip fades in. `False`: it appears at once |
| `AnimationDuration` | 120 | Milliseconds of the fade in |
| `AutoHideDelay` | 5000 | Milliseconds after which the tooltip hides itself while the mouse stays on the control |
| `MaxWidth` | 320 | The widest that the box goes, in logical pixels: the texts wrap |
| `Placement` | `tplAuto` | The side of the control: `tplAuto` is below it, or above if there is no room; `tplTop`, `tplBottom`, `tplLeft` and `tplRight` are tried first. The side changes anyway when the tooltip does not fit |
| `ShowArrow` | `True` | The box has an arrow that points to the control |
| `ShowDelay` | the platform | Milliseconds that the mouse stays on the control before the tooltip appears: on Windows the double click time, elsewhere 500 |
| `StyleLookup` | empty | The name of the style: empty is `S4YTooltipStyle` |

| Event | When |
|---|---|
| `OnBeforeShow` | Before the tooltip of a control appears: `ATitle` and `AText` can be changed, and `Allow` set to `False` shows nothing |

| Member | Meaning |
|---|---|
| `Hide` | Hides the tooltip |
| `ShowNow(AControl, ATitle, AText)` | Shows the tooltip of a control now, with no delay and with no need of a hint |
| `IsVisible` | True while the tooltip is on the screen |
| `SplitHint(AHint, ATitle, AText)` | Splits a hint into title and text, as the tooltip does |

## How it works

The tooltip takes `Application.OnHint`, which FMX calls when the mouse enters a control that has a hint (with `Application.Hint` set to the whole hint) and when it leaves it (with an empty hint), and passes the call on to the handler that was there. It finds the control under the mouse, waits `ShowDelay`, and shows the box in a layer over the form that the mouse goes through, so that the panels and the scroll boxes of the form do not cut it. It hides when the mouse leaves the control, after `AutoHideDelay`, and on Windows when a mouse button or Esc is pressed.

The native tooltip is turned off at every hint: on Windows with the message that deactivates the tooltip windows of the application. Turning the tooltip off (`Active` False, or freeing it) gives `Application.OnHint` back to the handler that was there, unless another one took it after the tooltip.

## Style

The default style is `S4YTooltipStyle`, linked into the package. A style of your own (in a `TStyleBook` of the form) with that name is used instead; it must then have all its parts, because the parts that it lacks do not take the values of the default style. Its parts:

| Part | Content |
|---|---|
| `background` | A `TCalloutRectangle`: it draws the box and the arrow. Its fill and stroke are the colors of the box, its `XRadius` and `YRadius` the corners, its `Padding` the space around the texts, its `CalloutLength` and `CalloutWidth` the size of the arrow |
| `title` | A `TText` with the font and the color of the title |
| `text` | A `TText` with the font and the color of the text |

The default styles follow the platforms: a light box with a border on Windows and macOS, a dark and rounder box on Android and iOS.

### Example: another look

Add a `TStyleBook` to the form (the property `StyleBook` of the form), open its editor and add a style named `S4YTooltipStyle`, or load a file with this content, which is the default style of Windows with a dark box, wider corners and a larger arrow:

```
object TStyleContainer
  object TLayout
    StyleName = 'S4YTooltipStyle'
    Align = Contents
    HitTest = False
    object TCalloutRectangle
      StyleName = 'background'
      CalloutLength = 8.000000000000000000
      CalloutWidth = 16.000000000000000000
      HitTest = False
      Padding.Left = 12.000000000000000000
      Padding.Top = 8.000000000000000000
      Padding.Right = 12.000000000000000000
      Padding.Bottom = 8.000000000000000000
      Fill.Color = xFF263238
      Stroke.Kind = None
      XRadius = 8.000000000000000000
      YRadius = 8.000000000000000000
    end
    object TText
      StyleName = 'title'
      HitTest = False
      Color = xFFFFFFFF
      Font.Size = 13.000000000000000000
      Font.Style = [fsBold]
      HorzTextAlign = Leading
      VertTextAlign = Leading
      WordWrap = True
    end
    object TText
      StyleName = 'text'
      HitTest = False
      Color = xFFCFD8DC
      Font.Size = 13.000000000000000000
      HorzTextAlign = Leading
      VertTextAlign = Leading
      WordWrap = True
    end
  end
end
```

## Platforms and limits

- **Windows**: complete. The native tooltip is turned off, and the tooltip hides when a mouse button or Esc is pressed.
- **macOS**: the tooltip shows, but the native one is not turned off yet, so both can appear; it is not verified on a Mac. The tooltip does not hide on a click, only when the mouse leaves the control and after `AutoHideDelay`.
- **Android and iOS**: there are no tooltips yet, because the platform has no hint with the finger (a long tap is to come).
- The tooltip shows the hints that come from the mouse (`Application.OnHint`): there is none for the control that has the focus with the keyboard.
- There is one tooltip for the application: its settings are valid for all the forms. A tooltip that the application shows with the `Hint` of the form itself (not of a control) is not supported.
- Text only: no HTML, no images.
