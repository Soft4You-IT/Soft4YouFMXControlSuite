# TS4YPopover for FireMonkey

A popover: a box with an arrow, shown next to a control, that holds a frame of the application with what the user needs, such as a filter, a small form or a menu of choices.

- **The content is a frame**: it is designed in the designer of the frames, outside the form, and the form has only the icon of the component. The frame descends from `TS4YPopoverFrame`, which gives it a title, a close button, and the way to close the popover and to know the control that opened it.
- **It opens from the code**, in the event that you choose: `Popover.Open(Button)` in the `OnClick` of a button, in a menu item, in a timer. Nothing is attached to the events of the controls, so it is always clear who does what.
- **It goes where there is room**: below the control, above if it does not fit, or on the sides; it is moved inside the form and the arrow keeps pointing at the control. It can also open at a point (a menu on the right click).
- **A click outside closes it**, and the click does not reach the control below; Esc closes it too. Only one popover is open at a time.
- **Look from the style**: background, arrow, header, title, close button and the line under the header are parts of a style `S4YPopoverStyle` for each platform.

Unit: `Soft4You.FMX.Controls.Popover` (in `Sources\Popover`). It uses the units `Types`, `Placement`, `Layer` and `Native` of `Sources\Tooltip`, which the library path needs as well.

## Installation

`TS4YPopover` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `SuiteD`: see the README in the root of the repository. It appears in the Tool Palette page **Soft4You FMX Controls Suite**.

Add the folders `Sources\Popover` and `Sources\Tooltip` to the Delphi library path to compile your own projects with the unit. The style is linked into the package (`{$R *.win.res}` or `*.mac.res` in the unit): the packages compile it from the `.rc` file into the folder `Resources`, which your projects need in the library path.

## Files

| File | Content |
|---|---|
| `Sources\Popover\Soft4You.FMX.Controls.Popover.pas` | The component `TS4YPopover` and the base frame `TS4YPopoverFrame` |
| `Sources\Popover\Soft4You.FMX.Controls.Popover.Types.pas` | `TS4YPopoverCloseReason` |
| `Sources\Popover\Soft4You.FMX.Controls.Popover.View.pas` | The box with the arrow and the header |
| `Sources\Popover\Soft4You.FMX.Controls.Popover.Strings.pas` | The texts that the user can see |
| `Sources\Popover\Soft4You.FMX.Controls.Popover.Register.pas` | Registration in the Tool Palette |
| `Sources\Popover\Soft4You.FMX.Controls.Popover.<Platform>.style` and `.rc` | The style `S4YPopoverStyle` for Windows, macOS, Android and iOS, and the resource script that links it |
| `Sources\Tooltip\...Tooltip.Layer.pas`, `...Placement.pas`, `...Types.pas`, `...Native.pas` | What the popover shares with the tooltip: the layer over the form, where the box goes, the types and what comes from the platform |
| `Graphics\Popover` | Icon of the Tool Palette |
| `Tests\Popover` | DUnitX tests |

## Use

**1. Make the frame.** In the IDE make a new FMX frame, design it as any frame (the controls, their events), and change its ancestor in the source from `TFrame` to `TS4YPopoverFrame`:

```delphi
uses
  Soft4You.FMX.Controls.Popover;

type
  TFilterFrame = class(TS4YPopoverFrame)
    ActiveCheckBox: TCheckBox;
    ApplyButton: TButton;
    procedure ApplyButtonClick(Sender: TObject);
  end;

procedure TFilterFrame.ApplyButtonClick(Sender: TObject);
begin
  // The frame closes the popover that shows it
  ClosePopover;
end;
```

In the Object Inspector of the frame, `Title` and `ShowCloseButton` give the header of the box. The size of the box is the one of the frame, plus the space of the style and the arrow.

**2. Put a `TS4YPopover` in the form** and tell it the frame:

```delphi
procedure TMainForm.FormCreate(Sender: TObject);
begin
  FilterPopover.ContentClass := TFilterFrame;
end;
```

**3. Open it** where you want:

```delphi
procedure TMainForm.FilterButtonClick(Sender: TObject);
begin
  FilterPopover.Toggle(FilterButton);   // Open(FilterButton) only opens
end;
```

The same popover can open for several controls: `InfoPopover.Open(TControl(Sender))`, and the frame reads `Target` to know which one. At a point: `MenuPopover.OpenAt(Self, Point)` with the point in the coordinates of the form (`Control.LocalToAbsolute(Point)` gives it).

To read or write what is in the frame:

```delphi
(FilterPopover.Content as TFilterFrame).ActiveCheckBox.IsChecked := True;
```

To make the frame yourself (with parameters, for example), handle `OnCreateContent`: the frame must have the popover (`Sender`) as owner, and the popover frees it.

```delphi
procedure TMainForm.FilterPopoverCreateContent(Sender: TObject; var AContent: TS4YPopoverFrame);
begin
  AContent := TFilterFrame.Create(TComponent(Sender));
end;
```

