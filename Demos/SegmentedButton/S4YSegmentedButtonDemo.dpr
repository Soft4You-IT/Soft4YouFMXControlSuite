program S4YSegmentedButtonDemo;

uses
  System.StartUpCopy,
  FMX.Forms,
  SegmentedButtonDemoMain in 'SegmentedButtonDemoMain.pas' {SegmentedButtonDemoForm};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TSegmentedButtonDemoForm, SegmentedButtonDemoForm);
  Application.Run;
end.
