unit Unit1;

interface

uses
  SysUtils, Classes, Graphics, Controls, Forms, Dialogs, StdCtrls, ExtCtrls;

type
  TForm1 = class(TForm)
    Display: TEdit;
    PanelButtons: TPanel;
    procedure FormCreate(Sender: TObject);
    procedure ButtonClick(Sender: TObject);
    procedure ButtonEqualsClick(Sender: TObject);
    procedure ButtonClearClick(Sender: TObject);
  private
    FExpression: string;
    procedure UpdateDisplay;
    procedure AddToExpression(const Text: string);
    function EvaluateExpression(const Expr: string): Double;
    function ParseExpression(const Expr: string; var Pos: Integer): Double;
    function ParseTerm(const Expr: string; var Pos: Integer): Double;
    function ParseFactor(const Expr: string; var Pos: Integer): Double;
    function ParseNumber(const Expr: string; var Pos: Integer): Double;
    procedure SkipSpaces(const Expr: string; var Pos: Integer);
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

{ TForm1 }

procedure TForm1.AddToExpression(const Text: string);
begin
  if (FExpression = '0') and (Text <> ',') and (Text <> '+') and (Text <> '-') and (Text <> '*') and (Text <> '/') and (Text <> '(') and (Text <> ')') then
    FExpression := Text
  else
    FExpression := FExpression + Text;
  UpdateDisplay;
end;

procedure TForm1.ButtonClearClick(Sender: TObject);
begin
  if Sender is TButton then
  begin
    if TButton(Sender).Caption = 'C' then
      FExpression := '0'
    else
      FExpression := '';
    UpdateDisplay;
  end;
end;

procedure TForm1.ButtonClick(Sender: TObject);
begin
  if Sender is TButton then
    AddToExpression(TButton(Sender).Caption);
end;

procedure TForm1.ButtonEqualsClick(Sender: TObject);
var
  ResultValue: Double;
  ResultText: string;
begin
  try
    ResultValue := EvaluateExpression(FExpression);
    ResultText := FormatFloat('0.############', ResultValue);
    ResultText := StringReplace(ResultText, '.', ',', [rfReplaceAll]);
    FExpression := ResultText;
    UpdateDisplay;
  except
    on E: Exception do
    begin
      ShowMessage('Expressão inválida: ' + E.Message);
      FExpression := '0';
      UpdateDisplay;
    end;
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
var
  Buttons: array[0..19] of string;
  i: Integer;
  Btn: TButton;
begin
  Width := 300;
  Height := 430;
  Caption := 'Calculadora Funcional';
  Color := clBtnFace;

  Display := TEdit.Create(Self);
  Display.Parent := Self;
  Display.Align := alTop;
  Display.Text := '0';
  Display.ReadOnly := True;
  Display.Height := 45;
  Display.Font.Size := 16;
  Display.TabStop := False;

  PanelButtons := TPanel.Create(Self);
  PanelButtons.Parent := Self;
  PanelButtons.Align := alClient;
  PanelButtons.BevelOuter := bvNone;
  PanelButtons.Caption := '';

  Buttons[0] := '7'; Buttons[1] := '8'; Buttons[2] := '9'; Buttons[3] := '/';
  Buttons[4] := '4'; Buttons[5] := '5'; Buttons[6] := '6'; Buttons[7] := '*';
  Buttons[8] := '1'; Buttons[9] := '2'; Buttons[10] := '3'; Buttons[11] := '-';
  Buttons[12] := '0'; Buttons[13] := ','; Buttons[14] := '='; Buttons[15] := '+';
  Buttons[16] := 'C'; Buttons[17] := 'CE'; Buttons[18] := '('; Buttons[19] := ')';

  for i := 0 to High(Buttons) do
  begin
    Btn := TButton.Create(Self);
    Btn.Parent := PanelButtons;
    Btn.Caption := Buttons[i];
    Btn.Width := 60;
    Btn.Height := 55;
    Btn.Left := (i mod 4) * 70 + 10;
    Btn.Top := (i div 4) * 65 + 10;
    Btn.Font.Size := 12;
    if Buttons[i] = '=' then
      Btn.OnClick := ButtonEqualsClick
    else if (Buttons[i] = 'C') or (Buttons[i] = 'CE') then
      Btn.OnClick := ButtonClearClick
    else
      Btn.OnClick := ButtonClick;
  end;

  FExpression := '0';
  UpdateDisplay;