A frame of the application needs its `.fmx`: a frame class made only in the code, with no form file, cannot be created.

## Properties, events and methods of the popover

| Property | Default | Meaning |
|---|---|---|
| `Animated` | `True` | The box fades in |
| `AnimationDuration` | 120 | Milliseconds of the fade in |
| `CacheContent` | `True` | The frame is kept between the openings, with what the user wrote in it. `False`: it is freed when the popover closes and made again when it opens |
| `CloseOnOutsideClick` | `True` | A click outside closes the popover and goes no further. `False`: there is no layer that takes the clicks, and the popover closes only from the code, with Esc or with the close button |
| `Placement` | `tplAuto` | The side of the control: `tplAuto` is below it, or above if there is no room; `tplTop`, `tplBottom`, `tplLeft` and `tplRight` are tried first. The side changes anyway when the box does not fit |
| `ShowArrow` | `True` | The box has an arrow |
| `StyleLookup` | empty | The name of the style: empty is `S4YPopoverStyle` |
| `ContentClass` | | (run time) The class of the frame, a descendant of `TS4YPopoverFrame` |
| `Content` | | (run time, read only) The frame; nil before the first opening |
| `IsOpen` | | (run time, read only) True while the popover is open |
| `Target` | | (run time, read only) The control that the popover was opened for; nil when it is closed or was opened at a point |

| Event | When |
|---|---|
| `OnShow` | The popover has opened |
| `OnBeforeClose` | The popover is about to close, with the reason: `CanClose` False keeps it open |
| `OnClose` | The popover has closed, with the reason: `pcrCode`, `pcrOutsideClick`, `pcrEscape`, `pcrCloseButton` or `pcrAnotherOpened` |
| `OnCreateContent` | The popover needs the frame: the event makes it, instead of `ContentClass` |

| Method | Meaning |
|---|---|
| `Open(AControl)` | Opens the popover next to a control. If it is open, it closes first; another popover that is open closes |
| `OpenAt(AForm, APoint)` | Opens the popover at a point of the form |
| `Toggle(AControl)` | Closes the popover if it is open next to that control, else opens it |
| `Close` | Closes the popover. The result tells if it closed: the events can keep it open |

## The base frame

| Member | Meaning |
|---|---|
| `Title`, `ShowCloseButton` | The header of the box: a title and a close button. With neither there is no header |
| `Popover`, `Target` | The popover that shows the frame, and the control that it was opened for |
| `ClosePopover` | Closes the popover |
| `DoPopoverShow`, `DoPopoverClosing`, `DoPopoverClosed` | Virtual methods that tell the frame that the popover opened, is about to close (the frame can keep it open) and closed |
| `OnPopoverShow`, `OnPopoverClosing`, `OnPopoverClosed` | The events with the same meaning, that the Object Inspector of the frame assigns |

Esc closes the popover also when the frame has the focus.

## How it works

On `Open` the popover makes the frame if there is none, takes the layer over the form (the same one that the tooltip uses, so that the panels and the scroll boxes of the form do not cut the box), puts in it the box with the frame, and places it. With `CloseOnOutsideClick` it also puts in the layer a transparent area, under the box, that takes the clicks: it closes the popover, and the click goes no further, as with a menu. The click on the control that opened the popover is one of them, so a second click closes it. On `Close` the box and the area disappear and the frame leaves the box, so that it belongs to nobody until the next opening.

On Windows Esc closes the popover also when the focus is not in the frame.

## Style

The default style is `S4YPopoverStyle`, linked into the package. A style of your own (in a `TStyleBook` of the form) with that name is used instead, and it must then have all its parts. Its parts:

| Part | Content |
|---|---|
| `background` | A `TCalloutRectangle`: it draws the box and the arrow. Its fill and stroke are the colors of the box, its `XRadius` and `YRadius` the corners, its `Padding` the space around the frame, its `CalloutLength` and `CalloutWidth` the size of the arrow. An effect inside it, such as a `TShadowEffect`, gives the shadow |
| `header` | Its height is the one of the header. Its fill, if it has one, is the color of the header |
| `title` | A `TText` with the font and the color of the title |
| `closebutton` | A layout whose size is the one of the button; `closeicon` inside it is the cross, a `TPath` (without data it has the cross of the unit) |
| `separator` | The line under the header: its height is the thickness of the line, its fill the color |

The default styles follow the platforms: a light box with a border on Windows and macOS, a rounder box without border on Android and iOS.

## Limits

- The frame has the size that it has in its designer: the box does not resize it. A frame taller than the form is not scrolled.
- A popover that is open does not follow its control if the control moves or the form is resized: close it and open it again.
- The box stays inside the form; it does not go out of it, as the window of a menu does.
- Windows is the platform where the popover is tried. On Android and iOS it is made for the finger (the area that takes the clicks takes the touches) but it has not been tried on a device; on macOS it has not been tried.
