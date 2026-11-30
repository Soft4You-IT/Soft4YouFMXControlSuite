# TS4YSkeleton for FireMonkey

![TS4YSkeleton](../Screenshots/skeleton.png)

A skeleton: grey shapes, with a band of light that crosses them, that take the place of the content of a container while its data are loaded, as the placeholders of the lists of the mobile apps. The user sees the structure of the page at once, and the page does not jump when the data arrive. The component is not visual: you set its `Target` and turn `Active` on and off.

- **Made from your controls**: the shapes come from the controls of the target, so the interface is not drawn twice. A label gets lines of text (as many as its text takes, the last one shorter), a circle or an avatar a circle, any other control without controls inside a rounded rectangle, a container the shapes of its controls.
- **Tuned for the page**: rules for a control or for a class of controls, an event, and manual shapes tied to a control.
- **Animation**: shimmer (a band of light), pulse or nothing, the same for all the skeletons so that the light is in step.
- **Fade**: the skeleton appears and goes with a fade.
- **Light and dark**: the colors follow the background (light grey, or dark grey over a dark one) until you set them.

Unit: `Soft4You.FMX.Controls.Skeleton` (in `Sources\Skeleton`).

## Installation

`TS4YSkeleton` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `SuiteD`: see the README in the root of the repository. It appears in the Tool Palette page **Soft4You FMX Controls Suite**. It has no style: the skeleton is drawn with its properties.

Add the folder `Sources\Skeleton` to the Delphi library path to compile your own projects with the units.

## Files

| File | Content |
|---|---|
| `Sources\Skeleton\Soft4You.FMX.Controls.Skeleton.pas` | The component `TS4YSkeleton`, its rules and its manual shapes |
| `Sources\Skeleton\Soft4You.FMX.Controls.Skeleton.Engine.pas` | The clock shared by the skeletons and the cover that draws the shapes (internal) |
| `Sources\Skeleton\Soft4You.FMX.Controls.Skeleton.Types.pas` | The types: animation, direction, kind of shape, unit, shape |
| `Sources\Skeleton\Soft4You.FMX.Controls.Skeleton.Design.pas` | The component editor with the command that shows the preview (design-time package) |
| `Sources\Skeleton\Soft4You.FMX.Controls.Skeleton.Strings.pas` | The texts of the command |
| `Sources\Skeleton\Soft4You.FMX.Controls.Skeleton.Register.pas` | Registration in the Tool Palette and of the component editor |
| `Graphics\Skeleton` | Icon of the Tool Palette |
| `Tests\Skeleton` | DUnitX tests |

## Use

```delphi
Skeleton.Target := ProfilePanel;

// Before the data are loaded
Skeleton.Active := True;
LoadProfileAsync(
  procedure
  begin
    ShowProfile;
    Skeleton.Active := False;   // it fades out
  end);
```

`Active` can also be set in the Object Inspector: the skeleton starts when the form is loaded. At design time `Active` only keeps its value; to see the skeleton in the form designer use the preview (next section).

## Preview in the form designer

The context menu of the component (right click on its icon in the form or in the Structure view) has the command **Show preview** (**Hide preview** while it is shown; a double click on the component runs the same command). The preview draws the skeleton over the target in the designer, so that the rules, the manual shapes and the look can be set while they are seen: what is changed in the Object Inspector is drawn at once, and the preview follows the target when its controls move or change size.

The preview is still (no shimmer) and does not take the mouse, so that the controls under it can still be selected. It is made when it is shown and freed when it is hidden: it is not part of the form, it is not in the Structure view and nothing of it is saved in the `.fmx`; it is always hidden when the form is opened. It needs a target that has a parent.

## How the shapes are made

The skeleton looks at the controls of the target, and of the containers inside it, that are visible. For each control it chooses a shape from the rules, then from its class (see `TS4YSkeletonShapeKind`):

| Control | Shape |
|---|---|
| A `TLabel` or a `TText` | Lines of text. The number comes from the text, measured with the font and the width of the control; a text without characters gets `EmptyTextLines`. A control that is lower than its lines gets the lines that fit. The last line is `LastLineWidth` percent wide |
| A `TCircle`, a `TEllipse`, a `TS4YAvatar` | A circle |
| A `TS4YCard` | A rounded rectangle, because the card draws its texts in its style |
| Any other control that has controls inside | Nothing for the control, the shapes of its controls |
| A `TLayout` without controls | Nothing |
| Any other control (a button, an edit, an image, a rectangle...) | A rounded rectangle |

