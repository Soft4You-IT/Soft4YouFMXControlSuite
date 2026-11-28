program S4YRatingDemo;

uses
  System.StartUpCopy,
  FMX.Forms,
  RatingDemoMain in 'RatingDemoMain.pas' {RatingDemoForm};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TRatingDemoForm, RatingDemoForm);
  Application.Run;
end.
