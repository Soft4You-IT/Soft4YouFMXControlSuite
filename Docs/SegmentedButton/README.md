# TS4YSegmentedButton for FireMonkey

![TS4YSegmentedButton](../Screenshots/segmentedbutton.png)

A segmented button: a row of segments joined together, for choosing one option, as a group of radio buttons, or more options, as a group of check boxes. It takes the place of a few radio buttons or of a combo box with three or four choices: the view of a list (*List*, *Grid*, *Map*), the period of a report (*Day*, *Week*, *Month*), the filter of a list (*All*, *Open*, *Done*), the format of a text (*Bold*, *Italic*, *Underline*).

- **One or more choices**: with `sbmSingle` one item is chosen (`ItemIndex`) and a thumb slides to it; with `sbmMultiple` each touch turns an item on or off (`Selected[Index]`).
- **Two variants**: `sbvTonal`, a gray track with a raised thumb under the chosen item, and `sbvOutlined`, a border with separators and the chosen item filled with the accent color.
- **Items**: each item has a text, an icon of an image list, a badge (a short text after the text, such as a count), a hint of its own, and can be disabled.
- **Width of the segments**: all as wide as the widest one, or each as wide as its content (`SegmentWidth`). With `AutoSize` the control follows the segments; with `Align` Top or Client, as on a phone, the segments divide the width.
- **Mouse, finger and keyboard**: the item is chosen when the button or the finger goes up on it; Tab enters the control with one stop, the arrow keys, Home and End move among the enabled items and Space chooses.
- **LiveBindings**: `ItemIndex` is the value that the links take and give, as the one of a list (see below).
- **Look from the style**: the colors, the corners, the font and the height come from a style `S4YSegmentedButtonStyle` for each platform (Windows, macOS, Android, iOS).

FireMonkey has no segmented control of its own, only the styles `segmentedbuttonleft`, `segmentedbuttonmiddle` and `segmentedbuttonright` for a row of `TSpeedButton`, which are laid out and kept in step by hand.

Unit: `Soft4You.FMX.Controls.SegmentedButton` (in `Sources\SegmentedButton`), with its types in `Soft4You.FMX.Controls.SegmentedButton.Types`.

## Installation

`TS4YSegmentedButton` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `SuiteD`: see the README in the root of the repository. It appears in the Tool Palette page **Soft4You FMX Controls Suite**.

Add the folder `Sources\SegmentedButton` to the Delphi library path to compile your own projects with the unit. The style is linked into the package (`{$R *.win.res}` or `*.mac.res` in the unit): the packages compile it from the `.rc` file into the folder `Resources`, which your projects need in the library path.

## Files

| File | Content |
|---|---|
| `Sources\SegmentedButton\Soft4You.FMX.Controls.SegmentedButton.pas` | The control, its items and their collection |
| `Sources\SegmentedButton\Soft4You.FMX.Controls.SegmentedButton.Types.pas` | The selection modes, the variants and the widths of the segments |
| `Sources\SegmentedButton\Soft4You.FMX.Controls.SegmentedButton.Register.pas` | Registration in the Tool Palette |
| `Sources\SegmentedButton\Soft4You.FMX.Controls.SegmentedButton.<Platform>.style` and `.rc` | The style `S4YSegmentedButtonStyle` for Windows, macOS, Android and iOS, and the resource script that links it |
| `Graphics\SegmentedButton` | Icon of the Tool Palette |
| `Tests\SegmentedButton` | DUnitX tests |

## Use

Drop the segmented button on the form and fill in `Items` in the Object Inspector: the editor of the collection adds the items, and each one has its `Text`, `Badge`, `ImageIndex`, `Hint`, `Enabled` and `Selected`. In code:

```delphi
// The period of a report: one choice
PeriodSegmented.Items.Clear;
PeriodSegmented.Items.Add('Day');
PeriodSegmented.Items.Add('Week');
PeriodSegmented.Items.Add('Month');
PeriodSegmented.ItemIndex := 1;
PeriodSegmented.OnChange := PeriodSegmentedChange;

procedure TForm1.PeriodSegmentedChange(Sender: TObject);
begin
  LoadReport(PeriodSegmented.ItemIndex);
end;

// The filter of a list, with the counts
FilterSegmented.Items.Add('All', '24');
FilterSegmented.Items.Add('Open', '9');
FilterSegmented.Items.Add('Done', '15');

// The format of a text: more choices
FormatSegmented.SelectionMode := sbmMultiple;
FormatSegmented.Selected[0] := True;   // Bold
FormatSegmented.Selected[2] := True;   // Underline
```

`OnChange` fires when the chosen items change, by the user or by the code; setting the value that is already there does not fire it. The `Tag` of each item is free for the application, for example the id of a record.

## Properties

| Property | Default | Meaning |
|---|---|---|
| `Items` | empty | The items, from left to right |
| `ItemIndex` | -1 | The index in `Items` of the chosen item, from 0, or of the first chosen one in `sbmMultiple`; -1 when no item is chosen. Setting it chooses that item and un-chooses the others, also an item that is disabled. It is not stored in the form: the `Selected` of the items is |
| `SelectionMode` | `sbmSingle` | `sbmSingle`: one item, as a group of radio buttons; the user cannot leave it without a choice, the code can with `ItemIndex` -1. `sbmMultiple`: any number of items, each one turned on and off by a touch. Going to `sbmSingle` keeps the first chosen item |
| `Variant` | `sbvTonal` | `sbvTonal`: a gray track with a raised thumb under the chosen item. `sbvOutlined`: a border with separators, and the chosen item filled with the accent color. In `sbmMultiple` the chosen items have a tint, in both variants |
| `SegmentWidth` | `sbwEqual` | `sbwEqual`: all the segments as wide as the widest one, or the width of the control divided among them. `sbwContent`: each one as wide as its content; when the control is wider the extra space is divided equally, when it is narrower the segments shrink in proportion |
| `AutoSize` | `True` | The size follows the segments: the width and the height with `Align` None, the height with Top and Bottom, the width with Left and Right. With the other aligns the size is the one that the align gives |
| `AnimationDuration` | 200 | Milliseconds that the thumb takes to slide to the chosen item. 0: no animation |
| `Images` | none | The image list of the icons of the items |
| `Hint`, `ShowHint` | | The hint of the control, shown on the items that have no hint of their own |

