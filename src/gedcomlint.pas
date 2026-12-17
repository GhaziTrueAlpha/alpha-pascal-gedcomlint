program gedcomlint;
{$mode objfpc}{$H+}
uses SysUtils, Classes;

const
  UTF8BOM = #$EF#$BB#$BF;

type
  TLine = record
    Level: Integer;
    Xref, Tag, Value, Raw: string;
    LineNo: Integer;
  end;
  TRecInfo = record
    Xref, RecType: string;
    RecordLine: Integer;
    HasBirth, HasDeath, HasMarr: Boolean;
    BirthLo, BirthHi, DeathLo, DeathHi, MarrLo, MarrHi: Integer;
  end;
  TIssue = record
    Sev, Code, Detail, RecId: string;
    LineNo: Integer;
  end;

var
  InPath, CsvPath, CleanPath, A: string;
  Lines: array of TLine;
  Recs: array of TRecInfo;
  Issues: array of TIssue;
  WorkList: TStringList;
  IssueCount, ErrCount, WarnCount, I, K, IndiCount, FamCount: Integer;

procedure AddIssue(const Sev, Code, Detail, RecId: string; LineNo: Integer);
begin
  if IssueCount >= Length(Issues) then
    SetLength(Issues, IssueCount + 32 + IssueCount div 2);
  Issues[IssueCount].Sev := Sev;
  Issues[IssueCount].Code := Code;
  Issues[IssueCount].Detail := Detail;
  Issues[IssueCount].RecId := RecId;
  Issues[IssueCount].LineNo := LineNo;
  Inc(IssueCount);
end;

function FindRec(const Xref: string): Integer;
var N: Integer;
begin
  Result := -1;
  for N := 0 to High(Recs) do
    if Recs[N].Xref = Xref then begin Result := N; Exit; end;
end;

function NextToken(var S: string): string;
var P: Integer;
begin
  S := TrimLeft(S);
  P := Pos(' ', S);
  if P = 0 then begin Result := S; S := ''; end
  else begin Result := Copy(S, 1, P - 1); S := TrimLeft(Copy(S, P + 1, MaxInt)); end;
end;

function LooksLikeXref(const S: string): Boolean;
begin
  Result := (Length(S) >= 3) and (S[1] = '@') and (S[Length(S)] = '@') and
    (Pos('@', Copy(S, 2, Length(S) - 2)) = 0);
end;

function FirstRef(const V: string): string;
var S: string; P: Integer;
begin
  S := Trim(V);
  P := Pos(' ', S);
  if P > 0 then S := Copy(S, 1, P - 1);
  Result := S;
end;

function ValidTag(const T: string): Boolean;
var N: Integer;
begin
  Result := False;
  if T = '' then Exit;
  if not (T[1] in ['A'..'Z', '_']) then Exit;
  for N := 2 to Length(T) do
    if not (T[N] in ['A'..'Z', '0'..'9', '_']) then Exit;
  Result := True;
end;

procedure ParseLine(const Raw: string; LineNo: Integer; var L: TLine);
var S, T1, T2: string;
begin
  L.Level := -1; L.Xref := ''; L.Tag := ''; L.Value := '';
  L.Raw := Raw; L.LineNo := LineNo;
  S := TrimLeft(Raw);
  if S = '' then Exit;
  T1 := NextToken(S);
  if not TryStrToInt(T1, L.Level) or (L.Level < 0) then begin L.Level := -1; Exit; end;
  T2 := NextToken(S);
  if (Length(T2) >= 2) and (T2[1] = '@') and (T2[Length(T2)] = '@') then
  begin L.Xref := T2; L.Tag := NextToken(S); end
  else begin L.Xref := ''; L.Tag := T2; end;
  L.Value := TrimRight(S);
end;

procedure TokenizeLines(SL: TStringList);
var
  N, PrevLevel: Integer;
  Raw: string;
  L: TLine;
  HavePrev: Boolean;
