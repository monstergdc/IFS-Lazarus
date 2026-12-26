unit IFSMain;

//IFS fractals in Lazarus, v1.0.0
//(c)1996-2026 MoNsTeR/GDC, Jakub Noniewicz, jnoniewicz@gmail.com
//this code is very old, problably started 1996-1999
//update: 20060623 (first Delphi 3 -> 7 version?)
//update: 20060703
//update: 20261226 (IFS class extracted, Lazarus version)


//note: was built with Lazarus 1.8.2 / FPC 3.0.4, should work with newer as well
//note: see https://larryriddle.agnesscott.org/ifs/ifs.htm

{todo:
# MAIN:
- [!] output raw data for reuse | dest / iterations cnt / remove duplicates (opt)
- create release exe/bin + data
- draw on thread not timer + multiple at once?
- colors? also by function?
- generate formulae
}

{$mode objfpc}{$H+}

interface

uses
  LCLIntf, LCLType,
  InterfaceBase, LCLPlatformDef,
  SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, Menus, Buttons, ComCtrls, ExtDlgs, ActnList, Spin,
  FPImage, FPWritePNG, FPWriteJPEG,
  uIFS;


type

  { TForm1 }

  TForm1 = class(TForm)
    AcClose: TAction;
    AcSetData: TAction;
    AcContinue: TAction;
    AcStart: TAction;
    AcStop: TAction;
    AcClear: TAction;
    AcLoadIFS: TAction;
    AcSaveImage: TAction;
    AcSaveIFS: TAction;
    AcAbout: TAction;
    cbFlipX: TCheckBox;
    cbFlipY: TCheckBox;
    FloatSpinEditScale: TFloatSpinEdit;
    Image1: TImage;
    Label2: TLabel;
    MainMenu1: TMainMenu;
    MemoParam: TMemo;
    MenuItem1: TMenuItem;
    MenuItem2: TMenuItem;
    MenuItem3: TMenuItem;
    MenuItem4: TMenuItem;
    MenuItem5: TMenuItem;
    SaveDialog1: TSaveDialog;
    ScrollBox1: TScrollBox;
    SpinEditH: TSpinEdit;
    SpinEditW: TSpinEdit;
    SpinEditX0: TSpinEdit;
    SpinEditY0: TSpinEdit;
    START1: TMenuItem;
    STOP1: TMenuItem;
    CLEAR1: TMenuItem;
    Timer1: TTimer;
    CONTINUE1: TMenuItem;
    File1: TMenuItem;
    go1: TMenuItem;
    StatusBar1: TStatusBar;
    SavePictureDialog1: TSavePictureDialog;
    Exit1: TMenuItem;
    N1: TMenuItem;
    SaveBMP1: TMenuItem;
    LoadIFSdata1: TMenuItem;
    OpenDialog1: TOpenDialog;
    PanelTop: TPanel;
    Label1: TLabel;
    cbAutoCenter: TCheckBox;
    Label5: TLabel;
    ActionList1: TActionList;
    ToolBar1: TToolBar;
    ToolButton1: TToolButton;
    ToolButton10: TToolButton;
    ToolButton11: TToolButton;
    ToolButton12: TToolButton;
    ToolButton13: TToolButton;
    ToolButton14: TToolButton;
    ToolButton15: TToolButton;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    ToolButton4: TToolButton;
    ToolButton5: TToolButton;
    ToolButton6: TToolButton;
    ToolButton7: TToolButton;
    ToolButton8: TToolButton;
    ToolButton9: TToolButton;
    procedure AcAboutExecute(Sender: TObject);
    procedure AcClearExecute(Sender: TObject);
    procedure AcContinueExecute(Sender: TObject);
    procedure AcLoadIFSExecute(Sender: TObject);
    procedure AcSaveIFSExecute(Sender: TObject);
    procedure AcSaveImageExecute(Sender: TObject);
    procedure AcSetDataExecute(Sender: TObject);
    procedure AcStartExecute(Sender: TObject);
    procedure AcStopExecute(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure AcCloseExecute(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
  private
    FIFS: TIFS;
    w, h, w2, h2: integer;
    procedure IFSToImage(XY: TIFSPoint);
    procedure SetData;
  public
  end;

var
  Form1: TForm1;


implementation

{$R *.lfm}


resourcestring
  TXT_ERROR = 'Error: ';
  TXT_UNSUPPORTED_FMT = 'Unsupported image format: ';
  TXT_ITERATIONS = 'Iterations: ';
  TXT_BADDATA = 'Some data was not parsed properly:';
  TXT_PLATFORM = 'Platform: ';
  TXT_SCREEN = 'Screen: ';


procedure SplitByChar(const S: string; Delim: Char; OutList: TStrings);
begin
  OutList.Clear;
  OutList.Delimiter := Delim;
  OutList.StrictDelimiter := True;
  OutList.DelimitedText := S;
end;

function GetWidgetSet: string;
var
  PlatformType: TLCLPlatform;
  DisplayName: string;
begin
  PlatformType := WidgetSet.LCLPlatform;
  DisplayName := LCLPlatformDisplayNames[PlatformType]; // e.g., 'gtk2', 'qt5', 'win32/win64'
  result := DisplayName;
end;

procedure TForm1.FormCreate(Sender: TObject);
var i: integer;
begin
  FIFS := TIFS.Create;
  FIFS.SetDrawCallback(@IFSToImage);

  //built-in fern example
  MemoParam.Lines.Clear;
  MemoParam.Lines.Add(' 0.85,  0.04, -0.04, 0.85, 0, 1.6,  0.85'); //2
  MemoParam.Lines.Add('-0.15,  0.28,  0.26, 0.24, 0, 0.44, 0.07'); //4
  MemoParam.Lines.Add(' 0.2,  -0.26,  0.23, 0.22, 0, 1.6,  0.07'); //3
  MemoParam.Lines.Add(' 0,     0,     0,    0.16, 0, 0,    0.01'); //1

  AcClear.Execute;
  AcSetData.Execute;

  SavePictureDialog1.DefaultExt := 'png';
  SavePictureDialog1.Filter :=
    'PNG image (*.png)|*.png|' +
    'JPEG image (*.jpg)|*.jpg|' +
    'Bitmap (*.bmp)|*.bmp';

  SaveDialog1.DefaultExt := 'ifs';
  SaveDialog1.Filter :=
    'IFS file (*.ifs)|*.ifs|' +
    'Text file (*.txt)|*.txt';
end;

procedure TForm1.AcSetDataExecute(Sender: TObject);
begin
  SetData;
end;

procedure TForm1.AcContinueExecute(Sender: TObject);
begin
  FIFS.ContinueCalculation;
end;

procedure TForm1.AcClearExecute(Sender: TObject);
begin
  FIFS.Reset;

  w := SpinEditW.Value;
  h := SpinEditH.Value;

  if cbAutoCenter.Checked then
  begin
    w2 := w div 2;
    h2 := h div 2;
  end
  else
  begin
    w2 := SpinEditX0.Value;
    h2 := SpinEditY0.Value;
  end;

  Image1.Width := w;
  Image1.Height := h;
  Image1.Picture.Bitmap.Width := w;
  Image1.Picture.Bitmap.Height := h;

  Image1.Picture.Bitmap.Canvas.Brush.Color := clWhite;
  Image1.Picture.Bitmap.Canvas.FillRect(RECT(0, 0, w, h));
end;

procedure TForm1.AcAboutExecute(Sender: TObject);
  function Bitness: string;
  begin
    if sizeof(pointer) = 8 then
      result := ' 64bit'
    else
      if sizeof(pointer) = 4 then result := ' 32bit'
      else
        result := '';
  end;

begin
  showmessage(
    'IFS Fractal Generator v1.0.0'#13#10+
    '(c)1996-2026 MoNsTeR/GDC'#13#10+
    TXT_PLATFORM + {$i %FPCTARGETOS%} + '/' + {$i %FPCTARGETCPU%} + ' FPC: ' + {$I %FPCVERSION%}+
    Bitness+ #13#10+
    'WidgetSet: '+GetWidgetSet + #13#10 +
    TXT_SCREEN + inttostr(screen.Width) + 'x' + inttostr(screen.Height)
  );
end;

procedure TForm1.AcLoadIFSExecute(Sender: TObject);
begin
  if OpenDialog1.Execute then
  try
    MemoParam.Lines.LoadFromFile(OpenDialog1.FileName);
    SetData;
  except
    on E: Exception do MessageDlg(TXT_ERROR+E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TForm1.AcSaveIFSExecute(Sender: TObject);
begin
  if SaveDialog1.Execute then
  try
    MemoParam.Lines.SaveToFile(SaveDialog1.FileName);
  except
    on E: Exception do MessageDlg(TXT_ERROR+E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TForm1.AcSaveImageExecute(Sender: TObject);
var
  Ext: string;
  PNG: TPortableNetworkGraphic;
  JPG: TJPEGImage;
begin
  if not SavePictureDialog1.Execute then
    Exit;

  Ext := LowerCase(ExtractFileExt(SavePictureDialog1.FileName));

  try
    if Ext = '.png' then
    begin
      PNG := TPortableNetworkGraphic.Create;
      try
        PNG.Assign(Image1.Picture.Bitmap);
        PNG.SaveToFile(SavePictureDialog1.FileName);
      finally
        PNG.Free;
      end;
    end
    else
    if (Ext = '.jpg') or (Ext = '.jpeg') then
    begin
      JPG := TJPEGImage.Create;
      try
        JPG.Assign(Image1.Picture.Bitmap);
        JPG.CompressionQuality := 99;
        JPG.SaveToFile(SavePictureDialog1.FileName);
      finally
        JPG.Free;
      end;
    end
    else
    if Ext = '.bmp' then
    begin
      Image1.Picture.Bitmap.SaveToFile(SavePictureDialog1.FileName);
    end
    else
      raise Exception.Create(TXT_UNSUPPORTED_FMT + Ext);
  except
    on E: Exception do MessageDlg(TXT_ERROR+E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TForm1.AcStartExecute(Sender: TObject);
begin
  FIFS.Start;
end;

procedure TForm1.AcStopExecute(Sender: TObject);
begin
  FIFS.Stop;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  FIFS.Free;
end;

procedure TForm1.IFSToImage(XY: TIFSPoint);
const FLIP: array[false..true] of integer = (1, -1);
var sca: single;
begin
  sca := FloatSpinEditScale.Value;
  //Image1.Picture.Bitmap.BeginUpdate(true);
  Image1.Picture.Bitmap.Canvas.Pixels[
    Round(w2 + FLIP[cbFlipX.Checked] * sca * XY.X),
    Round(h2 + FLIP[cbFlipY.Checked] * sca * XY.Y)
  ] := clBlack;
  //Image1.Picture.Bitmap.EndUpdate(true);
end;

procedure TForm1.Timer1Timer(Sender: TObject);
begin
  FIFS.Calculate(15000);
  StatusBar1.SimpleText := TXT_ITERATIONS + IntToStr(FIFS.Iterations);
end;

procedure TForm1.AcCloseExecute(Sender: TObject);
begin
  close;
end;

procedure TForm1.SetData;
var
  I, L: Integer;
  S, sBadLines: String;
  TS: TStringList;
  T: TIFSTransform;
begin
  AcClear.Execute;

  TS := TStringList.Create;
  try
    sBadLines := '';
    for I := MemoParam.Lines.Count - 1 downto 0 do
      if Trim(MemoParam.Lines[I]) = '' then
        MemoParam.Lines.Delete(I);

    L := MemoParam.Lines.Count;
    if L > MaxTran then L := MaxTran;

    FIFS.Clear;
    FIFS.SetTransformCount(L);

    for I := 1 to L do
    begin
      S := MemoParam.Lines[I - 1];
      SplitByChar(S+' ', ',', TS);
      if TS.Count < 7 then
      begin
        sBadLines := sBadLines + trim(S) + #13#10;
        Continue;
      end;

      T.A := StrToFloat(Trim(TS[0]));
      T.B := StrToFloat(Trim(TS[1]));
      T.C := StrToFloat(Trim(TS[2]));
      T.D := StrToFloat(Trim(TS[3]));
      T.E := StrToFloat(Trim(TS[4]));
      T.F := StrToFloat(Trim(TS[5]));
      T.P := StrToFloat(Trim(TS[6]));

      FIFS.SetTransform(I, T);
    end;

  finally
    TS.Free;
  end;

  if trim(sBadLines) <> '' then
    MessageDlg(TXT_BADDATA + #13#10 + trim(sBadLines), mtWarning, [mbOK], 0);
end;


end.

