program S4YTooltipDemo;

uses
  System.StartUpCopy,
  FMX.Forms,
  TooltipDemoMain in 'TooltipDemoMain.pas' {TooltipDemoForm};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TTooltipDemoForm, TooltipDemoForm);
  Application.Run;
end.
