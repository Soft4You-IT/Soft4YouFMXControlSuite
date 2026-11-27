unit CardDemoMain;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  FMX.Types,
  FMX.Controls,
  FMX.Forms,
  FMX.Controls.Presentation,
  FMX.StdCtrls,
  FMX.Edit,
  FMX.EditBox,
  FMX.SpinBox,
  FMX.ListBox,
  FMX.Layouts,
  FMX.Menus,
  Soft4You.FMX.Controls.Badge,
  Soft4You.FMX.Controls.Avatar,
  Soft4You.FMX.Controls.Card;

type
  TCardDemoForm = class(TForm)
    DemoLayout: TLayout;
    DemoCard: TS4YCard;
    DemoAvatar: TS4YAvatar;
    CancelButton: TButton;
    SaveButton: TButton;
    ContentLabel: TLabel;
    ClickResultLabel: TLabel;
    ActionResultLabel: TLabel;
    RestoreButton: TButton;
    ElevationTitleLabel: TLabel;
    FlatCard: TS4YCard;
    RaisedCard: TS4YCard;
    HighCard: TS4YCard;
    HintLabel: TLabel;
    SettingsPanel: TPanel;
    TitleLabel: TLabel;
    TitleEdit: TEdit;
    SubtitleLabel: TLabel;
    SubtitleEdit: TEdit;
    ElevationLabel: TLabel;
    ElevationComboBox: TComboBox;
    ColorsLabel: TLabel;
    ColorsComboBox: TComboBox;
    CornerRadiusLabel: TLabel;
    CornerRadiusSpinBox: TSpinBox;
    ControlSpacingLabel: TLabel;
    ControlSpacingSpinBox: TSpinBox;
    ShowFooterCheckBox: TCheckBox;
    ClickableCheckBox: TCheckBox;
    ShowAvatarCheckBox: TCheckBox;
    ShowMenuCheckBox: TCheckBox;
    AddButtonButton: TButton;
    RemoveButtonButton: TButton;
    ActionsPopupMenu: TPopupMenu;
    ShipMenuItem: TMenuItem;
    DuplicateMenuItem: TMenuItem;
    DeleteMenuItem: TMenuItem;
    procedure AddButtonButtonClick(Sender: TObject);
    procedure ClickableCheckBoxChange(Sender: TObject);
    procedure ColorsComboBoxChange(Sender: TObject);
    procedure ControlSpacingSpinBoxChange(Sender: TObject);
    procedure CornerRadiusSpinBoxChange(Sender: TObject);
    procedure DeleteMenuItemClick(Sender: TObject);
    procedure DemoCardClick(Sender: TObject);
    procedure DemoCardMenuButtonClick(Sender: TObject);
    procedure DuplicateMenuItemClick(Sender: TObject);
    procedure ElevationComboBoxChange(Sender: TObject);
    procedure RemoveButtonButtonClick(Sender: TObject);
    procedure RestoreButtonClick(Sender: TObject);
    procedure ShipMenuItemClick(Sender: TObject);
    procedure ShowAvatarCheckBoxChange(Sender: TObject);
    procedure ShowFooterCheckBoxChange(Sender: TObject);
    procedure ShowMenuCheckBoxChange(Sender: TObject);
    procedure SubtitleEditChangeTracking(Sender: TObject);
    procedure TitleEditChangeTracking(Sender: TObject);
  private
    FClickCount: Integer;
    FExtraButtonCount: Integer;
  end;

var
  CardDemoForm: TCardDemoForm;

implementation

{$R *.fmx}

procedure TCardDemoForm.AddButtonButtonClick(Sender: TObject);
var
  LButton: TButton;
begin
  // The card places the buttons of FooterControls, from the end, in the order of the list
  Inc(FExtraButtonCount);

  LButton := TButton.Create(Self);
  LButton.Text := 'Extra ' + IntToStr(FExtraButtonCount);
  LButton.SetBounds(0, 0, 72, 32);
  DemoCard.FooterControls.Add(LButton);
end;

procedure TCardDemoForm.ClickableCheckBoxChange(Sender: TObject);
begin
  // A clickable card takes the focus, shows the hover and the pressed state, and Enter or Space click it
  DemoCard.Clickable := ClickableCheckBox.IsChecked;
end;

