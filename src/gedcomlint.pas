program gedcomlint;
{$mode objfpc}{$H+}
uses SysUtils, Classes;

var
  InPath, CsvPath, CleanPath, A: string;
  I: Integer;
  SL: TStringList;

begin
  CsvPath := '';
  CleanPath := '';
  if ParamCount < 1 then
  begin
    Writeln('usage: gedcomlint <input.ged> [--csv issues.csv] [--clean clean.ged]');
    Halt(2);
  end;
  InPath := ParamStr(1);
  I := 2;
  while I <= ParamCount do
  begin
    A := ParamStr(I);
    if A = '--csv' then
    begin
      Inc(I);
      if I > ParamCount then
      begin
        Writeln(StdErr, 'error: --csv needs a path');
        Halt(2);
      end;
      CsvPath := ParamStr(I);
    end
    else if A = '--clean' then
    begin
      Inc(I);
      if I > ParamCount then
      begin
        Writeln(StdErr, 'error: --clean needs a path');
        Halt(2);
      end;
      CleanPath := ParamStr(I);
    end
    else
    begin
      Writeln(StdErr, 'error: unknown argument ', A);
      Halt(2);
    end;
    Inc(I);
  end;
  if not FileExists(InPath) then
  begin
    Writeln(StdErr, 'error: file not found: ', InPath);
    Halt(2);
  end;
  SL := TStringList.Create;
  try
    SL.LoadFromFile(InPath);
    Writeln('gedcomlint 0.1 lines=', SL.Count);
    if CsvPath <> '' then Writeln('csv=', CsvPath);
    if CleanPath <> '' then Writeln('clean=', CleanPath);
  finally
    SL.Free;
  end;
end.