begin
  SetLength(Lines, 0);
  PrevLevel := -1;
  HavePrev := False;
  for N := 0 to SL.Count - 1 do
  begin
    Raw := SL[N];
    if N = 0 then
      if Copy(Raw, 1, 3) = UTF8BOM then Delete(Raw, 1, 3);
    if Trim(Raw) = '' then Continue;
    ParseLine(Raw, N + 1, L);
    if L.Level < 0 then
      AddIssue('ERROR', 'BAD_LINE', 'cannot parse level or tag', '', L.LineNo)
    else
    begin
      if (not HavePrev) and (L.Level <> 0) then
        AddIssue('ERROR', 'LEVEL_START', 'first GEDCOM line must be level 0', '', L.LineNo)
      else if HavePrev and (L.Level > PrevLevel + 1) then
        AddIssue('ERROR', 'LEVEL_JUMP', 'level jumps by more than one from ' + IntToStr(PrevLevel), '', L.LineNo);
      PrevLevel := L.Level;
      HavePrev := True;
      if L.Tag = '' then
        AddIssue('ERROR', 'BAD_LINE', 'missing tag', L.Xref, L.LineNo)
      else if not ValidTag(L.Tag) then
        AddIssue('ERROR', 'BAD_TAG', 'invalid tag ' + L.Tag, L.Xref, L.LineNo);
      if (L.Xref <> '') and not LooksLikeXref(L.Xref) then
        AddIssue('ERROR', 'BAD_XREF', 'invalid record id ' + L.Xref, '', L.LineNo);
    end;
    SetLength(Lines, Length(Lines) + 1);
    Lines[High(Lines)] := L;
  end;
end;

function RecLastLine(R: Integer): Integer;
var N: Integer;
begin
  Result := High(Lines);
  for N := Recs[R].RecordLine + 1 to High(Lines) do
    if Lines[N].Level = 0 then begin Result := N - 1; Exit; end;
end;

function FamilyHasRef(FamIdx: Integer; const Tag1, Tag2, RefXref: string): Boolean;
var N, Last: Integer;
begin
  Result := False;
  if FamIdx < 0 then Exit;
  Last := RecLastLine(FamIdx);
  for N := Recs[FamIdx].RecordLine + 1 to Last do
    if (Lines[N].Level = 1) and ((Lines[N].Tag = Tag1) or ((Tag2 <> '') and (Lines[N].Tag = Tag2))) then
      if FirstRef(Lines[N].Value) = RefXref then begin Result := True; Exit; end;
end;

function IndiHasFamilyEdge(IndiIdx: Integer; const Tag, FamXref: string): Boolean;
var N, Last: Integer;
begin
  Result := False;
  if IndiIdx < 0 then Exit;
  Last := RecLastLine(IndiIdx);
  for N := Recs[IndiIdx].RecordLine + 1 to Last do
    if (Lines[N].Level = 1) and (Lines[N].Tag = Tag) and (FirstRef(Lines[N].Value) = FamXref) then
      begin Result := True; Exit; end;
end;

function HasEarlierLink(RecLine, BeforeLine: Integer; const Tag, Ref: string): Boolean;
var N: Integer;
begin
  Result := False;
  for N := RecLine + 1 to BeforeLine - 1 do
    if (Lines[N].Level = 1) and (Lines[N].Tag = Tag) and (FirstRef(Lines[N].Value) = Ref) then
      begin Result := True; Exit; end;
end;

function FamilyMemberIdx(FamIdx: Integer; const Tag: string): Integer;
var N, Last: Integer; Ref: string;
begin
  Result := -1;
  if FamIdx < 0 then Exit;
  Last := RecLastLine(FamIdx);
  for N := Recs[FamIdx].RecordLine + 1 to Last do
    if (Lines[N].Level = 1) and (Lines[N].Tag = Tag) then
    begin
      Ref := FirstRef(Lines[N].Value);
      if LooksLikeXref(Ref) then
      begin
        Result := FindRec(Ref);
        if Result >= 0 then
        begin
          if Recs[Result].RecType <> 'INDI' then Result := -1;
          Exit;
        end;
        Result := -1;
      end;
    end;
end;

function ExtractYear(const S: string): Integer;
var N, J, Y: Integer; Digits: string;
begin
  Result := 0;
  N := 1;
  while N <= Length(S) do
  begin
    if S[N] in ['0'..'9'] then
    begin
      J := N;
      Digits := '';
      while (J <= Length(S)) and (S[J] in ['0'..'9']) do
      begin Digits := Digits + S[J]; Inc(J); end;
      if Length(Digits) = 4 then
      begin
        Y := StrToIntDef(Digits, 0);
        if (Y >= 1000) and (Y <= 2999) then begin Result := Y; Exit; end;
      end;
      N := J;
    end
    else Inc(N);
  end;
end;