procedure TCardDemoForm.ColorsComboBoxChange(Sender: TObject);
begin
  // Null gives back the colors of the style
  case ColorsComboBox.ItemIndex of
    1:
    begin
      DemoCard.BackgroundColor := $FFFFF8E1;
      DemoCard.BorderColor := $FFFFE0B2;
    end;
    2:
    begin
      DemoCard.BackgroundColor := $FFE3F2FD;
      DemoCard.BorderColor := $FF90CAF9;
    end;
  else
    begin
      DemoCard.BackgroundColor := TAlphaColors.Null;
      DemoCard.BorderColor := TAlphaColors.Null;
    end;
  end;
end;

procedure TCardDemoForm.ControlSpacingSpinBoxChange(Sender: TObject);
begin
  DemoCard.ControlSpacing := ControlSpacingSpinBox.Value;
end;

procedure TCardDemoForm.CornerRadiusSpinBoxChange(Sender: TObject);
begin
  // A negative radius is the one of the style
  DemoCard.CornerRadius := CornerRadiusSpinBox.Value;
end;

procedure TCardDemoForm.DeleteMenuItemClick(Sender: TObject);
begin
  // The card goes away, and a button gives it back
  DemoCard.Visible := False;
  RestoreButton.Visible := True;
  ActionResultLabel.Text := 'Order 1042 deleted.';
end;

procedure TCardDemoForm.DemoCardMenuButtonClick(Sender: TObject);
var
  LPoint: TPointF;
begin
  // The menu opens under the menu button, whose place the card knows
  LPoint := DemoCard.MenuButtonPopupPoint;
  ActionsPopupMenu.Popup(LPoint.X, LPoint.Y);
end;

procedure TCardDemoForm.DuplicateMenuItemClick(Sender: TObject);
begin
  ActionResultLabel.Text := 'Order 1042 duplicated.';
end;

procedure TCardDemoForm.DemoCardClick(Sender: TObject);
begin
  Inc(FClickCount);
  ClickResultLabel.Text := 'Clicked ' + IntToStr(FClickCount) + ' times';
end;

procedure TCardDemoForm.ElevationComboBoxChange(Sender: TObject);
begin
  // The items are the elevations 0 to 3
  DemoCard.Elevation := ElevationComboBox.ItemIndex;
end;

procedure TCardDemoForm.RemoveButtonButtonClick(Sender: TObject);
var
  LButton: TControl;
begin
  if FExtraButtonCount = 0 then
  begin
    Exit;
  end;

  // The last item of the list is the last button added: freeing the control removes its item
  LButton := DemoCard.FooterControls[DemoCard.FooterControls.Count - 1].Control;
  Dec(FExtraButtonCount);
  LButton.Free;
end;

procedure TCardDemoForm.RestoreButtonClick(Sender: TObject);
begin
  DemoCard.Visible := True;
  RestoreButton.Visible := False;
  SubtitleEdit.Text := 'Placed today';
  ActionResultLabel.Text := 'Open the menu of the card.';
end;

procedure TCardDemoForm.ShipMenuItemClick(Sender: TObject);
begin
  // The edit of the settings follows the subtitle, so the two stay the same
  SubtitleEdit.Text := 'Shipped today';
  ActionResultLabel.Text := 'Order 1042 marked as shipped.';
end;

procedure TCardDemoForm.ShowAvatarCheckBoxChange(Sender: TObject);
begin
  // A control that is not visible takes no room in its part
  DemoAvatar.Visible := ShowAvatarCheckBox.IsChecked;
end;

procedure TCardDemoForm.ShowFooterCheckBoxChange(Sender: TObject);
begin
  // The footer, its line and its buttons go with it
  DemoCard.ShowFooter := ShowFooterCheckBox.IsChecked;
end;

procedure TCardDemoForm.ShowMenuCheckBoxChange(Sender: TObject);
begin
  DemoCard.ShowMenuButton := ShowMenuCheckBox.IsChecked;
end;

procedure TCardDemoForm.SubtitleEditChangeTracking(Sender: TObject);
begin
  DemoCard.Subtitle := SubtitleEdit.Text;
end;

procedure TCardDemoForm.TitleEditChangeTracking(Sender: TObject);
begin
  DemoCard.Title := TitleEdit.Text;
end;

end.
