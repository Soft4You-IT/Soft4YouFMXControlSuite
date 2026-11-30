# TS4YSnackbar for FireMonkey

![TS4YSnackbar](../Screenshots/snackbar.png)

A snackbar: a message over the form with a kind (information, success, warning, danger) that gives it an icon and a color, and an optional action such as *Undo*. It is the sibling of [`TS4YToast`](../Toast/README.md), which shows only a text; the snackbar adds what a message needs when the user has to react to it. The component is not visual: you drop it on the form and call `Show`.

- **Kinds**: `sbkInformation`, `sbkSuccess`, `sbkWarning`, `sbkDanger`. Each has an icon, drawn as a path, and a colored bar on the left. The colors and the icons can be changed in the style.
- **Action**: a text button (*Undo*, *Retry*, *Open*). Pressing it runs your code, fires `OnAction` and closes the message.
- **Id**: `Show` returns a number that identifies the message. `Close(Id)` closes it, also while it still waits for a place.
- **Reason of the close**: `OnClose` tells the id and why the message has gone: its time was over, the user closed it, the user pressed the action, or the code closed it.
- **Close**: a tap or a click on the message closes it; on a desktop there is also a close button; on a phone the message can be dragged sideways (beyond 40 percent of its width it goes away, else it goes back to its place).
- **Stack and queue**, **position**, **animation**, **time that stops under the mouse**: as in the toast (`MaxVisible`, `Position`, `AnimationDuration`, `PauseOnHover`).
- **Screen readers**: on Android the message is announced to TalkBack when it appears.

Unit: `Soft4You.FMX.Controls.Snackbar` (in `Sources\Snackbar`). It uses the layer and the queue of `Sources\Toast`.

## Installation

`TS4YSnackbar` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `SuiteD`: see the README in the root of the repository. It appears in the Tool Palette page **Soft4You FMX Controls Suite**.

Add the folders `Sources\Snackbar` and `Sources\Toast` to the Delphi library path to compile your own projects with the units. The style is linked into the package (`{$R ...win.res}` or `...mac.res` in the unit `Soft4You.FMX.Controls.Snackbar.View`): the packages compile it from the `.rc` file into the folder `Resources`, which your projects need in the library path.

## Files

| File | Content |
|---|---|
| `Sources\Snackbar\Soft4You.FMX.Controls.Snackbar.pas` | The component `TS4YSnackbar` |
| `Sources\Snackbar\Soft4You.FMX.Controls.Snackbar.View.pas` | The message of the queue with its kind and action, and the view with the swipe (internal) |
| `Sources\Snackbar\Soft4You.FMX.Controls.Snackbar.Types.pas` | The types `TS4YSnackbarKind` and `TS4YSnackbarCloseButton` |
| `Sources\Snackbar\Soft4You.FMX.Controls.Snackbar.Register.pas` | Registration in the Tool Palette |
| `Sources\Snackbar\Soft4You.FMX.Controls.Snackbar.<Platform>.style` and `.rc` | The style `S4YSnackbarStyle` for Windows, macOS, Android and iOS, and the resource script that links it |
| `Graphics\Snackbar` | Icon of the Tool Palette |
| `Tests\Snackbar` | DUnitX tests |

## Use

```delphi
// A message
Snackbar.Show('Settings saved', sbkSuccess);

// A message with an action: the code runs when the user presses "Undo"
Snackbar.Show('Customer deleted', sbkWarning, -1, 'Undo',
  procedure
  begin
    RestoreCustomer;
  end);

// A message that stays until the work is done, and is closed by the code
FSavingId := Snackbar.Show('Saving...', sbkInformation, 0);
// ...
Snackbar.Close(FSavingId);

// Without a component on the form: the active form, or the main form
TS4YSnackbar.Notify('Connection lost', sbkDanger);
```

`Show` puts the message over the form that owns the component; if the owner is not a form, over the active form, or the main form. It returns the **id** of the message, a number from 1 that is unique in the application (it comes from a counter shared by all the snackbars and toasts), or 0 when nothing is shown (at design time, or when there is no form). `Close` ignores an id that is not in the queue, also one that has already gone.