function ParseDateRange(const S: string; out Lo, Hi: Integer): Boolean;
var U: string; P, Y, Tmp: Integer;
begin
  Result := False; Lo := 0; Hi := 0;
  U := UpperCase(Trim(S));
  if U = '' then Exit;
  if Copy(U, 1, 4) = 'BET ' then
  begin
    P := Pos(' AND ', U);
    if P = 0 then Exit;
    Y := ExtractYear(Copy(U, 5, P - 5));
    if Y = 0 then Exit;
    Lo := Y;
    Y := ExtractYear(Copy(U, P + 5, MaxInt));
    if Y = 0 then Exit;
    Hi := Y;
    if Lo > Hi then begin Tmp := Lo; Lo := Hi; Hi := Tmp; end;
    Result := True; Exit;
  end;
  if Copy(U, 1, 4) = 'BEF ' then
  begin Y := ExtractYear(Copy(U, 5, MaxInt)); if Y = 0 then Exit; Lo := 0; Hi := Y; Result := True; Exit; end;
  if Copy(U, 1, 4) = 'AFT ' then
  begin Y := ExtractYear(Copy(U, 5, MaxInt)); if Y = 0 then Exit; Lo := Y; Hi := 9999; Result := True; Exit; end;
  if Copy(U, 1, 4) = 'ABT ' then
  begin
    Y := ExtractYear(Copy(U, 5, MaxInt));
    if Y = 0 then Exit;
    Lo := Y - 1; if Lo < 0 then Lo := 0;
    Hi := Y + 1; if Hi > 2999 then Hi := 2999;
    Result := True; Exit;
  end;
  Y := ExtractYear(U);
  if Y > 0 then begin Lo := Y; Hi := Y; Result := True; end;
end;

procedure BuildRecords;
var N, C: Integer;
begin
  SetLength(Recs, 0);
  for N := 0 to High(Lines) do
    if (Lines[N].Level = 0) and (Lines[N].Tag <> '') and ValidTag(Lines[N].Tag) then
    begin
      if Lines[N].Xref <> '' then
      begin
        if not LooksLikeXref(Lines[N].Xref) then Continue;
        if FindRec(Lines[N].Xref) >= 0 then
          AddIssue('ERROR', 'DUP_XREF', 'duplicate record id ' + Lines[N].Xref, Lines[N].Xref, Lines[N].LineNo)
        else
        begin
          C := Length(Recs);
          SetLength(Recs, C + 1);
          Recs[C] := Default(TRecInfo);
          Recs[C].Xref := Lines[N].Xref;
          Recs[C].RecType := Lines[N].Tag;
          Recs[C].RecordLine := N;
        end;
      end
      else if (Lines[N].Tag <> 'HEAD') and (Lines[N].Tag <> 'TRLR') then
        AddIssue('ERROR', 'MISSING_XREF', 'top-level ' + Lines[N].Tag + ' record has no id', '', Lines[N].LineNo);
    end;
end;

procedure CheckLinks;
var
  R, N, Last, T, HusbCount, WifeCount: Integer;
  Tag, Ref, FamRef: string;
  HasRef: Boolean;
