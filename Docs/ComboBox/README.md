# TS4YComboBox for FireMonkey

A `TComboBox` that the user cannot change when it is read only, and when the binding it belongs to does not allow editing.

The RTL `TComboBox` has no `ReadOnly` property and, depending on the Delphi version, does not check the link before changing the value: the mouse wheel (before Delphi 13.1), the click that opens the drop down and the choice inside it change the value, and through the binding the model, even when the view is not in edit mode. `TS4YComboBox` blocks every action of the user that would change the value.

Unit: `Soft4You.FMX.Controls.ComboBox`.

## Installation

`TS4YComboBox` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `Soft4You.FMX.Controls.SuiteD`. See the [README](../../README.md) of the repository.

Add the folder `Sources\ComboBox` to the Delphi library path to compile your own projects with the unit.

## Files

| File | Content |
|---|---|
| `Sources\ComboBox\Soft4You.FMX.Controls.ComboBox.pas` | `TS4YComboBox` |
| `Sources\ComboBox\Soft4You.FMX.Controls.ComboBox.Register.pas` | Registration of the control in the Tool Palette (design time) |
| `Graphics\ComboBox\TS4YComboBox.svg` | Vector master of the icon of the Tool Palette |
| `Graphics\ComboBox\TS4YComboBox.bmp`, `ComboBoxDesign.rc` | Icon of the Tool Palette (24x24 bitmap) and the resource script that links it |

## What it blocks

The user cannot change the value when `ReadOnly` is `True`, or when the control is bound to a link that does not allow editing: a `TLinkControlToField` or a `TLinkFillControlToField` of a view that is not in edit mode (the link refuses the edit, or says that it is read only). Then:

| Action | Result |
|---|---|
| Mouse wheel | Nothing happens and the wheel is not handled, so that it goes to the parent, which can scroll |
| Click or key that opens the drop down | The drop down does not open; one that is already open can always be closed |
| Characters and navigation keys (`Home`, `End`, the arrows, `Page Up`, `Page Down`) | Consumed, the value does not change |
| `Tab`, `Esc`, `Enter` | Not touched |

The value can still be changed by code and by the binding itself (`ItemIndex`). At design time the control is always usable.

| Property | Meaning |
|---|---|
| `ReadOnly` | The user cannot change the value. Setting it to `True` closes an open drop down. The default is `False` |

## Style

The default style is `S4YComboBoxstyle`; when the style book has no style with that name, FMX uses the one of the `TComboBox`, so that a style of its own can be added to the style book at any time.

## Tests

`Tests\ComboBox` has DUnitX tests of the wheel, the keys, the drop down and the behavior with a link that is, or is not, in edit mode.
