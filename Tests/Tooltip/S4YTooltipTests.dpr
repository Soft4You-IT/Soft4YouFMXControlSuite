program S4YTooltipTests;

{$APPTYPE CONSOLE}
{$STRONGLINKTYPES ON}

uses
  System.SysUtils,
  DUnitX.Loggers.Console,
  DUnitX.TestFramework,
  Soft4You.FMX.Controls.Tooltip.Types in '..\..\Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Types.pas',
  Soft4You.FMX.Controls.Tooltip.Placement in '..\..\Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Placement.pas',
  Soft4You.FMX.Controls.Tooltip.Layer in '..\..\Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Layer.pas',
  Soft4You.FMX.Controls.Tooltip.Native in '..\..\Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Native.pas',
  Soft4You.FMX.Controls.Tooltip.Strings in '..\..\Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.Strings.pas',
  Soft4You.FMX.Controls.Tooltip.View in '..\..\Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.View.pas',
  Soft4You.FMX.Controls.Tooltip in '..\..\Sources\Tooltip\Soft4You.FMX.Controls.Tooltip.pas',
  Soft4You.FMX.Controls.Tooltip.Tests in 'Soft4You.FMX.Controls.Tooltip.Tests.pas';

var
  LRunner: ITestRunner;
  LResults: IRunResults;
  LLogger: ITestLogger;
begin
  try
    TDUnitX.CheckCommandLine;
    LRunner := TDUnitX.CreateRunner;
    LLogger := TDUnitXConsoleLogger.Create(True);
    LRunner.AddLogger(LLogger);
    LRunner.FailsOnNoAsserts := False;
    LResults := LRunner.Execute;

    if not LResults.AllPassed then
    begin
      System.ExitCode := EXIT_ERRORS;
    end;

    // Keeps the window open when the tests run from the IDE
    if DebugHook <> 0 then
    begin
      System.Write('Done. Press Enter to exit.');
      System.Readln;
    end;
  except
    on E: Exception do
    begin
      System.Writeln(E.ClassName, ': ', E.Message);
      System.ExitCode := EXIT_ERRORS;
    end;
  end;
end.