begin
  for R := 0 to High(Recs) do
  begin
    if Recs[R].RecType = 'INDI' then
    begin
      Last := RecLastLine(R);
      for N := Recs[R].RecordLine + 1 to Last do
        if (Lines[N].Level = 1) and ((Lines[N].Tag = 'FAMC') or (Lines[N].Tag = 'FAMS')) then
        begin
          Tag := Lines[N].Tag;
          Ref := FirstRef(Lines[N].Value);
          if HasEarlierLink(Recs[R].RecordLine, N, Tag, Ref) then
            AddIssue('WARNING', 'DUP_LINK', Tag + ' ' + Ref + ' is listed more than once', Recs[R].Xref, Lines[N].LineNo);
          if not LooksLikeXref(Ref) then
            AddIssue('ERROR', 'BAD_REF', Tag + ' has malformed family reference', Recs[R].Xref, Lines[N].LineNo)
          else
          begin
            T := FindRec(Ref);
            if T < 0 then
              AddIssue('ERROR', 'ORPHAN_LINK', Tag + ' references missing ' + Ref, Recs[R].Xref, Lines[N].LineNo)
            else if Recs[T].RecType <> 'FAM' then
              AddIssue('ERROR', 'WRONG_TYPE', Tag + ' must reference FAM not ' + Recs[T].RecType, Recs[R].Xref, Lines[N].LineNo)
            else
            begin
              if Tag = 'FAMC' then HasRef := FamilyHasRef(T, 'CHIL', '', Recs[R].Xref)
              else HasRef := FamilyHasRef(T, 'HUSB', 'WIFE', Recs[R].Xref);
              if not HasRef then
                AddIssue('ERROR', 'ASYMMETRIC_LINK', Tag + ' ' + Ref + ' is not reciprocated by family', Recs[R].Xref, Lines[N].LineNo);
            end;
          end;
        end;
    end
    else if Recs[R].RecType = 'FAM' then
    begin
      Last := RecLastLine(R);
      HusbCount := 0; WifeCount := 0;
      for N := Recs[R].RecordLine + 1 to Last do
        if (Lines[N].Level = 1) and ((Lines[N].Tag = 'HUSB') or (Lines[N].Tag = 'WIFE') or (Lines[N].Tag = 'CHIL')) then
        begin
          Tag := Lines[N].Tag;
          Ref := FirstRef(Lines[N].Value);
          if HasEarlierLink(Recs[R].RecordLine, N, Tag, Ref) then
            AddIssue('WARNING', 'DUP_LINK', Tag + ' ' + Ref + ' is listed more than once', Recs[R].Xref, Lines[N].LineNo);
          if Tag = 'HUSB' then Inc(HusbCount);
          if Tag = 'WIFE' then Inc(WifeCount);
          if not LooksLikeXref(Ref) then
            AddIssue('ERROR', 'BAD_REF', Tag + ' has malformed individual reference', Recs[R].Xref, Lines[N].LineNo)
          else
          begin
            T := FindRec(Ref);
            if T < 0 then
              AddIssue('ERROR', 'ORPHAN_LINK', Tag + ' references missing ' + Ref, Recs[R].Xref, Lines[N].LineNo)
            else if Recs[T].RecType <> 'INDI' then
              AddIssue('ERROR', 'WRONG_TYPE', Tag + ' must reference INDI not ' + Recs[T].RecType, Recs[R].Xref, Lines[N].LineNo)
            else
            begin
              FamRef := Recs[R].Xref;
              if Tag = 'CHIL' then HasRef := IndiHasFamilyEdge(T, 'FAMC', FamRef)
              else HasRef := IndiHasFamilyEdge(T, 'FAMS', FamRef);
              if not HasRef then
                AddIssue('ERROR', 'ASYMMETRIC_LINK', Tag + ' ' + Ref + ' lacks back-reference to ' + FamRef, Recs[R].Xref, Lines[N].LineNo);
            end;
          end;
        end;
      if (HusbCount = 0) and (WifeCount = 0) then
        AddIssue('WARNING', 'FAM_NO_SPOUSE', 'family has no HUSB or WIFE', Recs[R].Xref, Recs[R].RecordLine + 1);
      if (HusbCount > 1) or (WifeCount > 1) then
        AddIssue('ERROR', 'FAM_MULTI_SPOUSE', 'family lists more than one HUSB or WIFE', Recs[R].Xref, Recs[R].RecordLine + 1);
    end;
  end;
end;

procedure ExtractDates;
var
  R, N, Last, Lo, Hi: Integer;
  Ev: string;
begin
  for R := 0 to High(Recs) do
  begin
    Ev := '';
    Last := RecLastLine(R);
    for N := Recs[R].RecordLine + 1 to Last do
    begin
      if Lines[N].Level = 1 then
      begin
        if (Lines[N].Tag = 'BIRT') or (Lines[N].Tag = 'DEAT') or (Lines[N].Tag = 'MARR') then
          Ev := Lines[N].Tag
        else Ev := '';
      end
      else if (Lines[N].Level = 2) and (Lines[N].Tag = 'DATE') and (Ev <> '') then
      begin
        if ParseDateRange(Lines[N].Value, Lo, Hi) then
        begin
          if (Recs[R].RecType = 'INDI') and (Ev = 'BIRT') and (not Recs[R].HasBirth) then
          begin Recs[R].HasBirth := True; Recs[R].BirthLo := Lo; Recs[R].BirthHi := Hi; end
          else if (Recs[R].RecType = 'INDI') and (Ev = 'DEAT') and (not Recs[R].HasDeath) then
          begin Recs[R].HasDeath := True; Recs[R].DeathLo := Lo; Recs[R].DeathHi := Hi; end
          else if (Recs[R].RecType = 'FAM') and (Ev = 'MARR') and (not Recs[R].HasMarr) then
          begin Recs[R].HasMarr := True; Recs[R].MarrLo := Lo; Recs[R].MarrHi := Hi; end;
        end
        else
          AddIssue('WARNING', 'BAD_DATE', 'unrecognized DATE value in ' + Ev + ': ' + Lines[N].Value,
            Recs[R].Xref, Lines[N].LineNo);
      end;
    end;
  end;
