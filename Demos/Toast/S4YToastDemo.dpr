program S4YToastDemo;

uses
  System.StartUpCopy,
  FMX.Forms,
  ToastDemoMain in 'ToastDemoMain.pas' {ToastDemoForm};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TToastDemoForm, ToastDemoForm);
  Application.Run;
end.
