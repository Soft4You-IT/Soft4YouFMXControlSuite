# Soft4You FMX Control Suite

[![License: MPL 2.0](https://img.shields.io/badge/License-MPL%202.0-brightgreen.svg)](LICENSE)
[![Delphi 11+](https://img.shields.io/badge/Delphi-11%2B-e62329.svg)](https://www.embarcadero.com/products/delphi)
[![Framework: FMX](https://img.shields.io/badge/Framework-FMX-8a2be2.svg)](https://docwiki.embarcadero.com/RADStudio/en/FireMonkey)
[![Tested on Windows and Android](https://img.shields.io/badge/Tested%20on-Windows%20and%20Android-0078d6.svg)](#requirements)
[![CSS Flexbox Level 1](https://img.shields.io/badge/CSS%20Flexbox-Level%201-1572b6.svg)](https://www.w3.org/TR/css-flexbox-1/)
[![Dependencies: none](https://img.shields.io/badge/Dependencies-none-success.svg)](#requirements)

A suite of native controls for Delphi FireMonkey (FMX), by Soft4You. 100% Delphi: no WebBrowser, no COM/OLE and no third-party dependency is required.

![Some controls of the suite, in the order they entered it: the HTML editor, a FlexBox dashboard, expanders with a badge, step progress bars, gauges and charts](Docs/Screenshots/cover.png)

Supported platforms: **Windows, macOS, iOS, Android**. Developed and tested on Windows with Delphi 11.3 (RAD Studio 22.0); the gallery of the controls for phones (`Demos\Mobile`) has been tried on an Android device, while macOS and iOS have not been tried; the packages have also been built and installed on Delphi 12 and 13.1.

## The controls

The controls by category. A control is in more than one when it does more than one thing; the name leads to its documentation.

| Category | Controls |
|---|---|
| **Editing and input** | [`TS4YButton`](Docs/Button/README.md), [`TS4YChip`](Docs/Tag/README.md), [`TS4YChipEdit`](Docs/Tag/README.md), [`TS4YChipGroup`](Docs/Tag/README.md), [`TS4YColorSelector`](Docs/ColorSelector/README.md), [`TS4YComboBox`](Docs/ComboBox/README.md), [`TS4YGrid`](Docs/Grid/README.md), [`TS4YHTMLEditor`](Docs/HTMLEditor/README.md), [`TS4YRating`](Docs/Rating/README.md), [`TS4YSegmentedButton`](Docs/SegmentedButton/README.md) |
| **Indicators** | [`TS4YBadge`](Docs/Badge/README.md), [`TS4YChip`](Docs/Tag/README.md), [`TS4YCircularGauge`](Docs/Gauges/README.md), [`TS4YCircularMeter`](Docs/Gauges/README.md), [`TS4YLinearGauge`](Docs/Gauges/README.md), [`TS4YLinearMeter`](Docs/Gauges/README.md), [`TS4YRating`](Docs/Rating/README.md), [`TS4YSkinCircularGauge`](Docs/Gauges/README.md), [`TS4YSkinLinearGauge`](Docs/Gauges/README.md), [`TS4YStepProgressBar`](Docs/StepProgressBar/README.md), [`TS4YTag`](Docs/Tag/README.md) |
| **Layout and containers** | [`TS4YBlockScrollBox`](Docs/BlockScrollBox/README.md), [`TS4YCard`](Docs/Card/README.md), [`TS4YExpander`](Docs/Expander/README.md), [`TS4YFlexBox`](Docs/FlexBox/README.md), [`TS4YFlexItem`](Docs/FlexBox/README.md), [`TS4YFlowLayout`](Docs/Layouts/README.md), [`TS4YLayout`](Docs/Layouts/README.md), [`TS4YPopover`](Docs/Popover/README.md) |
| **Messages and feedback** | [`TS4YAlert`](Docs/Alert/README.md), [`TS4YPopover`](Docs/Popover/README.md), [`TS4YSkeleton`](Docs/Skeleton/README.md), [`TS4YSnackbar`](Docs/Snackbar/README.md), [`TS4YToast`](Docs/Toast/README.md), [`TS4YTooltip`](Docs/Tooltip/README.md) |
| **Data and content** | [`TS4YAvatar`](Docs/Avatar/README.md), [`TS4YBarChart`](Docs/Charts/README.md), [`TS4YGrid`](Docs/Grid/README.md), [`TS4YLineChart`](Docs/Charts/README.md), [`TS4YPieChart`](Docs/Charts/README.md) |

All the controls, in alphabetical order.

| Control | Description | Documentation |
|---|---|---|
| `TS4YAlert` | A message inside the page, with an icon and a color for its kind (information, success, warning, danger), a title, an action button and a close button, that stays until it is closed. Unlike the toast and the snackbar it is a control of the form: it moves the content below when it appears, and when it closes its height goes to zero with an animation. Tonal or filled, with the look from the style | [Docs\Alert](Docs/Alert/README.md)<br>[Screenshot](Docs/Screenshots/alert.png) |
| `TS4YAvatar` | Picture of a person, or the initials of the name on a color chosen from it, round or square, with a ring, a status dot and a camera button to change the picture | [Docs\Avatar](Docs/Avatar/README.md)<br>[Screenshot](Docs/Screenshots/avatar.png) |
| `TS4YBadge` | Badge like the notification counter of a smartphone icon: a number or a short text over another control | [Docs\Badge](Docs/Badge/README.md)<br>[Screenshot](Docs/Screenshots/badge.png) |
| `TS4YBarChart` | Bar chart, with vertical or horizontal bars, categories and series side by side, axes, values written, a legend, animation and a click on a bar; filled in the Object Inspector, in code or by the LiveBindings, with the look from a style | [Docs\Charts](Docs/Charts/README.md)<br>[Screenshot](Docs/Screenshots/charts.png) |
| `TS4YBlockScrollBox` | Scroll box that stacks its children as the blocks of the CSS flow (`display: block`); a `TS4YFlexBox` in it behaves as a block of a web page | [Docs\BlockScrollBox](Docs/BlockScrollBox/README.md)<br>[Screenshot](Docs/Screenshots/blockscrollbox.png) |
| `TS4YButton` | A button that is both a `TButton` and a `TSpeedButton`: focus, `Default` and `Cancel`, toggle with groups of buttons that release each other, and it can be put inside a `TEdit` as one of its buttons | [Docs\Button](Docs/Button/README.md) |
| `TS4YCard` | A card: a container with a header (title, subtitle and controls at its start and its end), a content area, a footer and a shadow of three heights, that can also work as a button. The controls of the header and of the footer are chosen from the form in lists of the card | [Docs\Card](Docs/Card/README.md)<br>[Screenshot](Docs/Screenshots/card.png) |
| `TS4YChip` | Short colored label that the user chooses: it reacts to the mouse, the finger and the keyboard, and can be clicked, chosen alone or in a group of chips (`GroupName`) and closed with its button. Six kinds, three variants, an icon or a picture, a close button | [Docs\Tag](Docs/Tag/README.md)<br>[Screenshot](Docs/Screenshots/tag.png) |
| `TS4YChipEdit` | A text field where each entry becomes a chip, as the recipients of an email: Enter, a separator or a paste create the chips, Backspace removes the last one, and events validate, add and remove them | [Docs\Tag](Docs/Tag/README.md)<br>[Screenshot](Docs/Screenshots/tag.png) |
| `TS4YChipGroup` | Chips made from a list of texts, to choose one, some or none; Tab enters the group and the arrow keys move among the chips | [Docs\Tag](Docs/Tag/README.md)<br>[Screenshot](Docs/Screenshots/tag.png) |
| `TS4YCircularGauge` | Gauge drawn as a ring, an open arc or a half circle that fills with a value in a range, with the value and the caption in the middle; the start, the length and the direction of the arc can be set, and the look comes from a style | [Docs\Gauges](Docs/Gauges/README.md)<br>[Screenshot](Docs/Screenshots/gauges.png) |
| `TS4YCircularMeter` | The circular gauge with a graduation, like the dial of an instrument: ticks with numbers, colored ranges, a target value and a needle | [Docs\Gauges](Docs/Gauges/README.md)<br>[Screenshot](Docs/Screenshots/gauges.png) |
| `TS4YColorSelector` | Foreground and background color swatches, like in the drawing programs: a click asks the application to change one of the two colors | [Docs\ColorSelector](Docs/ColorSelector/README.md)<br>[Screenshot](Docs/Screenshots/colorselector.png) |
| `TS4YComboBox` | A `TComboBox` that the user cannot change when it is read only or when its binding is not in edit mode: the mouse wheel, the drop down and the keys do nothing | [Docs\ComboBox](Docs/ComboBox/README.md) |
| `TS4YExpander` | Collapsible panel with an icon in the header, a height animation, a click on the whole header and a badge counter | [Docs\Expander](Docs/Expander/README.md)<br>[Screenshot](Docs/Screenshots/expander.png) |
| `TS4YFlexBox` | Container that lays out its items with the CSS Flexbox model (W3C Level 1) | [Docs\FlexBox](Docs/FlexBox/README.md)<br>[Screenshot](Docs/Screenshots/flexbox.png) |
| `TS4YFlexItem` | The item of a `TS4YFlexBox`, with the CSS item properties: every control that takes part in the layout lives inside one | [Docs\FlexBox](Docs/FlexBox/README.md)<br>[Screenshot](Docs/Screenshots/flexbox.png) |
| `TS4YFlowLayout` | A `TFlowLayout` whose height follows its lines of controls, so that what is below it moves when the controls wrap on a new line | [Docs\Layouts](Docs/Layouts/README.md) |
| `TS4YGrid` | Grid (a `TGrid`) with a filter row under the header, where the user writes for each column an operator and a value (`> 100`, `ros*`, `<> Rome`) or builds them with a menu, a footer with totals, averages or texts under the columns, and the order by one or more columns with a click on the header; the application filters and sorts its data when the user asks | [Docs\Grid](Docs/Grid/README.md)<br>[Screenshot](Docs/Screenshots/grid.png) |
| `TS4YHTMLEditor` | WYSIWYG HTML editor: formatting, lists, tables, images, links, placeholders, find and replace | [Docs\HTMLEditor](Docs/HTMLEditor/README.md)<br>[Screenshot](Docs/Screenshots/htmleditor.png) |
| `TS4YLayout` | A `TLayout` with `AutoSize`, which makes it as high or as wide as its children, and with limits on its width and height (`SizeConstraints`) | [Docs\Layouts](Docs/Layouts/README.md) |
| `TS4YLinearGauge` | Gauge drawn as a horizontal or vertical bar that fills with a value in a range, with a caption and the value written; a large change is animated and the look comes from a style | [Docs\Gauges](Docs/Gauges/README.md)<br>[Screenshot](Docs/Screenshots/gauges.png) |
| `TS4YLinearMeter` | The linear gauge with a graduation, like a ruler or a thermometer: ticks with numbers, colored ranges, a target value and an optional pointer beside the bar | [Docs\Gauges](Docs/Gauges/README.md)<br>[Screenshot](Docs/Screenshots/gauges.png) |
| `TS4YLineChart` | Line chart, with the same categories, series, axes and LiveBindings as the bar chart, a line for each series with points on the values and the area under the lines that can be filled | [Docs\Charts](Docs/Charts/README.md)<br>[Screenshot](Docs/Screenshots/charts.png) |
| `TS4YPieChart` | Pie chart, or ring chart with a hole in the middle, with a legend on any side, values, percents or captions, the total in the middle of the ring, animation and a click on a slice; the data come from the Object Inspector, the code or the LiveBindings | [Docs\Charts](Docs/Charts/README.md)<br>[Screenshot](Docs/Screenshots/charts.png) |
| `TS4YPopover` | A box with an arrow, next to a control, that shows a frame of the application: a filter, a small form, a menu. The frame is an ordinary frame, designed in the designer of the frames; the popover opens from the code, where you choose, and closes with a click outside or Esc. The box goes where there is room and its look comes from the style | [Docs\Popover](Docs/Popover/README.md)<br>[Screenshot](Docs/Screenshots/popover.png) |
| `TS4YRating` | A rating made of stars, to show a value (with decimals: the last star is filled in proportion) or to let the user choose it with the mouse, the finger and the keyboard, in whole stars, half stars, tenths or any value. The stars fill smoothly when the value changes; the shape and the colors come from the style | [Docs\Rating](Docs/Rating/README.md)<br>[Screenshot](Docs/Screenshots/rating.png) |
| `TS4YSegmentedButton` | A row of segments joined together, for choosing one option, as a group of radio buttons, or more options, as a group of check boxes. Each item has a text, an icon, a count and a hint, and can be disabled; a thumb slides to the chosen item. Tonal or outlined, with segments of the same width or as wide as their content, for the mouse, the finger and the keyboard, with the LiveBindings and the look from the style | [Docs\SegmentedButton](Docs/SegmentedButton/README.md)<br>[Screenshot](Docs/Screenshots/segmentedbutton.png) |
| `TS4YSkeleton` | Grey shapes, with a band of light that crosses them, that take the place of the content of a container while its data are loaded. The shapes are made from the controls of the container (lines for the labels, circles, rectangles), with rules for a control or a class, an event and manual shapes tied to a control | [Docs\Skeleton](Docs/Skeleton/README.md)<br>[Screenshot](Docs/Screenshots/skeleton.png) |
| `TS4YSkinCircularGauge` | Circular gauge whose look is made only of the parts of its style, such as a dial and a needle drawn as images; the collection `Needles` turns other needles, for the hands of a clock | [Docs\Gauges](Docs/Gauges/README.md)<br>[Screenshot](Docs/Screenshots/gauges.png) |
| `TS4YSkinLinearGauge` | Linear gauge whose look is made only of the parts of its style, such as a thermometer or a level drawn as images; the collection `Pointers` moves other pointers | [Docs\Gauges](Docs/Gauges/README.md)<br>[Screenshot](Docs/Screenshots/gauges.png) |
| `TS4YSnackbar` | A message over the form with a kind (information, success, warning, danger) that gives it an icon and a color, and an optional action such as *Undo*. `Show` returns an id for `Close`, the event tells why the message went (time, user, action, code), and on a phone the message can be dragged away. It uses the layer and the queue of the toast | [Docs\Snackbar](Docs/Snackbar/README.md)<br>[Screenshot](Docs/Screenshots/snackbar.png) |
| `TS4YStepProgressBar` | Progress indicator made of steps along a horizontal or vertical line, like the phases of an installation or the pages of a wizard; the look comes from a style | [Docs\StepProgressBar](Docs/StepProgressBar/README.md)<br>[Screenshot](Docs/Screenshots/stepprogressbar.png) |
| `TS4YTag` | Short colored label that classifies (*Urgent*, *Draft*): a text, an icon or a picture, six kinds and three variants, as wide as its content | [Docs\Tag](Docs/Tag/README.md)<br>[Screenshot](Docs/Screenshots/tag.png) |
| `TS4YToast` | A toast: a short text message that appears over the form, stays for a few seconds and goes away by itself. The messages that arrive together are stacked, the others wait in a queue; position, time, animation and look (a style for each platform) can be set, and a tap closes the toast | [Docs\Toast](Docs/Toast/README.md)<br>[Screenshot](Docs/Screenshots/toast.png) |
| `TS4YTooltip` | The tooltips of the application: a box with an arrow, a title and a text, that shows the `Hint` of the controls in place of the native tooltip. One component in a form is enough for all the controls; the box goes where there is room and its look comes from the style | [Docs\Tooltip](Docs/Tooltip/README.md)<br>[Screenshot](Docs/Screenshots/tooltip.png) |

All the controls are built into the same two packages and appear in the Tool Palette page **Soft4You FMX Controls Suite**. `TS4YExpander` uses `TS4YBadge`, so the two are always installed together.

---

## Repository layout

| Folder | Content |
|---|---|
| `Sources\HTMLEditor` | Units of the HTML editor (`.pas`) |
| `Sources\FlexBox` | Units of the FlexBox control (`TS4YFlexBox`, `TS4YFlexItem`) |
| `Sources\BlockScrollBox` | Units of the BlockScrollBox control (`TS4YBlockScrollBox`) and the interfaces of the block flow, used by the FlexBox too |
| `Sources\Badge` | Units of the Badge control (`TS4YBadge`), with its styles and resource scripts |
| `Sources\Avatar` | Units of the Avatar control (`TS4YAvatar`) and its types, with its styles and resource scripts |
| `Sources\Tag` | Units of the tag, the chip, the chip group and the chip edit (`TS4YTag`, `TS4YChip`, `TS4YChipGroup`, `TS4YChipEdit`) and their types, with their styles and resource scripts |
| `Sources\Layouts` | Units of the layouts (`TS4YLayout`, `TS4YFlowLayout`) and of the types shared by more controls (`TS4YSizeConstraints`), with the registration in the Tool Palette |
| `Sources\ComboBox` | Unit of the combo box (`TS4YComboBox`), with the registration in the Tool Palette |
| `Sources\Button` | Unit of the button (`TS4YButton`), with the registration in the Tool Palette |
| `Sources\Card` | Unit of the card (`TS4YCard`), with its styles and resource scripts |
| `Sources\Toast` | Unit of the toast (`TS4YToast`), with its queue, its layer over the form, its styles and resource scripts |
| `Sources\Snackbar` | Unit of the snackbar (`TS4YSnackbar`), with its view, its styles and resource scripts; it uses the units of `Sources\Toast` |
| `Sources\Skeleton` | Unit of the skeleton (`TS4YSkeleton`), with the clock shared by the skeletons and the cover that draws the shapes |
| `Sources\Rating` | Unit of the rating (`TS4YRating`), with its styles and resource scripts |
| `Sources\Tooltip` | Units of the tooltip (`TS4YTooltip`), with its styles and resource scripts |
| `Sources\Popover` | Units of the popover (`TS4YPopover`), with its styles and resource scripts; it uses units of `Sources\Tooltip` |
| `Sources\Alert` | Units of the alert (`TS4YAlert`) and its types, with its styles and resource scripts |
| `Sources\SegmentedButton` | Units of the segmented button (`TS4YSegmentedButton`) and its types, with its styles and resource scripts |
| `Sources\Expander` | Units of the Expander control (`TS4YExpander`), with its styles and resource scripts |
| `Sources\ColorSelector` | Units of the ColorSelector control (`TS4YColorSelector`) and the types of its event |
| `Sources\StepProgressBar` | Units of the StepProgressBar control (`TS4YStepProgressBar`) and its types, with its styles and resource scripts |
| `Sources\Grid` | Units of the grid (`TS4YGrid`), its presentation with the filter row and the footer, the filters with their syntax, the editors of the filters and its types |
| `Sources\Charts` | Units of the charts (`TS4YPieChart`, `TS4YBarChart`, `TS4YLineChart`), their types and their support of the LiveBindings, with their styles and resource scripts |
| `Sources\Gauges` | Units of the gauges (`TS4YLinearGauge`, `TS4YCircularGauge`, `TS4YLinearMeter`, `TS4YCircularMeter`, `TS4YSkinCircularGauge`, `TS4YSkinLinearGauge`) and their types, with their styles and resource scripts |
| `Sources\Design` | Design-time unit shared by all the controls of the suite (IDE splash screen and About box) |
| `Packages\D11`, `D12`, `D13` | Runtime and design-time packages and their project group, one folder for each Delphi version (11, 12, 13) |
| `Resources` | Resources compiled by the packages from the `.rc` files (styles of the Badge, the Avatar, the Card, the Toast, the Snackbar, the Rating, the Tooltip, the Popover, the Alert, the SegmentedButton, the Tag and the Chip, the Expander, the StepProgressBar, the gauges and the charts, Tool Palette icons, version information); created when the packages are built, not in the repository |
| `Graphics` | Source artwork: one folder for each control with its Tool Palette icon (24x24 bitmap, its SVG master and the resource script `XxxDesign.rc` compiled into the design-time package); `Soft4YouFMXControlSuite.svg` is the master of the icon of the suite, shown in the IDE splash screen and About box (`S4YSplash.bmp` and `S4YAbout.bmp`, 24x24), compiled with `Soft4You.FMX.Controls.SuiteD.rc` into `Soft4You.FMX.Controls.SuiteD.dcr` of each `Packages` folder |
| `Demos\HTMLEditor` | Sample FMX applications: `Desktop` (full demo), `Test` (HTML test files), `Icons` (toolbar icons of the desktop demo) |
| `Demos\FlexBox` | Sample FMX dashboard built with `TS4YFlexBox` |
| `Demos\BlockScrollBox` | Sample FMX application with `TS4YBlockScrollBox`: a page of blocks with a flexbox of cards, and the settings to make them overflow, add blocks and change their order |
| `Demos\Badge` | Sample FMX application with `TS4YBadge`: a counter and a text badge, and the settings to change them |
| `Demos\Avatar` | Sample FMX application with `TS4YAvatar`: a profile with a photo chosen with the camera button, a ring, a status dot and a badge, contacts with initials, the ready sizes, and the settings to change them |
| `Demos\Expander` | Sample FMX application with three `TS4YExpander`: a badge on the header, the animation and the header click |
| `Demos\StepProgressBar` | Sample FMX application with two `TS4YStepProgressBar`: the steps of an installation, moved by buttons, and the steps of a wizard, chosen with a click |
| `Demos\Gauges` | Sample FMX applications with `TS4YLinearGauge`, `TS4YCircularGauge`, `TS4YLinearMeter` and `TS4YCircularMeter`: the settings of the gauges and of the meters, and a gallery of examples |
| `Demos\Charts` | Sample FMX applications with `TS4YPieChart`, `TS4YBarChart` and `TS4YLineChart`: the settings of the charts, and a gallery of examples with a tab for the LiveBindings |
| `Demos\Tag` | Sample FMX application with `TS4YTag`, `TS4YChip`, `TS4YChipGroup` and `TS4YChipEdit`: the six kinds and the three variants, chips that choose several or one of a group, recipients with a picture that can be closed and added, tags and chips with an icon or a picture, chip groups that choose one or several, a chip edit for recipients, and the settings to change a sample tag |
| `Demos\Card` | Sample FMX application with `TS4YCard`: a card with a title, a subtitle, an avatar and a button in the header and two buttons in the footer, the elevations, a clickable card, and the settings to change them, with buttons that add and remove controls of the footer |
| `Demos\Toast` | Sample FMX application with `TS4YToast`: buttons that show a message, five messages together, a long one, one that stays until it is tapped and one without a component, and the settings (position, time, number of toasts together, width, margin, animation, pause) |
| `Demos\Snackbar` | Sample FMX application with `TS4YSnackbar`: messages of the four kinds, one with an action, one that is closed by the code with its id, a queue, and the settings (position, time, number of messages together, width, margin, animation, close button, pause) |
| `Demos\Skeleton` | Sample FMX application with `TS4YSkeleton`: a profile that is loaded for two seconds under the skeleton, and the settings (animation, direction, time, radius, height of the lines, colors, opacity, dark background) |
| `Demos\Rating` | Sample FMX application with `TS4YRating`: an editable rating and the settings (value, number of stars, step, size, space, animation, colors, clear, read only), read only ratings with decimals a large rating with half stars and a rating bound to a list of objects with the LiveBindings |
| `Demos\Tooltip` | Sample FMX application with `TS4YTooltip`: controls with hints (title and text, only the text, a long text, near the edges of the form) and the settings (placement, anchor, delays, width, arrow, fade in) |
| `Demos\Popover` | Sample FMX application with `TS4YPopover` and three frames of the application: filters with a header and a close button, an info frame that three buttons share, and a menu that opens at the mouse |
| `Demos\Alert` | Sample FMX application with `TS4YAlert`: an alert with the settings (kind, variant, title, message, action and its position, width, animation, close button, icon, an `OnClose` that keeps it open) and examples of the kinds and of the two variants, which close and move the content below |
| `Demos\SegmentedButton` | Sample FMX application with `TS4YSegmentedButton`: a segmented button with the settings (selection mode, variant, width of the segments, animation, size, icons, counts, a disabled item) and examples of the outlined variant with icons, of the multiple choice, of the counts and of the segments as wide as their text, with hints on the items |
| `Demos\Mobile` | Gallery of all the controls for the phones (Android, and Windows to try it on the computer): one page for each family of controls, changed with a swipe, with the HTML editor and the virtual keyboard, the filters of the grid, the expanders and the camera button of the avatar to use by hand, and gauges, charts and steps moved by timers |
| `Demos\Grid` | Sample FMX application with `TS4YGrid`: a list of objects filtered by the application with the operators of the filters, with the settings of the filter row, of the footer and of the order, a `TFDMemTable` filtered and sorted through the LiveBindings, and a dark style of a style book |
| `Docs\HTMLEditor` | Documentation of the HTML editor: [`README.md`](Docs/HTMLEditor/README.md) (installation, properties, methods, events), [`DeveloperGuide.md`](Docs/HTMLEditor/DeveloperGuide.md) (how to use the control, behaviour and warnings), `Architecture.md` (internals) |
| `Docs\FlexBox` | Documentation of the FlexBox control: [`README.md`](Docs/FlexBox/README.md) (installation, properties, examples) |
| `Docs\BlockScrollBox` | Documentation of the BlockScrollBox control: [`README.md`](Docs/BlockScrollBox/README.md) |
| `Docs\ColorSelector` | Documentation of the ColorSelector control: [`README.md`](Docs/ColorSelector/README.md) |
| `Docs\Badge` | Documentation of the Badge control: [`README.md`](Docs/Badge/README.md) |
| `Docs\Avatar` | Documentation of the Avatar control: [`README.md`](Docs/Avatar/README.md) |
| `Docs\Tag` | Documentation of the tag, the chip, the chip group and the chip edit: [`README.md`](Docs/Tag/README.md) |
| `Docs\Layouts` | Documentation of the layouts: [`README.md`](Docs/Layouts/README.md) |
| `Docs\ComboBox` | Documentation of the combo box: [`README.md`](Docs/ComboBox/README.md) |
| `Docs\Button` | Documentation of the button: [`README.md`](Docs/Button/README.md) |
| `Docs\Card` | Documentation of the card: [`README.md`](Docs/Card/README.md) |
| `Docs\Toast` | Documentation of the toast: [`README.md`](Docs/Toast/README.md) |
| `Docs\Snackbar` | Documentation of the snackbar: [`README.md`](Docs/Snackbar/README.md) |
| `Docs\Skeleton` | Documentation of the skeleton: [`README.md`](Docs/Skeleton/README.md) |
| `Docs\Rating` | Documentation of the rating: [`README.md`](Docs/Rating/README.md) |
| `Docs\Tooltip` | Documentation of the tooltip: [`README.md`](Docs/Tooltip/README.md) |
| `Docs\Popover` | Documentation of the popover: [`README.md`](Docs/Popover/README.md) |
| `Docs\Alert` | Documentation of the alert: [`README.md`](Docs/Alert/README.md) |
| `Docs\SegmentedButton` | Documentation of the segmented button: [`README.md`](Docs/SegmentedButton/README.md) |
| `Docs\Expander` | Documentation of the Expander control: [`README.md`](Docs/Expander/README.md) |
| `Docs\StepProgressBar` | Documentation of the StepProgressBar control: [`README.md`](Docs/StepProgressBar/README.md) |
| `Docs\Gauges` | Documentation of the gauges: [`README.md`](Docs/Gauges/README.md) |
| `Docs\Charts` | Documentation of the charts: [`README.md`](Docs/Charts/README.md) |
| `Docs\Grid` | Documentation of the grid: [`README.md`](Docs/Grid/README.md) |
| `Tests\FlexBox` | DUnitX tests of the FlexBox layout engine |
| `Tests\BlockScrollBox` | DUnitX tests of the block flow of `TS4YBlockScrollBox` |
| `Tests\Layouts` | DUnitX tests of `TS4YLayout`, `TS4YFlowLayout` and `TS4YSizeConstraints` |
| `Tests\ComboBox` | DUnitX tests of `TS4YComboBox` |
| `Tests\Button` | DUnitX tests of `TS4YButton` |
| `Tests\Expander` | DUnitX tests of `TS4YExpander` |
| `Tests\Card` | DUnitX tests of `TS4YCard` |
| `Tests\Toast` | DUnitX tests of `TS4YToast` |
| `Tests\Snackbar` | DUnitX tests of `TS4YSnackbar` |
| `Tests\Skeleton` | DUnitX tests of `TS4YSkeleton` |
| `Tests\Rating` | DUnitX tests of `TS4YRating` |
| `Tests\Tooltip` | DUnitX tests of `TS4YTooltip` |
| `Tests\Popover` | DUnitX tests of `TS4YPopover` |
| `Tests\Alert` | DUnitX tests of `TS4YAlert` |
| `Tests\SegmentedButton` | DUnitX tests of `TS4YSegmentedButton` |

---

## Requirements

- Delphi 11 Alexandria or newer with FireMonkey (FMX).
  The project files in `Packages\D12` and `Packages\D13` are copies of the Delphi 11 ones: the IDE upgrades them the first time it opens them. They have been built and installed on Delphi 12 and on Delphi 13.1.
- Optional: [Skia4Delphi](https://github.com/skia4delphi/skia4delphi) (MIT license), only for the unit `Soft4You.FMX.Controls.HTMLEditor.SVGRenderer.Skia` that renders SVG images (see [SVG images](Docs/HTMLEditor/README.md#svg-images)). The packages do not require it; its platform support (for example Delphi 12 for Android) applies to that unit.

---

## Installation

The suite has two packages, in a folder for each version of Delphi (`Packages\D11`, `D12`, `D13`):

| Package | Type | What to do |
|---|---|---|
| `Soft4You.FMX.Controls.Suite` | Runtime | **Build** (do not install) |
| `Soft4You.FMX.Controls.SuiteD` | Design time | **Build** and **Install** |

1. Open `Packages\D11\Soft4You.FMX.Controls.Suite.groupproj` (use `D12` or `D13` for those versions of Delphi). The group contains the two packages; the demos and the tests have a group of their own, `Demos\Soft4You.FMX.Controls.Demos.groupproj` and `Tests\Soft4You.FMX.Controls.Tests.groupproj`, the same for every version of Delphi.
2. Build the runtime package `Soft4You.FMX.Controls.Suite`.
3. Build and install the design-time package `Soft4You.FMX.Controls.SuiteD`. It registers the controls, their property editors and the splash screen and About box of the suite.
   The 64-bit IDE (Delphi 12.3 and newer) loads only packages built for Windows 64-bit: select the **Windows 64-bit** platform for both packages, build them, and install `Soft4You.FMX.Controls.SuiteD` from the 64-bit IDE. The 32-bit IDE needs the **Windows 32-bit** build, as before.
4. Add the folders of the controls you use (`Sources\HTMLEditor`, `Sources\FlexBox`, `Sources\Layouts`, `Sources\ComboBox`, `Sources\Button`, `Sources\Card`, `Sources\Toast`, `Sources\Snackbar`, `Sources\Skeleton`, `Sources\Rating`, `Sources\Tooltip`, `Sources\Popover`, `Sources\Alert`, `Sources\SegmentedButton`, `Sources\BlockScrollBox`, `Sources\Badge`, `Sources\Avatar`, `Sources\Tag`, `Sources\Expander`, `Sources\ColorSelector`, `Sources\StepProgressBar`, `Sources\Gauges`, `Sources\Charts`, `Sources\Grid`) to the Delphi library path; the FlexBox also needs `Sources\BlockScrollBox` and `Sources\Layouts`, to compile your own projects with their units. Add also the folder `Resources`: the packages compile into it the resources with the styles of the Badge, the Avatar, the Card, the Toast, the Snackbar, the Rating, the Tooltip, the Popover, the Alert, the SegmentedButton, the Tag and the Chip, the Expander, the StepProgressBar, the gauges and the charts, so build the packages before your projects. The demos find the units of the repository through the search path of their project.

The compiled units and the demo executables are written in `Bin`; the `.bpl` and `.dcp` files of the packages go to the shared folders of the IDE.

---

## Demos and tests

Each control has a sample application in `Demos\<Control>`. Install the packages first. `Demos\Mobile` shows all the controls together on a phone. The layout engine of `TS4YFlexBox` is covered by DUnitX tests (`Tests\FlexBox`), and so is the block flow of `TS4YBlockScrollBox` (`Tests\BlockScrollBox`).

---

## Versioning

The suite has a single version, the same for the two packages and for every version of Delphi. It is written in the version information of the packages (the properties of the `.bpl` file) as `Major.Minor.Release.Build`:

| Part | Changes when |
|---|---|
| `Major` | A rework or a structural change of the suite. A smaller change that is not compatible with the previous version, such as a type renamed, goes in the section **Breaking changes** of the [CHANGELOG](CHANGELOG.md) and changes the `Minor` |
| `Minor` | New controls or features. **Even** in the releases, **odd** in the development builds |
| `Release` | A release with fixes only |
| `Build` | Always `0` |

The releases are tagged on `main`, and their packages open in the **Release** configuration, with the version of the release (for example `1.2.0.0`). The `develop` branch opens in the **Debug** configuration, with an odd `Minor` (for example `1.3.0.0`): a package with an odd `Minor` is a development build, not a release. The IDE splash screen and About box show the version of the installed package, followed by "(development)" for a development build (the Debug configuration sets the "Debug build" flag of the version information). The changes of each release are listed in [CHANGELOG.md](CHANGELOG.md), and those that are not compatible under "Breaking changes".

---

## Contributing

Issues and pull requests are welcome: see [CONTRIBUTING.md](CONTRIBUTING.md) for how to report a problem, how to propose a change and the coding rules. Everyone taking part in the project follows the [code of conduct](CODE_OF_CONDUCT.md).

---

## License

Released under the **Mozilla Public License 2.0** (MPL-2.0) — see [LICENSE](LICENSE).

MPL-2.0 is a file-level copyleft license:

- you may use the controls, unmodified or modified, in open source and closed source applications, commercial or not;
- if you modify the source files of these controls and distribute the result (in source or binary form), you must make the source of your modified files available under the MPL-2.0, so that improvements flow back to the original component;
- your own files that merely use the controls are not affected and may stay under any license;
- if you distribute an application that contains the controls, even unmodified, you must tell its users where they can obtain the source code of the files of the suite: a link to this repository in the documentation or in the About box of the application is enough.

Copyright (c) 2023-2026 **Carlo Marona (Soft4You)**. The suite started in 2026; the Badge comes from earlier code (2023).

---

## Code documentation

The public API of every control is documented with DocXML comments (`/// <summary>`), which Delphi shows as Help Insight tooltips in the code editor. Behaviour and warnings that do not fit in a tooltip are in the documentation of each control, linked in the table above.

---

## AI-assisted development

The suite is the work of Carlo Marona (Soft4You), who designs and directs it. Artificial intelligence was used for part of the controls, through [Claude](https://www.anthropic.com/claude) (Anthropic) and Claude Code:

- `TS4YHTMLEditor`, `TS4YFlexBox`, `TS4YStepProgressBar`, `TS4YLinearGauge`, `TS4YCircularGauge`, `TS4YLinearMeter`, `TS4YCircularMeter`, `TS4YSkinCircularGauge`, `TS4YSkinLinearGauge`, `TS4YPieChart`, `TS4YBarChart` and `TS4YLineChart`, `TS4YAvatar`, `TS4YTag`, `TS4YChip`, `TS4YChipGroup`, `TS4YChipEdit`, `TS4YCard`, `TS4YToast`, `TS4YSnackbar`, `TS4YSkeleton`, `TS4YRating`, `TS4YTooltip`, `TS4YPopover`, `TS4YAlert` and `TS4YSegmentedButton` were developed with the assistance of Claude from the start.
- `TS4YBadge`, `TS4YExpander`, `TS4YColorSelector`, `TS4YGrid`, `TS4YLayout`, `TS4YFlowLayout`, `TS4YComboBox` and `TS4YButton` were first written by Carlo Marona and later refined with the assistance of Claude.

---

## Credits

- [Skia4Delphi](https://github.com/skia4delphi/skia4delphi) — MIT license, used by the optional SVG renderer unit.
- Demo toolbar icons: [Google Material Symbols](https://fonts.google.com/icons) — Apache License 2.0.
