# TS4YButton for FireMonkey

A button that is both a `TButton` and a `TSpeedButton`, and that can be put inside a `TEdit`.

| From | What `TS4YButton` has |
|---|---|
| `TButton` | The focus, the keys `Default` (Enter) and `Cancel` (Esc), `ModalResult`, the images, and the tint of the icon |
| `TSpeedButton` | The toggle (`StaysPressed`, `IsPressed`, `IsChecked`) and the groups of buttons that release each other (`GroupName`), also with the buttons that are `TSpeedButton`; an action gives it `Checked` and `GroupIndex` |
| `TEditButton` | It implements `IEditControl`, so that an edit takes it as one of its buttons |

Unit: `Soft4You.FMX.Controls.Button`.

## Installation

`TS4YButton` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `Soft4You.FMX.Controls.SuiteD`. See the [README](../../README.md) of the repository.

Add the folder `Sources\Button` to the Delphi library path to compile your own projects with the unit.

## Files

| File | Content |
|---|---|
| `Sources\Button\Soft4You.FMX.Controls.Button.pas` | `TS4YButton` |
| `Sources\Button\Soft4You.FMX.Controls.Button.Register.pas` | Registration of the control in the Tool Palette (design time) |
| `Graphics\Button\TS4YButton.svg` | Vector master of the icon of the Tool Palette |
| `Graphics\Button\TS4YButton.bmp`, `ButtonDesign.rc` | Icon of the Tool Palette (24x24 bitmap) and the resource script that links it |

## Toggle and group

With `StaysPressed` the button stays down after a click, and `IsChecked` (the same as `IsPressed`) tells if it is down. Without `StaysPressed` the button is a normal button, and `IsChecked` and `IsPressed` do nothing.

The buttons with the same `GroupName`, in the same form, behave as radio buttons: putting one down releases the others, and a click on the one that is down keeps it down. The group is shared with the `TSpeedButton`, so that the two kinds of buttons can be in the same group. Buttons without a group toggle on their own.

The space key toggles the button and clicks it, as the mouse does.

A button linked to an action takes `Checked` and `GroupIndex` from it, and gives the state back to it. `GroupName` is then a number.

## Default and Cancel

`Default` makes the Enter key of the form click the button, `Cancel` does the same with Esc. A button with `Default` or `Cancel` is not a toggle: setting one of them turns off `StaysPressed` and clears the group. And the other way: turning on `StaysPressed` turns off `Default`, `Cancel` and `ModalResult`. In the designer, giving a group to a button makes it a toggle.

## In a TEdit

The `TEdit` takes as its own buttons the controls that implement `IEditControl`: it moves them into its buttons container, beside the text, and keeps them inside the frame. `TS4YButton` does, so it can be put inside an edit with an image, an action and a style, for instance a button of an edit that opens a dialog to choose the value.

A button inside an edit usually has `CanFocus = False` and `CanParentFocus = True`. The container of the edit stops `CanParentFocus`, so that the focus would not reach the edit; `TS4YButton` gives the focus to the edit when it is clicked.

## Properties

| Property | Meaning |
|---|---|
| `StaysPressed` | The button is a toggle. The default is `False` |
| `IsChecked`, `IsPressed` | The toggle is down. They need `StaysPressed` |
| `GroupName` | The group of toggle buttons that release each other. It works with `StaysPressed` |
| `Default`, `Cancel` | The Enter and Esc keys click the button. The default is `False` |
| `DisableFocusEffectOnClick` | The click of the mouse does not draw the focus effect, and the button still takes the focus. The default is `False` |

The other properties are the ones of the `TButton`.

## Tests

`Tests\Button` has DUnitX tests of the toggle, the group, `Default` and `Cancel`, the keys, and the button inside a `TEdit`: it is moved into the buttons of the edit, and a click on it gives the focus to the edit.
