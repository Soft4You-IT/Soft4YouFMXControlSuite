program S4YAlertDemo;

uses
  System.StartUpCopy,
  FMX.Forms,
  AlertDemoMain in 'AlertDemoMain.pas' {AlertDemoForm};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TAlertDemoForm, AlertDemoForm);
  Application.Run;
end.
