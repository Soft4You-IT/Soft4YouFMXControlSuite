# TS4YAlert for FireMonkey

![TS4YAlert](../Screenshots/alert.png)

An alert: a message inside the page, with an icon and a color for its kind (information, success, warning, danger), a title, an action button and a close button. It stays until the user or the code closes it. Unlike [`TS4YToast`](../Toast/README.md) and [`TS4YSnackbar`](../Snackbar/README.md), which appear over the form and go away by themselves, the alert is a control of the form: with `Align` Top it moves the content below when it appears and when it closes, as the bar of an update, an offline mode or a license that expires.

- **Kinds**: `akInformation`, `akSuccess`, `akWarning`, `akDanger`. Each has an icon, drawn as a path, and a color; both can be changed in the style.
- **Two variants**: `avTonal`, a light tint of the color of the kind with a border, and dark text; `avFilled`, the background in the color of the kind, with white text and icon.
- **Title and message**: the title is in bold above the message, and can be left empty; the message wraps on more lines, and the height follows the text (`AutoHeight`).
- **Action**: a text button (*Restart*, *Retry*, *Details*) that fires `OnAction`. It is at the right of the text, or below it when the alert is narrow (`ActionPosition`), so that the text keeps its room on a phone.
- **Close**: with `Closable` a cross at the right closes the alert; `Close` closes it from the code. `OnClose` can keep it. The height goes to zero with an animation, and the content below moves up with it.
- **Look from the style**: the colors, the corners, the fonts and the icons come from a style `S4YAlertStyle` for each platform (Windows, macOS, Android, iOS).

Unit: `Soft4You.FMX.Controls.Alert` (in `Sources\Alert`), with its types in `Soft4You.FMX.Controls.Alert.Types`.

## Installation

`TS4YAlert` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `SuiteD`: see the README in the root of the repository. It appears in the Tool Palette page **Soft4You FMX Controls Suite**.

Add the folder `Sources\Alert` to the Delphi library path to compile your own projects with the unit. The style is linked into the package (`{$R *.win.res}` or `*.mac.res` in the unit): the packages compile it from the `.rc` file into the folder `Resources`, which your projects need in the library path.

## Files

| File | Content |
|---|---|
| `Sources\Alert\Soft4You.FMX.Controls.Alert.pas` | The control |
| `Sources\Alert\Soft4You.FMX.Controls.Alert.Types.pas` | The kinds, the variants, the positions of the action and the type of `OnClose` |
| `Sources\Alert\Soft4You.FMX.Controls.Alert.Register.pas` | Registration in the Tool Palette |
| `Sources\Alert\Soft4You.FMX.Controls.Alert.<Platform>.style` and `.rc` | The style `S4YAlertStyle` for Windows, macOS, Android and iOS, and the resource script that links it |
| `Graphics\Alert` | Icon of the Tool Palette |
| `Tests\Alert` | DUnitX tests |

## Use

Drop the alert on the form, set `Align` to Top (or put it in a layout or a scroll box with the other controls) and fill in `Title`, `Text` and `Kind` in the Object Inspector. In code:

```delphi
// A warning with an action and a close button
UpdateAlert.Kind := akWarning;
UpdateAlert.Title := 'Storage almost full';
UpdateAlert.Text := '92% of the space is used. Old attachments can be archived.';
UpdateAlert.ActionText := 'Archive';
UpdateAlert.Closable := True;
UpdateAlert.OnAction := UpdateAlertAction;
UpdateAlert.Visible := True;

procedure TForm1.UpdateAlertAction(Sender: TObject);
begin
  ArchiveAttachments;
  UpdateAlert.Close;
end;

// An alert that the user cannot close while the application is offline
procedure TForm1.OfflineAlertClose(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := IsOnline;
end;
```

The action does not close the alert: call `Close` in `OnAction` when the action ends what the alert says. A closed alert is only invisible: setting `Visible` to True shows it again, with the height it had.

## Properties

| Property | Default | Meaning |
|---|---|---|
| `Kind` | `akInformation` | What the alert says: it gives the icon and the color |
| `Variant` | `avTonal` | `avTonal`: a light tint of the color of the kind, with a border. `avFilled`: the background in that color, with white text, icon and buttons |
| `Title` | empty | The title, in bold above the message. Empty: only the message |
| `Text` | empty | The message. It wraps on more lines |
| `ActionText` | empty | The text of the action button. Empty: no action button |
| `ActionPosition` | `apAuto` | `apRight`: the action at the right of the text. `apBelow`: below the text, aligned to its right edge. `apAuto`: at the right, and below when it would leave less than 240 pixels to the text |
| `Closable` | `False` | A close button, a cross, at the right |
| `ShowIcon` | `True` | The icon of the kind at the left |
| `AutoHeight` | `True` | The height follows the title, the message and the action. It works with `Align` None, Top, Bottom, MostTop and MostBottom; with the other aligns the height is the one that the align gives |
| `AnimationDuration` | 200 | Milliseconds that the height takes to go to zero when the alert closes. 0: it disappears at once |

| Event | When |
|---|---|
| `OnAction` | The user presses the action button |
| `OnClose` | The alert is about to close, by the close button or by `Close`. Setting `CanClose` to False keeps it |

| Member | Meaning |
|---|---|
| `Close` | Fires `OnClose`, then closes the alert with the animation. It does nothing while the alert is closing or is invisible |
| `Closing` | True while the animation of the closing runs |

## Style

The default style is `S4YAlertStyle`, linked into the package. A style of your own (in a `TStyleBook`) with that name is used instead. Its parts:

| Part | Content |
|---|---|
| `background` | The box of the alert (a `TRectangle`, with the rounded corners). Its fill is the base of the tonal variant: the control mixes it with the color of the kind for the tint and the border |
| `icon` | The icon of the kind (a `TPath`, which takes the color of the kind). Its size gives the size of the icon |
| `title` | The title (a `TText`). Its font gives the look of the title, its color the color of the title in the tonal variant |
| `message` | The message (a `TText`, with `WordWrap`). Its font gives the look of the message, its color the color of the message in the tonal variant |
| `actionbutton` | The action button, a layout with the text `actiontext` inside it. Its height is the one of the style, its width follows the text |
| `closebutton` | The close button, a layout with the path `closeicon` inside it; the color of `closeicon` is the color of the cross in the tonal variant |
| `infocolor`, `successcolor`, `warningcolor`, `dangercolor` | Hidden rectangles (`Visible = False`) whose fill is the color of each kind |
| `infoicon`, `successicon`, `warningicon`, `dangericon` | Hidden paths whose data is the icon of each kind. They are optional: without them the alert uses the icons of the unit, the same as the ones of the snackbar |

The control places the parts itself: the icon at the left, the close button at the right, the title and the message between them, the action at the right or below; the icon, the action at the right and the close button are centered on the first line of the text. The default styles follow the platform: the colors of Fluent with corners of 6 on Windows, the ones of Apple on macOS and iOS, the ones of Material on Android, with larger corners and fonts on the phones.

## Limits

- The alert has no time: it stays until it is closed. For a message that goes away by itself, use the toast or the snackbar.
- The action button is a text, without an icon, and the alert has one action only.
- The close animation changes the height: with an `Align` that fixes the height (Client, Left, Right, Contents...) the alert does not shrink and disappears at the end of the animation.
- FireMonkey places the controls with `Align` Top in the order of their vertical position. When an alert closes, the controls below move up; if the next control has a smaller `Margins.Top` than the alert, it ends up above the place of the alert, and the alert shown again comes after it. Give the space between the alerts with `Margins.Bottom`, or with equal top margins, so that a closed alert comes back in its place.