Shapes narrower or lower than `MinimumSize` pixels are not drawn. The shapes are made when the skeleton starts and again, with no need to call anything, when the position, the size or the visibility of a control changes (the skeleton checks it about twice a second). Call `Refresh` when something else changes the shapes, for example the text of a label.

### Rules and event

- `Rules`: a rule for one control, with its `Kind`, the number of `Lines` of a text (0: from the text) and the `CornerRadius` (-1: the one of the skeleton). A rule with `sskChildren` leaves the control without a shape and shows the ones of its controls, `sskSkip` leaves the control and its controls without shapes.
- `ClassRules`: the same for a class: `ControlClass` is the name of the class (for example `TButton`), and the rule is for the controls of that class and of the classes that derive from it. A rule for a control wins over one for its class.
- `OnGetShape`: called for every control after the rules, with the shape that was chosen: change `AKind` (or `ALines`) in the event, for example to skip a control whose data are not loaded.

### Manual shapes

`ManualShapes` adds shapes that no control gives, for example the lines of a text that is created when the data arrive. The position is relative to an `Anchor`, a control of the target, so that the shape follows it when it moves or changes size (a flexbox that wraps its items, a phone that is wider): `Left`, `Top`, `Width` and `Height` are pixels, or percent of the width and the height of the anchor (`Units`). Without an anchor they are relative to the target. A shape is a rectangle, a circle or `Lines` lines of text.

## Properties

| Property | Default | Meaning |
|---|---|---|
| `Target` | empty | The container that the skeleton covers |
| `Active` | `False` | Shows or hides the skeleton |
| `Animation` | `saShimmer` | Shimmer, pulse or none |
| `AnimationDuration` | 1500 | Milliseconds that the band of light takes to cross the target, or that the pulse takes to go and come back |
| `Direction` | `sdLeftToRight` | The direction of the band of light |
| `BaseColor`, `HighlightColor` | automatic | The color of the shapes and of the band of light. Automatic: light grey over a light background, dark grey over a dark one |
| `BackgroundColor` | automatic | The color that hides the controls under the skeleton. Automatic: the fill of the form if it has one, else the background of the active style, else white |
| `BackgroundOpacity` | 100 | The opacity of the background, in percent. Under 100 the controls show through |
| `BlockInput` | `True` | The mouse and the touch do not reach the controls under the skeleton |
| `CornerRadius` | 4 | The radius of the corners of the rectangles |
| `LineHeight` | 70 | The height of a line of text, in percent of the height that the line takes |
| `LastLineWidth` | 60 | The width of the last line of a text of more lines, in percent |
| `EmptyTextLines` | 1 | The lines of a text without characters |
| `MinimumSize` | 6 | The shapes smaller than this, in pixels, are not drawn |
| `FadeDuration` | 200 | Milliseconds of the fade when the skeleton appears and goes. 0: no fade |

## How it covers the target

The skeleton does not change the controls: it puts a cover over the target, with a background and the shapes, and takes it away at the end. The cover is a sibling of the target (it has the same parent, and the place and the size of the target), not a control inside it: a container that lays out its controls, such as the `TS4YFlexBox`, would take it for one of its items. It follows the target when it moves, changes size or is hidden. The shimmer and the pulse are driven by a clock that is shared by all the skeletons, which runs only while a skeleton is active.

## Limits

- Over a form that has a style with a dark background, set `BackgroundColor` (and, if you want, the colors): the skeleton finds the color of the background from the fill of the form or from the part `backgroundstyle` of the active style, and it can fail with a style of your own.
- A control that draws its content by itself, such as a list view or a grid, is a rectangle: its rows are not seen. Use `ManualShapes` or a rule with `sskChildren` for a container whose rows you want as lines.
- The cover has the same parent as the target: a target whose parent scrolls is covered together with its parent.
- The preview shows the shapes, but they are still set with the Object Inspector. An editor to select, move and resize them with the mouse is not available yet.
