program S4YSnackbarDemo;

uses
  System.StartUpCopy,
  FMX.Forms,
  SnackbarDemoMain in 'SnackbarDemoMain.pas' {SnackbarDemoForm};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TSnackbarDemoForm, SnackbarDemoForm);
  Application.Run;
end.
