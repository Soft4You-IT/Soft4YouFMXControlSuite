# TS4YCard for FireMonkey

![TS4YCard](../Screenshots/card.png)

A card: a container with an optional header (a title, a subtitle and controls at its start and at its end), a content area, an optional footer and a shadow, as in the panels of the apps that group a piece of information.

- **Header**: `Title` and `Subtitle`, with `HeaderStartControls` (for example a `TS4YAvatar`), `HeaderEndControls` (for example a button of a state) and, with `ShowMenuButton`, the three dots of a menu at its end. It is shown when it has a title, a subtitle, a control or the menu button.
- **Content**: the controls put on the card go here, and `Align = Client` fills the area that the header and the footer leave.
- **Footer**: with `ShowFooter` an area under the content for the controls of `FooterControls`, at its end, separated by a line.
- **Shadow**: `Elevation` from 0 (flat, only the border) to 3, drawn by the style.
- **Clickable**: with `Clickable` the card works as a button: it takes the focus, shows a hover (not on a phone) and a pressed state, and Enter or Space click it (`OnClick`).

Unit: `Soft4You.FMX.Controls.Card` (in `Sources\Card`).

## Installation

`TS4YCard` is part of the Soft4You FMX Control Suite. It is built into the runtime package `Soft4You.FMX.Controls.Suite`, and its registration into the design-time package `SuiteD`: see the README in the root of the repository. It appears in the Tool Palette page **Soft4You FMX Controls Suite**.

Add the folder `Sources\Card` to the Delphi library path to compile your own projects with the unit. The style is linked into the package (`{$R *.win.res}` or `{$R *.mac.res}` in the unit): the packages compile it from the `.rc` file into the folder `Resources`, which your projects need in the library path.

## Files

| File | Content |
|---|---|
| `Sources\Card\Soft4You.FMX.Controls.Card.pas` | The control and the lists of controls of its parts (`TS4YCardControls`, `TS4YCardControlItem`) |
| `Sources\Card\Soft4You.FMX.Controls.Card.Register.pas` | Registration in the Tool Palette |
| `Sources\Card\Soft4You.FMX.Controls.Card.<Platform>.style` and `.rc` | The style `S4YCardStyle` for Windows, macOS, Android and iOS, and the resource script that links it |
| `Graphics\Card` | Icon of the Tool Palette |
| `Tests\Card` | DUnitX tests |

## Parts of the card

The controls are children of the card, as in any container. The ones that are put on the card with the Form Designer go to the content. To put a control in the header or in the footer, add it to the list of its part:

| Property | Where the controls go |
|---|---|
| `HeaderStartControls` | At the start of the header, from the left, in the order of the list |
| `HeaderEndControls` | At the end of the header, to the right edge, in the order of the list |
| `FooterControls` | At the end of the footer; the footer needs `ShowFooter` |

In the Object Inspector, open the list and add an item: its `Control` property offers the controls of the form. Choosing a control that is on the form (and not yet on the card) makes it a child of the card. The card sets the position of these controls: their `Align` becomes `None` and their size is kept. A control is in one part only: adding it to another part removes it from the first. When a control is freed, its item goes. The lists are stored in the form by reference, as the `ControlCollection` of the `TGridPanelLayout`.

Each part has its own area inside the card, which the card sets and hides with the part: the area of the footer is hidden when `ShowFooter` is `False`, so its controls do not stay over the content. A control that leaves a list goes back to the content, where it is. The content and the areas of the parts clip their controls: what goes beyond them is not drawn. The clip is rectangular, so it does not follow the rounded corners of the card; the card itself does not clip, because the shadows of the style are drawn outside its edges.

At run time:

```delphi
Card.HeaderStartControls.Add(Avatar);
Card.HeaderEndControls.Add(MenuButton);
Card.FooterControls.Add(CancelButton);
Card.FooterControls.Add(SaveButton);
Card.ShowFooter := True;
```

## Properties

| Property | Default | Meaning |
|---|---|---|
| `Title`, `Subtitle` | empty | Texts of the header |
| `ShowFooter` | `False` | Shows the footer |
| `ShowMenuButton` | `False` | Shows the menu button, the three dots at the end of the header |
| `Elevation` | 1 | Shadow, from 0 to 3 |
| `Clickable` | `False` | The card works as a button |
| `CornerRadius` | -1 | Radius of the corners; negative is the one of the style |
| `BackgroundColor`, `BorderColor` | `Null` | Colors; `Null` is the one of the style |
| `HeaderPadding`, `FooterPadding` | 16, 12, 16, 12 | Space around the header and the footer |
| `ContentPadding` | 16, 12, 16, 16 | Space between the content area and the header, the footer and the edges |
| `ControlSpacing` | 8 | Space between the controls of a part |
| `HeaderStartControls`, `HeaderEndControls`, `FooterControls` | empty | The controls of the parts |

The properties of `TStyledControl` (`Align`, `Margins`, `Size`, `StyleLookup`, ...) work as usual. The `Padding` of the card is not used: the content area is moved by `ContentPadding`.

## Menu button

The menu button is a part of the card, drawn by the style: it cannot be removed, only hidden (`ShowMenuButton` is `False` by default). It is at the end of the header, and the controls of `HeaderEndControls` are on its left. Its click fires `OnMenuButtonClick`, and it is not the click of the card. `MenuButtonPopupPoint` gives the point under the button, in screen coordinates, where to open a popup menu on the computer:

```delphi
procedure TMainForm.CardMenuButtonClick(Sender: TObject);
var
  LPoint: TPointF;
begin
  LPoint := Card.MenuButtonPopupPoint;
  ActionsPopupMenu.Popup(LPoint.X, LPoint.Y);
end;
```

The popup menus of the computer are not available on a phone: there the event opens what the application chooses (a `TPopup`, a list of actions).

## Style

The default style is `S4YCardStyle`. The card uses the one named by `StyleLookup` or, when it is empty or no style has that name, `S4YCardStyle` looked for in the `TStyleBook` of the form and in the active style; the style linked into the package is used when none of them has it. The parts that the style can have, by `StyleName`:

| Part | Used for |
|---|---|
| `background` | The body of the card: color, border and corners (a `TRectangle`) |
| `shadow1`, `shadow2`, `shadow3` | The shadow of each elevation; only the one of `Elevation` is visible |
| `title`, `subtitle` | The texts of the header (`TText`) |
| `headerseparator`, `footerseparator` | The lines under the header (shown when the card has content) and over the footer (shown with `ShowFooter`) |
| `menubutton` | The menu button: a layout of the size of the button, with `menubuttonhover` and `menubuttonpressed` (the circles of the hover and of the pressed state) and the dots inside it |
| `hover`, `pressed`, `focus` | The effects of a clickable card |

The parts that a style does not have are simply not shown. The sizes and positions of the parts that hold the texts and the separators are set by the card.