end;

procedure TForm1.SkipSpaces(const Expr: string; var Pos: Integer);
begin
  while (Pos <= Length(Expr)) and (Expr[Pos] = ' ') do
    Inc(Pos);
end;

function TForm1.ParseExpression(const Expr: string; var Pos: Integer): Double;
var
  Value: Double;
  Op: Char;
begin
  Result := ParseTerm(Expr, Pos);
  SkipSpaces(Expr, Pos);
  while Pos <= Length(Expr) do
  begin
    Op := Expr[Pos];
    if not (Op in ['+', '-']) then
      Break;
    Inc(Pos);
    Value := ParseTerm(Expr, Pos);
    if Op = '+' then
      Result := Result + Value
    else
      Result := Result - Value;
    SkipSpaces(Expr, Pos);
  end;
end;

function TForm1.ParseFactor(const Expr: string; var Pos: Integer): Double;
begin
  SkipSpaces(Expr, Pos);
  if Pos > Length(Expr) then
    raise Exception.Create('Fim inesperado da expressão');

  if Expr[Pos] = '+' then
  begin
    Inc(Pos);
    Result := ParseFactor(Expr, Pos);
    Exit;
  end;

  if Expr[Pos] = '-' then
  begin
    Inc(Pos);
    Result := -ParseFactor(Expr, Pos);
    Exit;
  end;

  if Expr[Pos] = '(' then
  begin
    Inc(Pos);
    Result := ParseExpression(Expr, Pos);
    SkipSpaces(Expr, Pos);
    if (Pos > Length(Expr)) or (Expr[Pos] <> ')') then
      raise Exception.Create('Parêntese fechado esperado');
    Inc(Pos);
    Exit;
  end;

  if Expr[Pos] in ['0'..'9'] then
  begin
    Result := ParseNumber(Expr, Pos);
    Exit;
  end;

  raise Exception.CreateFmt('Token inválido em posição %d', [Pos]);
end;

function TForm1.ParseNumber(const Expr: string; var Pos: Integer): Double;
var
  NumberText: string;
begin
  NumberText := '';
  while (Pos <= Length(Expr)) and (Expr[Pos] in ['0'..'9', '.']) do
  begin
    NumberText := NumberText + Expr[Pos];
    Inc(Pos);
  end;
  if NumberText = '' then
    raise Exception.Create('Número esperado');
  Result := StrToFloat(NumberText);
end;

function TForm1.ParseTerm(const Expr: string; var Pos: Integer): Double;
var
  Value: Double;
  Op: Char;
begin
  Result := ParseFactor(Expr, Pos);
  SkipSpaces(Expr, Pos);
  while Pos <= Length(Expr) do
  begin
    Op := Expr[Pos];
    if not (Op in ['*', '/']) then
      Break;
    Inc(Pos);
    Value := ParseFactor(Expr, Pos);
    if Op = '*' then
      Result := Result * Value
    else if Value = 0 then
      raise Exception.Create('Divisão por zero')
    else
      Result := Result / Value;
    SkipSpaces(Expr, Pos);
  end;
end;

function TForm1.EvaluateExpression(const Expr: string): Double;
var
  WorkExpr: string;
  Pos: Integer;
begin
  WorkExpr := Expr;
  WorkExpr := StringReplace(WorkExpr, ',', '.', [rfReplaceAll]);
  WorkExpr := Trim(WorkExpr);
  Pos := 1;
  Result := ParseExpression(WorkExpr, Pos);
  SkipSpaces(WorkExpr, Pos);
  if Pos <= Length(WorkExpr) then
    raise Exception.CreateFmt('Expressão inválida em posição %d', [Pos]);
end;

procedure TForm1.UpdateDisplay;
begin
  if FExpression = '' then
    Display.Text := '0'
  else
    Display.Text := FExpression;
end;

end.
