# TS4YLayout and TS4YFlowLayout for FireMonkey

Two layouts that take the size of their content:

- **`TS4YLayout`** is a `TLayout` with `AutoSize` and limits on its size (`SizeConstraints`). With `AutoSize` the layout is as high (or as wide) as its children, so it works as a panel without a frame that adapts to what it holds: a block of a form in a scroll box, a card, the content of a tab.
- **`TS4YFlowLayout`** is a `TFlowLayout` whose height follows its lines of controls. The standard `TFlowLayout` keeps the height it has: when the controls wrap on a new line, what is below it does not move. With `TS4YFlowLayout` the height is the one of the lines, so the controls below move with it.

Units: `Soft4You.FMX.Controls.Layouts` (the two layouts) and `Soft4You.FMX.Controls.Types` (`TS4YSizeConstraints`, shared with the `TS4YFlexBox`).

## Installation

`TS4YLayout` and `TS4YFlowLayout` are part of the Soft4You FMX Control Suite. They are built into the runtime package `Soft4You.FMX.Controls.Suite`, and their registration into the design-time package `Soft4You.FMX.Controls.SuiteD`. See the [README](../../README.md) of the repository.

Add the folder `Sources\Layouts` to the Delphi library path to compile your own projects with the units.

## Files

| File | Content |
|---|---|
| `Sources\Layouts\Soft4You.FMX.Controls.Layouts.pas` | `TS4YLayout` and `TS4YFlowLayout` |
| `Sources\Layouts\Soft4You.FMX.Controls.Types.pas` | `TS4YSizeConstraints`: minimum and maximum width and height of a control, used by the layout and by the items of the flexbox |
| `Sources\Layouts\Soft4You.FMX.Controls.Layouts.Register.pas` | Registration of the two controls in the Tool Palette (design time) |
| `Graphics\Layouts\TS4YLayout.svg`, `TS4YFlowLayout.svg` | Vector masters of the icons of the Tool Palette |
| `Graphics\Layouts\TS4YLayout.bmp`, `TS4YFlowLayout.bmp`, `LayoutsDesign.rc` | Icons of the Tool Palette (24x24 bitmaps) and the resource script that links them |

## TS4YLayout

```pascal
LBlock := TS4YLayout.Create(Self);
LBlock.Align := TAlignLayout.Top;
LBlock.AutoSize := True;
LBlock.Parent := ScrollBox;
```

With `AutoSize` the layout takes the size of its children on the axis that its `Align` leaves free to it:

| `Align` | Size that follows the content |
|---|---|
| `Top`, `Bottom`, `MostTop`, `MostBottom`, `Horizontal`, `VertCenter` | Height |
| `Left`, `Right`, `MostLeft`, `MostRight`, `Vertical`, `HorzCenter` | Width |
| `None`, `Center` | Width and height |
| `Client`, `Contents`, `Fit`, `FitLeft`, `FitRight`, `Scale` | None: the parent gives the size |

The size is the far edge of the lowest (or rightmost) child, with its margin and the padding of the layout. A child whose `Align` fills the same axis (a `Client` child for the height, for example) does not count, since its size would follow the one of the layout; a layout with no child that counts keeps its size. The size that is set on the free axis is replaced by the one of the content.

A child with `Align = None` that changes its size does not tell the layout; call `UpdateLayout` after changing it.

| Property | Meaning |
|---|---|
| `AutoSize` | The layout takes the size of its children. The default is `False` |
| `SizeConstraints` | `MinWidth`, `MaxWidth`, `MinHeight` and `MaxHeight`, also with `AutoSize`. 0 means no limit; when a minimum is larger than the maximum, the minimum wins, as in CSS |

## TS4YFlowLayout

The controls are laid out as in a `TFlowLayout`: `HorizontalGap`, `VerticalGap`, `Justify`, `JustifyLastLine`, `FlowDirection` and `TFlowLayoutBreak` work the same way. `AutoSize`, which is `True` by default, sets the height of the layout to the one of its lines, without the gap after the last one, plus the bottom padding. A control that is hidden does not count.

`AutoSize` works when the `Align` of the layout leaves the height free (`None`, `Top`, `Bottom`, ...). Set `AutoSize` to `False` to get back the `TFlowLayout` with a height of its own.

A control of the layout that changes its width by itself (a `TS4YTag` or a `TS4YChip` when its style is applied) asks the layout to place the controls again, and the height follows. For a control that does not, call `UpdateLayout`.

## Size limits and the flexbox

`TS4YSizeConstraints` is the type of the property `SizeConstraints` of the `TS4YLayout` and of the items of the `TS4YFlexBox`. It was called `TS4YFlexSizeConstraints` and was in the unit `Soft4You.FMX.Controls.FlexBox.SizeConstraints`: if your code declares a variable of that type, use `TS4YSizeConstraints` and add `Soft4You.FMX.Controls.Types` to the `uses`. The forms do not change.

## Use in the demos

The page **Chips** of the mobile gallery `Demos\Mobile` has its tags and its chips in `TS4YFlowLayout`: when the controls wrap on a new line on the phone, the controls below move.
