# TS4YToast for FireMonkey

![TS4YToast](../Screenshots/toast.png)

A toast: a short text message that appears over the form, stays for a few seconds and goes away by itself, for example *Saved* or *Copied to the clipboard*. The component is not visual: you drop it on the form and call `Show`.

- **Stack and queue**: the messages that arrive together are stacked from the edge of the position, up to `MaxVisible`; the others wait for a place and appear when one goes.
- **Position**: `Position` chooses top, center or bottom of the form, centered, or the top right or bottom right corner, as the notifications of a desktop. `tpAuto` (the default) means the bottom and centered on a phone and the bottom right on a desktop.
- **Time**: `Duration` is the milliseconds that a toast stays. On a desktop the time does not run while the mouse is over the toast (`PauseOnHover`). A tap or a click closes it. A duration of 0 keeps it until it is tapped or `CloseAll` is called.
- **Text**: at most three lines, then the text is cut with an ellipsis.
- **Animation**: the toast fades in while it slides from the edge to its place, and fades out; the others move to fill the place that it leaves (`AnimationDuration`, 0 for none).
- **Look**: a style `S4YToastStyle` for each platform, with the parts `background` and `message`.

Unit: `Soft4You.FMX.Controls.Toast` (in `Sources\Toast`).

## Installation

`TS4YToast` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `SuiteD`: see the README in the root of the repository. It appears in the Tool Palette page **Soft4You FMX Controls Suite**.

Add the folder `Sources\Toast` to the Delphi library path to compile your own projects with the unit. The style is linked into the package (`{$R ...win.res}` or `...mac.res` in the unit `Soft4You.FMX.Controls.Toast.Engine`): the packages compile it from the `.rc` file into the folder `Resources`, which your projects need in the library path.

## Files

| File | Content |
|---|---|
| `Sources\Toast\Soft4You.FMX.Controls.Toast.pas` | The component `TS4YToast` |
| `Sources\Toast\Soft4You.FMX.Controls.Toast.Engine.pas` | The layer over the form, the view of a toast and its animations (internal) |
| `Sources\Toast\Soft4You.FMX.Controls.Toast.Queue.pas` | The queue of the messages and their time, without user interface (internal) |
| `Sources\Toast\Soft4You.FMX.Controls.Toast.Types.pas` | The type `TS4YToastPosition` |
| `Sources\Toast\Soft4You.FMX.Controls.Toast.Register.pas` | Registration in the Tool Palette |
| `Sources\Toast\Soft4You.FMX.Controls.Toast.<Platform>.style` and `.rc` | The style `S4YToastStyle` for Windows, macOS, Android and iOS, and the resource script that links it |
| `Graphics\Toast` | Icon of the Tool Palette |
| `Tests\Toast` | DUnitX tests |

## Use

```delphi
// A toast component on the form
Toast.Show('Saved');
Toast.Show('The file is on the desktop', 6000);

// Without a component on the form: the active form, or the main form
TS4YToast.Notify('Copied to the clipboard');
```

`Show` puts the message over the form that owns the component; if the owner is not a form (a data module, for example), over the active form, or the main form. `Notify` is a class procedure for the places where there is no component: it creates one on the active form (or the main form) the first time and keeps it until the form goes. The toast is drawn by the form, so it moves and resizes with it. `Show` does nothing at design time.

## Properties

| Property | Default | Meaning |
|---|---|---|
| `Position` | `tpAuto` | Where the toasts appear |
| `Duration` | 3000 | Milliseconds that a toast stays. 0 or less: until it is tapped |
| `MaxVisible` | 0 | How many toasts are visible together. 0: 3 on a desktop, 1 on a phone |
| `Width` | 0 | Width of a toast. 0: 360 on a desktop, the width of the form on a phone (up to 560), without the margins |
| `Margin` | 16 | Space between the toasts and the edges of the form |
| `Spacing` | 8 | Space between two toasts |
| `AnimationDuration` | 200 | Milliseconds of the animations. 0: none |
| `PauseOnHover` | `True` | The time does not run while the mouse is over a toast |
| `UseNativeOnAndroid` | `False` | On Android, `Show` uses the toast of the system instead of the one of the form (see below); it does nothing on the other platforms |

| Event | When |
|---|---|
| `OnClose` | A toast has gone: it expired, it was tapped or `CloseAll` was called. It tells the message |

| Method | Meaning |
|---|---|
| `Show(AMessage, ADuration = -1)` | Shows a message. -1 uses `Duration` |
| `CloseAll` | Closes the visible toasts and forgets the ones that wait |
| `Notify(AMessage, ADuration = -1)` | Class procedure: shows a message on the active form, with the default settings |

## Style

The default style is `S4YToastStyle`, linked into the package. A style of your own (in a `TStyleBook`) with that name is used instead. Its parts:

| Part | Content |
|---|---|
| `background` | The box of the toast (a `TRectangle`, with the color and the rounded corners) |
| `message` | The text (a `TText`). Its font, its wrap and its margins give the look and the height of the toast: the margins are the space between the text and the edge of the box |

## The toast of Android

With `UseNativeOnAndroid = True`, on Android `Show` calls `Toast.makeText` of the system: a text of 2 seconds (`Duration` up to 2500 ms) or 3.5 seconds (longer, or 0), drawn by Android. The system toast is seen when the application is in the background, it is over the native dialogs, and the screen readers read it. In exchange it has no position, stack, queue, width, animation or tap (the system decides), `CloseAll` does not close it and `OnClose` is not fired. The application is not told when the application goes to the background: the choice is made by the property, not by the state of the application.

## Limits

- The toast belongs to the form: when the application is in the background nobody sees it, and the native dialogs of the system (the `TDialogService` ones on a phone) are drawn over it. On Android `UseNativeOnAndroid` avoids both, with the limits above.
- On Android and iOS the toast is placed in the area of the form, over the virtual keyboard when it is open. If the form extends under the status bar or the navigation bar of the system, increase `Margin` to keep the toast out of them.
- There is no sound or announcement for the screen readers. For a message that TalkBack reads see `TS4YSnackbar`, and for a message with an action too.
