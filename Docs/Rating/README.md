# TS4YRating for FireMonkey

![TS4YRating](../Screenshots/rating.png)

A rating: a row of stars that shows a value or lets the user choose it, for the stars of a review, the level of a skill or the grade of a product.

- **Any decimals**: `Value` goes from 0 to `MaxValue` and can have decimals (4.3): the last star that has a part of the value is filled in proportion. A value set by the code is never rounded.
- **Choice of the user**: `Step` is how the user chooses the value: 1 whole stars, 0.5 half stars, 0.1 tenths, 0 any value, following the pointer exactly.
- **Smooth fill**: when the value changes the stars fill (or empty) smoothly, one after the other, up to the new value (`Animated`, `AnimationDuration`).
- **Mouse, finger and keyboard**: with the mouse the stars up to the pointer show a preview before the click; on a phone the finger chooses by tapping and by dragging over the stars; the arrow keys, Home, End and the digits change the value. Touching again the value that is already chosen clears it (`AllowClear`).
- **Read only**: `ReadOnly` shows the value without mouse, touch, keyboard or focus.
- **LiveBindings**: `Value` is the value that the links take and give, as the one of a track bar (see below).
- **Look from the style**: the shape of the star, its size and the colors come from a style `S4YRatingStyle` for each platform; another path in the style gives another shape, for example a heart.

Unit: `Soft4You.FMX.Controls.Rating` (in `Sources\Rating`).

## Installation

`TS4YRating` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `SuiteD`: see the README in the root of the repository. It appears in the Tool Palette page **Soft4You FMX Controls Suite**.

Add the folder `Sources\Rating` to the Delphi library path to compile your own projects with the unit. The style is linked into the package (`{$R *.win.res}` or `*.mac.res` in the unit): the packages compile it from the `.rc` file into the folder `Resources`, which your projects need in the library path.

## Files

| File | Content |
|---|---|
| `Sources\Rating\Soft4You.FMX.Controls.Rating.pas` | The control |
| `Sources\Rating\Soft4You.FMX.Controls.Rating.Register.pas` | Registration in the Tool Palette |
| `Sources\Rating\Soft4You.FMX.Controls.Rating.<Platform>.style` and `.rc` | The style `S4YRatingStyle` for Windows, macOS, Android and iOS, and the resource script that links it |
| `Graphics\Rating` | Icon of the Tool Palette |
| `Tests\Rating` | DUnitX tests |

## Use

```delphi
// A rating that the user chooses, in half stars
Rating.Step := 0.5;
Rating.OnChange := RatingChange;

procedure TForm1.RatingChange(Sender: TObject);
begin
  Label1.Text := FormatFloat('0.#', Rating.Value);
end;

// The average of a product, only shown
ProductRating.ReadOnly := True;
ProductRating.Value := 4.3;   // four stars and three tenths of the fifth
```

## Properties

| Property | Default | Meaning |
|---|---|---|
| `Value` | 0 | The value, from 0 to `MaxValue`, with any decimals |
| `MaxValue` | 5 | How many stars, from 1 to 20. Lowering it lowers a `Value` that is above it |
| `Step` | 1 | How the user chooses the value: 1, 0.5, 0.1, or 0 for any value. It does not round a `Value` set by the code. With the arrow keys, 0 means a step of 0.1 |
| `ReadOnly` | `False` | Only shows the value: no mouse, touch, keyboard or focus |
| `AllowClear` | `True` | Touching again the chosen value clears it (the value becomes 0), so that the user can say "not rated" |
| `Animated` | `True` | `False`: the stars change at once when the value changes, whatever `AnimationDuration` |
| `AnimationDuration` | 200 | Milliseconds that the stars take to fill when the value changes. 0: no animation. While the user drags, the value follows the pointer with no delay |
| `StarSize` | 0 | The size of a star. 0: the one of the style (22, and larger on a phone) |
| `Spacing` | 4 | The space between two stars |
| `AutoSize` | `True` | The size follows the stars (the width, and the height with Align None, Top or Bottom, as far as the Align allows) |
| `FilledColor`, `EmptyColor` | Null | The colors of the filled and of the empty part, instead of the ones of the style |