| Item property | Default | Meaning |
|---|---|---|
| `Text` | empty | The text of the segment. It can be empty, for a segment with only an icon |
| `Badge` | empty | A short text after the text, in a lighter color, such as a count ("Open 9") |
| `ImageIndex` | -1 | The icon in the `Images` of the control, before the text |
| `Hint` | empty | The hint shown when the mouse rests on the item. Empty: the `Hint` of the control |
| `Enabled` | `True` | False: the item is grayed out, and the user cannot choose it. The code can |
| `Selected` | `False` | True when the item is chosen. Choosing it, in `sbmSingle`, un-chooses the others |
| `Tag` | 0 | A value free for the application |

| Event | When |
|---|---|
| `OnChange` | The chosen items change, by the user or by the code |

| Member | Meaning |
|---|---|
| `Selected[Index]` | True when the item at the index `Index` is chosen; setting it chooses or un-chooses the item |
| `SelectedCount` | The number of the chosen items |
| `Items.Add(AText, ABadge)` | Adds an item with a text and, when it is not empty, a badge, and returns it |

## Mouse, finger and keyboard

The item is chosen when the button or the finger goes up on the same segment it went down on, as with a button: moving away before releasing cancels the choice. The segment under the mouse lights up, and more while the button is down; the finger has no light, which would stay after the touch. A disabled item does not react.

The control is one stop of Tab, as a group of radio buttons. When it gets the focus a ring marks the chosen item, or the first enabled one; Left and Up, Right and Down move the ring to the previous and the next enabled item, Home and End to the first and the last one. In `sbmSingle` the arrows choose at once; in `sbmMultiple` they only move the ring, and Space turns the item on or off.

## Hints

The `Hint` of an item is shown when the mouse rests on it, and the hint changes when the mouse moves to another item of the same control; an item without a hint shows the `Hint` of the control. As for every FireMonkey control, `ShowHint` must be True. The hints of the items also go through `Application.OnHint`, so that they work with [`TS4YTooltip`](../Tooltip/README.md).

## LiveBindings

The `ItemIndex` of the segmented button can be bound to a field of a dataset or of a list of objects with a link to a field (`TLinkControlToField`) or a quick binding: in the LiveBindings designer, drag the field onto the control. The control follows the protocol of the standard controls:

- the field, a whole number, gives the index of the item to choose (0 for the first one); a value that is not a number, or an index outside the items, leaves no item chosen;
- the choice of the user goes to the field at once when the link has `Track` on, else when the control loses the focus;
- the dataset goes into edit mode when the user chooses an item, and the choice is refused if the dataset cannot be edited.

In code:

```delphi
Link := TLinkControlToField.Create(Self);
Link.DataSource := BindSource;
Link.FieldName := 'Period';
Link.Control := PeriodSegmented;
Link.Track := True;
Link.Active := True;
```

The link gives and takes one index: in `sbmMultiple` it gives the index of the first chosen item.

## Style

The default style is `S4YSegmentedButtonStyle`, linked into the package. A style of your own (in a `TStyleBook`) with that name is used instead. The control draws the segments itself and reads the parts, which are hidden (`Visible = False`):

| Part | Content |
|---|---|
| `track` | A `TRectangle`: its fill is the gray track of `sbvTonal`, its `XRadius` the radius of the corners of the control, its height the height of the control with `AutoSize` |
| `thumb` | A `TRectangle`: its fill and its border are the ones of the thumb of `sbvTonal`; its `Margins.Left` is the space between the thumb and the track |
| `border` | A `TRectangle`: its stroke is the border and the separators of `sbvOutlined` |
| `text` | A `TText`: its font is the one of the items, its color the color of the items not chosen, and its `Margins.Left` the space at the sides of the content of a segment |
| `icon` | A `TRectangle`: its width is the size of the icons |
| `focus` | A `TRectangle`: its stroke is the ring of the focus |
| `accentcolor`, `accenttextcolor` | Rectangles whose fill is the color of the chosen item in `sbvOutlined` and the color of its text |
| `selectedtextcolor` | The color of the text of the chosen item in `sbvTonal` |
| `tintcolor`, `tinttextcolor` | The tint of the chosen items in `sbmMultiple` and the color of their text |
| `hovercolor` | The light of the segment under the mouse, a transparent color laid over the segment |
| `disabledtextcolor` | The color of the text of a disabled item |

A part that is missing takes the value of the unit, the one of the Windows style. The default styles follow the platform: the colors of Fluent with a height of 32 and corners of 4 on Windows, the ones of Apple on macOS (28 high) and iOS (32 high), the ones of Material 3 on Android, 40 high with round ends.

## Limits

- The thumb cannot be dragged with the finger, as on iOS: the item is chosen by a touch.
- The text of a segment stays on one line: a segment narrower than its content shortens the text, which ends with an ellipsis.
- The badge is a text in a lighter color, not a colored bubble: for a counter over a control use [`TS4YBadge`](../Badge/README.md).
- The link of the LiveBindings carries one index; the choices of `sbmMultiple` are read and set by the code with `Selected[Index]`.