end;

procedure CheckChronology;
var
  R, N, Last, Ch, Mo, Fa: Integer;
  Ref: string;
begin
  for R := 0 to High(Recs) do
  begin
    if (Recs[R].RecType = 'INDI') and Recs[R].HasBirth and Recs[R].HasDeath then
      if Recs[R].DeathHi < Recs[R].BirthLo then
        AddIssue('ERROR', 'DEATH_BEFORE_BIRTH', 'death ' + IntToStr(Recs[R].DeathHi) +
          ' precedes birth ' + IntToStr(Recs[R].BirthLo), Recs[R].Xref, Recs[R].RecordLine + 1);
    if Recs[R].RecType = 'FAM' then
    begin
      Mo := FamilyMemberIdx(R, 'WIFE');
      Fa := FamilyMemberIdx(R, 'HUSB');
      if Recs[R].HasMarr then
      begin
        if (Fa >= 0) and Recs[Fa].HasBirth and (Recs[R].MarrHi < Recs[Fa].BirthLo) then
          AddIssue('ERROR', 'MARRIAGE_BEFORE_BIRTH', 'marriage precedes husband birth', Recs[R].Xref, Recs[R].RecordLine + 1);
        if (Mo >= 0) and Recs[Mo].HasBirth and (Recs[R].MarrHi < Recs[Mo].BirthLo) then
          AddIssue('ERROR', 'MARRIAGE_BEFORE_BIRTH', 'marriage precedes wife birth', Recs[R].Xref, Recs[R].RecordLine + 1);
      end;
      Last := RecLastLine(R);
      for N := Recs[R].RecordLine + 1 to Last do
        if (Lines[N].Level = 1) and (Lines[N].Tag = 'CHIL') then
        begin
          Ref := FirstRef(Lines[N].Value);
          Ch := FindRec(Ref);
          if (Ch >= 0) and (Recs[Ch].RecType = 'INDI') and Recs[Ch].HasBirth and (Recs[Ch].BirthLo > 0) then
          begin
            if (Fa >= 0) and Recs[Fa].HasBirth then
            begin
              if Recs[Fa].HasDeath and (Recs[Ch].BirthLo > Recs[Fa].DeathHi) then
                AddIssue('ERROR', 'CHILD_AFTER_DEATH', 'child birth after father death', Recs[Ch].Xref, Lines[N].LineNo);
              if (Recs[Fa].BirthLo > 0) and (Recs[Fa].BirthHi < 3000) and
                 (Recs[Ch].BirthLo - Recs[Fa].BirthHi < 13) then
                AddIssue('ERROR', 'PARENT_TOO_YOUNG', 'father too young for child birth', Recs[Ch].Xref, Lines[N].LineNo);
            end;
            if (Mo >= 0) and Recs[Mo].HasBirth then
            begin
              if Recs[Mo].HasDeath and (Recs[Ch].BirthLo > Recs[Mo].DeathHi) then
                AddIssue('ERROR', 'CHILD_AFTER_DEATH', 'child birth after mother death', Recs[Ch].Xref, Lines[N].LineNo);
              if (Recs[Mo].BirthLo > 0) and (Recs[Mo].BirthHi < 3000) and
                 (Recs[Ch].BirthLo - Recs[Mo].BirthHi < 12) then
                AddIssue('ERROR', 'PARENT_TOO_YOUNG', 'mother too young for child birth', Recs[Ch].Xref, Lines[N].LineNo);
            end;
          end;
        end;
    end;
  end;
end;

function IssueLess(const A, B: TIssue): Boolean;
begin
  if A.LineNo <> B.LineNo then begin Result := A.LineNo < B.LineNo; Exit; end;
  if A.Code <> B.Code then begin Result := A.Code < B.Code; Exit; end;
  if A.RecId <> B.RecId then begin Result := A.RecId < B.RecId; Exit; end;
  Result := A.Detail < B.Detail;
end;

function SameIssue(const A, B: TIssue): Boolean;
begin
  Result := (A.LineNo = B.LineNo) and (A.Code = B.Code) and (A.RecId = B.RecId) and
    (A.Detail = B.Detail) and (A.Sev = B.Sev);
end;

