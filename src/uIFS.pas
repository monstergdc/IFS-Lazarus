unit uIFS;

//IFS fractals in Lazarus, v1.0.0
//(c)1996-2026 MoNsTeR/GDC, Jakub Noniewicz, jnoniewicz@gmail.com
//this code is very old, problably started 1996-1999
//update: 20261226 (extracted/recreated)
//update: 20261227

{$mode objfpc}{$H+}

interface

const
  MaxTran = 64;

type
  TIFSPoint = record
    X, Y: Single;
  end;

  TIFSTransform = record
    A, B, C, D, E, F: Single;
    P: Single;
  end;

  TDrawCallback = procedure (XY: TIFSPoint) of object;

  TIFS = class
  private
    FTransforms: array[1..MaxTran] of TIFSTransform;
    FTransformCounts: array[1..MaxTran] of SizeInt;

    FTransformCount: Integer;
    FIterations: Int64;
    FCurrentPoint: TIFSPoint;
    FRunning: Boolean;

    FDrawCallback: TDrawCallback;

    function SelectTransform: Integer;
    function ApplyTransform(const Point: TIFSPoint; const Transform: TIFSTransform): TIFSPoint;
  public
    constructor Create;

    procedure Assign(from: TIFS);

    procedure Clear;
    procedure Reset;
    procedure Start;
    procedure Stop;
    procedure ContinueCalculation;

    procedure SetTransformCount(Count: Integer);
    procedure SetTransform(Index: Integer; const Transform: TIFSTransform);

    function AddIteration: TIFSPoint;
    procedure Calculate(Count: SizeInt);

    property Running: Boolean read FRunning;
    property Iterations: Int64 read FIterations;
    property CurrentPoint: TIFSPoint read FCurrentPoint;
    property TransformCount: Integer read FTransformCount;

    function GetTransformCount(Index: Integer): SizeInt;
    function GetTransform(Index: Integer): TIFSTransform;

    procedure SetDrawCallback(PDrawCallback: TDrawCallback);
  end;

implementation

constructor TIFS.Create;
begin
  inherited Create;
  FDrawCallback := nil;
  Clear;
end;

procedure TIFS.SetDrawCallback(PDrawCallback: TDrawCallback);
begin
  FDrawCallback := PDrawCallback;
end;

procedure TIFS.Assign(from: TIFS);
var i: Integer;
begin
  if not assigned(from) then exit;

  self.Clear;
  SetTransformCount(from.TransformCount);
  for i := 1 to MaxTran do
    SetTransform(i, from.GetTransform(i));
end;

procedure TIFS.Clear;
var I: Integer;
begin
  FRunning := False;
  FIterations := 0;
  FTransformCount := 0;

  FCurrentPoint.X := 0;
  FCurrentPoint.Y := 0;

  for I := 1 to MaxTran do
  begin
    FTransforms[I].A := 0;
    FTransforms[I].B := 0;
    FTransforms[I].C := 0;
    FTransforms[I].D := 0;
    FTransforms[I].E := 0;
    FTransforms[I].F := 0;
    FTransforms[I].P := 0;

    FTransformCounts[I] := 0;
  end;
end;

procedure TIFS.Reset;
var I: Integer;
begin
  FIterations := 0;
  FCurrentPoint.X := 0;
  FCurrentPoint.Y := 0;

  for I := 1 to MaxTran do
    FTransformCounts[I] := 0;
end;

procedure TIFS.Start;
begin
  Randomize;
  Reset;
  FRunning := True;
end;

procedure TIFS.Stop;
begin
  FRunning := False;
end;

procedure TIFS.ContinueCalculation;
begin
  FRunning := True;
end;

procedure TIFS.SetTransformCount(Count: Integer);
begin
  if Count < 0 then
    Count := 0;

  if Count > MaxTran then
    Count := MaxTran;

  FTransformCount := Count;
end;

procedure TIFS.SetTransform(Index: Integer; const Transform: TIFSTransform);
begin
  if (Index < 1) or (Index > MaxTran) then
    Exit;

  FTransforms[Index] := Transform;
end;

function TIFS.GetTransform(Index: Integer): TIFSTransform;
begin
  Result.A := 0;
  Result.B := 0;
  Result.C := 0;
  Result.D := 0;
  Result.E := 0;
  Result.F := 0;
  Result.P := 0;

  if (Index >= 1) and (Index <= MaxTran) then
    Result := FTransforms[Index];
end;

function TIFS.GetTransformCount(Index: Integer): SizeInt;
begin
  Result := 0;

  if (Index >= 1) and (Index <= MaxTran) then
    Result := FTransformCounts[Index];
end;

function TIFS.ApplyTransform(const Point: TIFSPoint; const Transform: TIFSTransform): TIFSPoint;
begin
  Result.X :=
    Transform.A * Point.X +
    Transform.B * Point.Y +
    Transform.E;

  Result.Y :=
    Transform.C * Point.X +
    Transform.D * Point.Y +
    Transform.F;
end;

function TIFS.SelectTransform: Integer;
var
  I: Integer;
  P, PP: Single;
begin
  Result := FTransformCount;

  if FTransformCount <= 0 then
    Exit;

  P := Random;
  PP := 0;

  for I := 1 to FTransformCount do
  begin
    if (P > PP) and
       (P <= PP + FTransforms[I].P) then
      Result := I;

    PP := PP + FTransforms[I].P;
  end;
end;

function TIFS.AddIteration: TIFSPoint;
var Selected: Integer;
begin
  Result := FCurrentPoint;

  if not FRunning then
    Exit;

  if FTransformCount <= 0 then
    Exit;

  Selected := SelectTransform;

  if (Selected < 1) or (Selected > FTransformCount) then
    Exit;

  Inc(FTransformCounts[Selected]);

  FCurrentPoint :=
    ApplyTransform(FCurrentPoint, FTransforms[Selected]);

  Inc(FIterations);

  Result := FCurrentPoint;
end;

procedure TIFS.Calculate(Count: SizeInt);
var i: SizeInt;
    XY: TIFSPoint;
begin
  if Count = 0 then
    Exit;

  for i := 1 to Count do
  begin
    if not FRunning then
      Break;

    XY := AddIteration;
    if Assigned(FDrawCallback) then FDrawCallback(XY);
  end;
end;

end.

