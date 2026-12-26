program IFS01;

{$mode objfpc}{$H+}

uses
  Interfaces,
  Forms,
  IFSMain in 'IFSMain.pas' {Form1},
  uIFS in 'uIFS.pas';

{$R *.res}

begin
  Application.Scaled := True;
  RequireDerivedFormResource := True;
  Application.Initialize;
  Application.Title := 'IFS';

  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