procedure SortAndDedupeIssues;
var
  N, J, OutN: Integer;
  Tmp: TIssue;
begin
  for N := 1 to IssueCount - 1 do
  begin
    Tmp := Issues[N];
    J := N - 1;
    while (J >= 0) and IssueLess(Tmp, Issues[J]) do
    begin
      Issues[J + 1] := Issues[J];
      Dec(J);
    end;
    Issues[J + 1] := Tmp;
  end;
  OutN := 0;
  N := 0;
  while N < IssueCount do
  begin
    J := N + 1;
    while (J < IssueCount) and SameIssue(Issues[N], Issues[J]) do Inc(J);
    Issues[OutN] := Issues[N];
    Inc(OutN);
    N := J;
  end;
  IssueCount := OutN;
end;

function CsvField(const S: string): string;
begin
  if (Pos(',', S) > 0) or (Pos('"', S) > 0) then
    Result := '"' + StringReplace(S, '"', '""', [rfReplaceAll]) + '"'
  else
    Result := S;
end;

procedure WriteCsv(const Path: string);
var
  SL: TStringList;
  N: Integer;
begin
  SL := TStringList.Create;
  try
    SL.Add('severity,code,line,record,detail');
    for N := 0 to IssueCount - 1 do
      SL.Add(CsvField(Issues[N].Sev) + ',' + CsvField(Issues[N].Code) + ',' +
        IntToStr(Issues[N].LineNo) + ',' + CsvField(Issues[N].RecId) + ',' +
        CsvField(Issues[N].Detail));
    SL.SaveToFile(Path);
  finally
    SL.Free;
  end;
end;

procedure WriteClean(const Path: string; SL: TStringList);
var
  Clean: TStringList;
  N: Integer;
  S: string;
begin
  Clean := TStringList.Create;
  try
    for N := 0 to SL.Count - 1 do
    begin
      S := SL[N];
      if N = 0 then
        if Copy(S, 1, 3) = UTF8BOM then Delete(S, 1, 3);
      Clean.Add(TrimRight(S));
    end;
    Clean.SaveToFile(Path);
  finally
    Clean.Free;
  end;
end;

begin
  IssueCount := 0;
  ErrCount := 0;
  WarnCount := 0;
  IndiCount := 0;
  FamCount := 0;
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
      if I > ParamCount then begin Writeln(StdErr, 'error: --csv needs a path'); Halt(2); end;
      CsvPath := ParamStr(I);
    end
    else if A = '--clean' then
    begin
      Inc(I);
      if I > ParamCount then begin Writeln(StdErr, 'error: --clean needs a path'); Halt(2); end;
      CleanPath := ParamStr(I);
    end
    else begin Writeln(StdErr, 'error: unknown argument ', A); Halt(2); end;
    Inc(I);
  end;
  if not FileExists(InPath) then
  begin
    Writeln(StdErr, 'error: file not found: ', InPath);
    Halt(2);
  end;
  WorkList := TStringList.Create;
  try
    WorkList.LoadFromFile(InPath);
    TokenizeLines(WorkList);
    BuildRecords;
    CheckLinks;
    ExtractDates;
    CheckChronology;
    SortAndDedupeIssues;
    for K := 0 to High(Recs) do
      if Recs[K].RecType = 'INDI' then Inc(IndiCount)
      else if Recs[K].RecType = 'FAM' then Inc(FamCount);
    Writeln(Format('gedcomlint 1.0 lines=%d records=%d individuals=%d families=%d',
      [Length(Lines), Length(Recs), IndiCount, FamCount]));
    for I := 0 to IssueCount - 1 do
    begin
      if Issues[I].Sev = 'ERROR' then Inc(ErrCount) else Inc(WarnCount);
      Writeln(Format('%s %s line %d [%s] %s', [Issues[I].Sev, Issues[I].Code,
        Issues[I].LineNo, Issues[I].RecId, Issues[I].Detail]));
    end;
    if CsvPath <> '' then
    begin
      WriteCsv(CsvPath);
      Writeln('csv_written: ', CsvPath);
    end;
    if CleanPath <> '' then
    begin
      WriteClean(CleanPath, WorkList);
      Writeln('clean_written: ', CleanPath);
    end;
    Writeln(Format('summary: errors=%d warnings=%d issues=%d',
      [ErrCount, WarnCount, IssueCount]));
  finally
    WorkList.Free;
  end;
  if ErrCount > 0 then Halt(1) else Halt(0);
end.