The duration is in milliseconds: -1 (the default) uses `Duration`, 0 keeps the message until it is closed (the user taps it or the code calls `Close`). With an action the user needs time to read: `Duration` is 4000 by default.

## Properties

| Property | Default | Meaning |
|---|---|---|
| `Position` | `tpAuto` | Where the messages appear: automatic (bottom and centered on a phone, bottom right on a desktop), top, center, bottom, top right, bottom right |
| `Duration` | 4000 | Milliseconds that a message stays. 0 or less: until it is closed |
| `MaxVisible` | 0 | How many messages are visible together. 0: 3 on a desktop, 1 on a phone |
| `Width` | 0 | Width of a message. 0: 360 on a desktop, the width of the form on a phone (up to 560), without the margins |
| `Margin` | 16 | Space between the messages and the edges of the form |
| `Spacing` | 8 | Space between two messages |
| `AnimationDuration` | 200 | Milliseconds of the animations. 0: none |
| `PauseOnHover` | `True` | The time does not run while the mouse is over a message |
| `CloseButton` | `sbcAuto` | The close button: automatic (shown on a desktop, not on a phone), always shown, never shown |

| Event | When |
|---|---|
| `OnAction(Sender, Id)` | The user pressed the action of a message, after your code ran. The message closes afterwards |
| `OnClose(Sender, Id, Reason)` | A message has gone. `Reason`: `tcrTimeout` (its time was over), `tcrDismissed` (the user tapped it, pressed the close button or dragged it away), `tcrAction` (the user pressed the action), `tcrCommand` (`Close` or `CloseAll`) |

| Method | Meaning |
|---|---|
| `Show(AMessage, AKind, ADuration, AActionText, AAction): Integer` | Shows a message and returns its id |
| `Close(AId)` | Closes a message: a visible one with its animation, one that waits at once. `OnClose` tells `tcrCommand` |
| `CloseAll` | Closes the visible messages and forgets the ones that wait (these do not fire `OnClose`) |
| `Notify(...)`: `Integer` | Class function: the same as `Show` on the active form, with the default settings |

## Style

The default style is `S4YSnackbarStyle`, linked into the package. A style of your own (in a `TStyleBook`) with that name is used instead. Its parts:

| Part | Content |
|---|---|
| `background` | The box of the message (a `TRectangle`, with the color and the rounded corners) |
| `accent` | The bar on the left, which takes the color of the kind (a `TRectangle`) |
| `icon` | The icon of the kind (a `TPath`, which takes the color of the kind) |
| `message` | The text (a `TText`). Its font, its wrap and its margins give the look and the height of the message |
| `actionbutton` | The action button, a layout with the text `actiontext` inside it. It is shown only when the message has an action; its width follows the text |
| `closebutton` | The close button, a layout with the path `closeicon` inside it |
| `infocolor`, `successcolor`, `warningcolor`, `dangercolor` | Hidden rectangles (`Visible = False`) whose fill is the color of each kind |
| `infoicon`, `successicon`, `warningicon`, `dangericon` | Hidden paths whose data is the icon of each kind. They are optional: without them the message uses the icons of the unit |

The layout is made by the style: the parts on the left (`accent`, `icon`) and on the right (`closebutton`, `actionbutton`) take their width, and the message takes what is left; the height of the message follows its text, at least 48, up to three lines.

## Limits

- The snackbar belongs to the form: when the application is in the background nobody sees it, and the native dialogs of the system are drawn over it. Use the system toast of `TS4YToast.UseNativeOnAndroid` for a text that must be seen in the background.
- On Android and iOS the snackbar is placed in the area of the form, over the virtual keyboard when it is open. If the form extends under the status bar or the navigation bar of the system, increase `Margin`.
- The screen readers: TalkBack reads the message on Android. VoiceOver (iOS) does not announce it yet.