| Event | When |
|---|---|
| `OnChange` | The value changes, by the user or by the code. While the user drags it fires at every change |

| Member | Meaning |
|---|---|
| `DisplayValue` | The value that the stars show now, which goes from the old value to the new one while the animation runs |

## LiveBindings

The `Value` of the rating can be bound to a field of a dataset or of a list of objects, with a link to a field (`TLinkControlToField`) or a quick binding: in the LiveBindings designer, drag the field onto the rating. The control follows the protocol of the standard controls:

- the field gives the value to the rating, and the rating shows the value of the current record; a value that comes from the link is not sent back;
- the change of the user goes to the field at once when the link has `Track` on, else when the rating loses the focus;
- the dataset goes into edit mode when the user changes the value (and the change is refused if the dataset cannot be edited), as with the other controls.

In code:

```delphi
Link := TLinkControlToField.Create(Self);
Link.DataSource := BindSource;
Link.FieldName := 'Stars';
Link.Control := Rating;
Link.Track := True;
Link.Active := True;
```

The animation and the steps work as without a link; with a `Step` of 1 and a field with decimals the rating shows the decimals and the user chooses whole stars.

## Keyboard

The control needs the focus (Tab, or a click). Left and Down take `Step` from the value, Right and Up add it; Home clears the value, End gives the maximum, and a digit from 0 to 9 sets it (the maximum, if the digit is higher).

## Style

The default style is `S4YRatingStyle`, linked into the package. A style of your own (in a `TStyleBook`) with that name is used instead. Its parts:

| Part | Content |
|---|---|
| `star` | A `TPath` with the shape of the star. Its data give the shape and its width the default size of a star. It is not shown: the control draws the stars itself. Without it the control uses its own star |
| `emptycolor`, `filledcolor`, `hovercolor` | Hidden rectangles whose fill is the color of the empty part, of the filled part and of the preview of the mouse |
| `focus` | The frame around the stars when the control has the focus |

To change the shape of the stars, copy the style and put another path in the part `star`: the control scales it to the size of the star.

The part `focus` is a rectangle that the control shows around the stars while it has the focus (with Tab, or after a click) and hides when it loses it. The default style draws, for each platform, a frame of 2 pixels in the accent color of the platform, 3 pixels outside the stars. The control reads nothing from the part: color, thickness, corners and distance are the ones of the style.

### Example: another look for the focus

Add a `TStyleBook` to the form (the property `StyleBook` of the form), open its editor and add a style named `S4YRatingStyle`, or load a file with this content, which is the part `focus` of the default style with a thicker dashed orange frame, farther from the stars:

```
object TStyleContainer
  object TLayout
    StyleName = 'S4YRatingStyle'
    Align = Contents
    HitTest = False
    object TRectangle
      StyleName = 'focus'
      Align = Contents
      HitTest = False
      Margins.Left = -5
      Margins.Top = -5
      Margins.Right = -5
      Margins.Bottom = -5
      Visible = False
      Fill.Kind = None
      Stroke.Color = xFFE8590C
      Stroke.Thickness = 3
      Stroke.Dash = Dash
      XRadius = 8
      YRadius = 8
    end
  end
end
```

A style of your own replaces the default one as a whole: the parts that it does not have (here `star`, `emptycolor`, `filledcolor` and `hovercolor`) take the values of the unit, which are not the ones of the style of the platform. To change only the focus and keep the rest, start from the default style (`Sources\Rating\Soft4You.FMX.Controls.Rating.<Platform>.style`) and change in it the part `focus`.

## Limits

- The control draws all the stars with the same shape and the size of a single star; it has no text. The value and the number of reviews next to the stars are put with labels.
- The preview of the mouse is not shown on a phone, where the finger does not hover.
