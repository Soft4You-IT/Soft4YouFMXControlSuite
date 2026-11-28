program S4YSkeletonDemo;

uses
  System.StartUpCopy,
  FMX.Forms,
  SkeletonDemoMain in 'SkeletonDemoMain.pas' {SkeletonDemoForm};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TSkeletonDemoForm, SkeletonDemoForm);
  Application.Run;
end.
