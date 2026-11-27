program S4YCardDemo;

uses
  System.StartUpCopy,
  FMX.Forms,
  CardDemoMain in 'CardDemoMain.pas' {CardDemoForm};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TCardDemoForm, CardDemoForm);
  Application.Run;
end.