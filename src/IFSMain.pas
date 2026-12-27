unit IFSMain;

//IFS fractals in Lazarus, v1.0.0
//(c)1996-2026 MoNsTeR/GDC, Jakub Noniewicz, jnoniewicz@gmail.com
//this code is very old, problably started 1996-1999
//update: 20060623 (first Delphi 3 -> 7 version?)
//update: 20060703
//update: 20261226 (IFS class extracted, Lazarus version)
//update: 20261227


//note: was built with Lazarus 1.8.2 / FPC 3.0.4, should work with newer as well
//note: see https://larryriddle.agnesscott.org/ifs/ifs.htm

{todo:
# MAIN:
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
  ExtCtrls, StdCtrls, Menus, Buttons, ComCtrls, ExtDlgs, ActnList, Spin, ButtonPanel,
  FPImage, FPWritePNG, FPWriteJPEG,
  Types,
  uIFS;


type

  TPointArray = array of TPoint;

  TGenParams = record
    IterationsCount: Integer;
    SortLines: Boolean;
    RemoveDuplicates: Boolean;
    RowPrefix: string;
    RowSuffix: string;
  end;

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
    AcExportData: TAction;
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
    MenuItem6: TMenuItem;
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
    procedure AcExportDataExecute(Sender: TObject);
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
    FIFSExport: TIFS;
    w, h, w2, h2: integer;
    outData: TPointArray;
    procedure IFSToImage(XY: TIFSPoint);
    procedure SetData;
    procedure IFSToData(XY: TIFSPoint);
    procedure ExportPoints(count: LongInt; const FileName, rowPrefix, rowSuffix: string; isSorted, noDuplicates: boolean);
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
  TXT_WIDGETSET = 'WidgetSet: ';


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

  FIFSExport := TIFS.Create;
  FIFSExport.SetDrawCallback(@IFSToData);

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
end;

procedure TForm1.AcSetDataExecute(Sender: TObject);
begin
  SetData;
end;

procedure TForm1.AcContinueExecute(Sender: TObject);
begin
  FIFS.ContinueCalculation;
end;



function ShowParamsDialog(AOwner: TComponent; var AParams: TGenParams): Boolean;
var
  Dlg: TForm;
  GridPanel: TCustomControl;
  lblIter, lblPrefix, lblSuffix: TLabel;
  seIterations: TSpinEdit;
  chkSort, chkRemoveDup: TCheckBox;
  edtPrefix, edtSuffix: TEdit;
  Buttons: TButtonPanel;

  procedure AddSpacer;
  var
    S: TLabel;
  begin
    S := TLabel.Create(Dlg);
    S.Parent := GridPanel;
    S.Caption := '';
  end;

begin
  Result := False;
  Dlg := TForm.CreateNew(AOwner);
  try
    Dlg.Caption := 'Parameters';
    Dlg.Position := poOwnerFormCenter;
    Dlg.BorderStyle := bsDialog;
    Dlg.AutoSize := True;
    Dlg.Constraints.MinWidth := 340;

    // Two-column auto-sized container for labels and inputs
    GridPanel := TCustomControl.Create(Dlg);
    GridPanel.Parent := Dlg;
    GridPanel.Align := alClient;
    GridPanel.AutoSize := True;
    GridPanel.BorderSpacing.Around := 12;
    GridPanel.ChildSizing.Layout := cclLeftToRightThenTopToBottom;
    GridPanel.ChildSizing.ControlsPerLine := 2;
    GridPanel.ChildSizing.HorizontalSpacing := 10;
    GridPanel.ChildSizing.VerticalSpacing := 8;
    GridPanel.ChildSizing.EnlargeHorizontal := crsHomogenousChildResize;

    // 1. Iterations count (TSpinEdit, MaxValue = MaxInt)
    lblIter := TLabel.Create(Dlg);
    lblIter.Parent := GridPanel;
    lblIter.Caption := 'Iterations count:';
    lblIter.Layout := tlCenter;

    seIterations := TSpinEdit.Create(Dlg);
    seIterations.Parent := GridPanel;
    seIterations.MinValue := 0;
    seIterations.MaxValue := MaxInt;
    seIterations.Value := AParams.IterationsCount;
    lblIter.FocusControl := seIterations;

    // 2. Sort (optional TCheckBox)
    AddSpacer;
    chkSort := TCheckBox.Create(Dlg);
    chkSort.Parent := GridPanel;
    chkSort.Caption := 'Sort (optional)';
    chkSort.Checked := AParams.SortLines;

    // 3. Remove duplicates (optional TCheckBox)
    AddSpacer;
    chkRemoveDup := TCheckBox.Create(Dlg);
    chkRemoveDup.Parent := GridPanel;
    chkRemoveDup.Caption := 'Remove duplicates (optional)';
    chkRemoveDup.Checked := AParams.RemoveDuplicates;

    // 4. rowPrefix (TEdit)
    lblPrefix := TLabel.Create(Dlg);
    lblPrefix.Parent := GridPanel;
    lblPrefix.Caption := 'Row prefix:';
    lblPrefix.Layout := tlCenter;

    edtPrefix := TEdit.Create(Dlg);
    edtPrefix.Parent := GridPanel;
    edtPrefix.Text := AParams.RowPrefix;
    lblPrefix.FocusControl := edtPrefix;

    // 5. rowSuffix (TEdit)
    lblSuffix := TLabel.Create(Dlg);
    lblSuffix.Parent := GridPanel;
    lblSuffix.Caption := 'Row suffix:';
    lblSuffix.Layout := tlCenter;

    edtSuffix := TEdit.Create(Dlg);
    edtSuffix.Parent := GridPanel;
    edtSuffix.Text := AParams.RowSuffix;
    lblSuffix.FocusControl := edtSuffix;

    // Standard OK / Cancel buttons
    Buttons := TButtonPanel.Create(Dlg);
    Buttons.Parent := Dlg;
    Buttons.ShowButtons := [pbOK, pbCancel];
    Buttons.ShowBevel := False;
    Buttons.BorderSpacing.Around := 8;

    if Dlg.ShowModal = mrOK then
    begin
      AParams.IterationsCount := seIterations.Value;
      AParams.SortLines := chkSort.Checked;
      AParams.RemoveDuplicates := chkRemoveDup.Checked;
      AParams.RowPrefix := edtPrefix.Text;
      AParams.RowSuffix := edtSuffix.Text;
      Result := True;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TForm1.AcExportDataExecute(Sender: TObject);
var P: TGenParams;
begin
  SaveDialog1.DefaultExt := 'txt';
  SaveDialog1.Filter := 'Text file (*.txt)|*.txt';
  SaveDialog1.InitialDir := ExtractFilePath(Application.ExeName);
  SaveDialog1.FileName := 'ifs-data.txt';

  P.IterationsCount := 1024;
  P.SortLines := true;
  P.RemoveDuplicates := true;
  P.RowPrefix := 'db ';
  P.RowSuffix := '';

  if ShowParamsDialog(Self, P) then
  if SaveDialog1.Execute then
  begin
    ExportPoints(P.IterationsCount, SaveDialog1.FileName, P.RowPrefix, P.RowSuffix, P.SortLines, P.RemoveDuplicates);
  end;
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
    'IFS Fractal Generator v1.0.0'#13#10 +
    '(c)1996-2026 MoNsTeR/GDC'#13#10 +
    TXT_PLATFORM + {$i %FPCTARGETOS%} + '/' + {$i %FPCTARGETCPU%} + ' FPC: ' + {$I %FPCVERSION%} +
    Bitness + #13#10+
    TXT_WIDGETSET + GetWidgetSet + #13#10 +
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
  SaveDialog1.DefaultExt := 'ifs';
  SaveDialog1.Filter :=
    'IFS file (*.ifs)|*.ifs|' +
    'Text file (*.txt)|*.txt';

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
  FIFSExport.Free;
end;

procedure TForm1.IFSToImage(XY: TIFSPoint);
const FLIP: array[false..true] of integer = (1, -1);
var sca: single;
begin
  sca := FloatSpinEditScale.Value;
  Image1.Picture.Bitmap.Canvas.Pixels[
    Round(w2 + FLIP[cbFlipX.Checked] * sca * XY.X),
    Round(h2 + FLIP[cbFlipY.Checked] * sca * XY.Y)
  ] := clBlack;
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

procedure TForm1.IFSToData(XY: TIFSPoint);
const FLIP: array[false..true] of integer = (1, -1);
var i: SizeInt;
    sca: single;
begin
  i := FIFSExport.Iterations;
  sca := FloatSpinEditScale.Value;
  outData[i].x := Round(w2 + FLIP[cbFlipX.Checked] * sca * XY.X);
  outData[i].y := Round(h2 + FLIP[cbFlipY.Checked] * sca * XY.Y);
end;

function ComparePoints(const A, B: TPoint): Integer;
begin
  if A.X < B.X then
    Result := -1
  else if A.X > B.X then
    Result := 1
  else if A.Y < B.Y then
    Result := -1
  else if A.Y > B.Y then
    Result := 1
  else
    Result := 0;
end;

procedure QuickSortPoints(var Arr: TPointArray; Left, Right: SizeInt);
var
  I, J: SizeInt;
  Pivot, Temp: TPoint;
begin
  if Left >= Right then
    Exit;

  I := Left;
  J := Right;
  Pivot := Arr[Left + (Right - Left) div 2];

  repeat
    while ComparePoints(Arr[I], Pivot) < 0 do
      Inc(I);
    while ComparePoints(Arr[J], Pivot) > 0 do
      Dec(J);

    if I <= J then
    begin
      Temp := Arr[I];
      Arr[I] := Arr[J];
      Arr[J] := Temp;
      Inc(I);
      Dec(J);
    end;
  until I > J;

  if Left < J then
    QuickSortPoints(Arr, Left, J);
  if I < Right then
    QuickSortPoints(Arr, I, Right);
end;

procedure SortPoints(var Arr: TPointArray);
begin
  if Length(Arr) > 1 then
    QuickSortPoints(Arr, Low(Arr), High(Arr));
end;

procedure TForm1.ExportPoints(count: SizeInt; const FileName, rowPrefix, rowSuffix: string; isSorted, noDuplicates: boolean);
var i: SizeInt;
    TS: TStringList;
begin
  setlength(outData, count);
  FIFSExport.Assign(FIFS);
  FIFSExport.Start;
  FIFSExport.Calculate(count);
  FIFSExport.Stop;

  TS := TStringList.Create;

  if noDuplicates then TS.Duplicates := dupIgnore else TS.Duplicates := dupAccept;
  if isSorted then
    SortPoints(outData);

  for i := 0 to count-1 do
  begin
    if (outData[i].x > 0) and (outData[i].y > 0) and
       (outData[i].x < w) and (outData[i].y < h) then
      TS.Add(rowPrefix + inttostr(outData[i].x) + ', ' + inttostr(outData[i].y) + rowSuffix);
  end;

  try
    TS.SaveToFile(FileName);
  except
    on E: Exception do MessageDlg(TXT_ERROR+E.Message, mtError, [mbOK], 0);
  end;
  TS.Free;
end;

end.

