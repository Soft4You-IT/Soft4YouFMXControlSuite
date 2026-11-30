program S4YPopoverDemo;

uses
  System.StartUpCopy,
  FMX.Forms,
  PopoverDemoMain in 'PopoverDemoMain.pas' {PopoverDemoForm},
  PopoverDemoFilter in 'PopoverDemoFilter.pas' {FilterFrame: TFrame},
  PopoverDemoInfo in 'PopoverDemoInfo.pas' {InfoFrame: TFrame},
  PopoverDemoMenu in 'PopoverDemoMenu.pas' {MenuFrame: TFrame};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TPopoverDemoForm, PopoverDemoForm);
  Application.Run;
end.
