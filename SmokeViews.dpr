program SmokeViews;

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, Forms, Controls, StdCtrls, Grids,
  DBGrids, IniFiles,
  DBClient, MidasLib, DemoData, MainForm;

const
  DataSetNames: array[0..3] of string =
    ('Usuarios', 'Pacientes', 'Tareas', 'Medicamentos');
  TitleFields: array[0..3] of string =
    ('Nombre', 'Nombre', 'Titulo', 'Nombre');
  GroupFields: array[0..3] of string =
    ('Activo', 'Seguimiento', 'Completada', 'Disponible');
  DateFields: array[0..3] of string =
    ('Alta', 'Nacimiento', 'Vencimiento', 'Inicio');

function HexEncode(const Value: string): string;
const
  Digits = '0123456789ABCDEF';
var
  I, B: Integer;
begin
  Result := '';
  for I := 1 to Length(Value) do
  begin
    B := Ord(Value[I]);
    Result := Result + Digits[(B shr 4) + 1] +
      Digits[(B and $0F) + 1];
  end;
end;

procedure PrepareViews;
var
  Ini: TMemIniFile;
  I, J: Integer;
  Section, Key: string;
begin
  Ini := TMemIniFile.Create(ExtractFilePath(ParamStr(0)) +
    'DelphiCDSDemo.ini');
  try
    Ini.WriteInteger('Views', 'InitialDataSet', 0);
    for I := 0 to 3 do
    begin
      Section := 'Views_' + DataSetNames[I];
      Ini.EraseSection(Section);
      Ini.WriteInteger(Section, 'Count', 5);
      Ini.WriteInteger(Section, 'InitialID', 1);
      Ini.WriteInteger(Section, 'NextID', 6);
      for J := 1 to 5 do
      begin
        Key := IntToStr(J);
        Ini.WriteInteger(Section, 'ID' + Key, J);
        Ini.WriteString(Section, 'Name' + Key,
          HexEncode('Vista ' + Key));
        Section := 'View_' + DataSetNames[I] + '_' + Key;
        Ini.EraseSection(Section);
        Ini.WriteInteger(Section, 'Version', 1);
        Ini.WriteInteger(Section, 'ViewType', J - 1);
        Ini.WriteString(Section, 'TitleField', TitleFields[I]);
        Ini.WriteString(Section, 'GroupField', GroupFields[I]);
        Ini.WriteString(Section, 'DateField', DateFields[I]);
        if (I = 2) and (J = 4) then
        begin
          Ini.WriteInteger(Section, 'FilterCount', 1);
          Ini.WriteString(Section, 'FilterField1', 'Titulo');
          Ini.WriteInteger(Section, 'ConditionCount1', 1);
          Ini.WriteInteger(Section, 'Operator1_1', 0);
          Ini.WriteInteger(Section, 'Join1_1', 0);
          Ini.WriteString(Section, 'Value1_1',
            HexEncode('Revisar agenda'));
        end;
        if J = 1 then
        begin
          Ini.WriteInteger(Section, 'GroupCount', 2);
          Ini.WriteString(Section, 'GroupField1', GroupFields[I]);
          Ini.WriteString(Section, 'GroupField2', DateFields[I]);
        end;
        Section := 'Views_' + DataSetNames[I];
      end;
    end;
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;

procedure PrepareLegacy;
var
  Ini: TMemIniFile;
  I, J: Integer;
  Section: string;
begin
  Ini := TMemIniFile.Create(ExtractFilePath(ParamStr(0)) +
    'DelphiCDSDemo.ini');
  try
    Ini.EraseSection('Views');
    for I := 0 to 3 do
    begin
      Ini.EraseSection('Views_' + DataSetNames[I]);
      for J := 1 to 5 do
        Ini.EraseSection('View_' + DataSetNames[I] + '_' +
          IntToStr(J));
    end;
    Section := 'Tareas';
    Ini.EraseSection(Section);
    Ini.WriteInteger(Section, 'Version', 1);
    Ini.WriteInteger(Section, 'ColumnCount', 1);
    Ini.WriteString(Section, 'Column1', 'Titulo');
    Ini.WriteInteger(Section, 'Width_Titulo', 250);
    Ini.WriteBool(Section, 'Visible_Titulo', True);
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;

function FindCombo(Form: TForm; const FirstItem: string): TComboBox;
var
  I: Integer;
  Combo: TComboBox;
begin
  Result := nil;
  for I := 0 to Form.ComponentCount - 1 do
    if Form.Components[I] is TComboBox then
    begin
      Combo := TComboBox(Form.Components[I]);
      if (Combo.Items.Count > 0) and
        (Combo.Items[0] = FirstItem) then
      begin
        Result := Combo;
        Exit;
      end;
    end;
end;

function VisibleDataControls(Form: TForm): Integer;
var
  I: Integer;
  Control: TComponent;
begin
  Result := 0;
  for I := 0 to Form.ComponentCount - 1 do
  begin
    Control := Form.Components[I];
    if ((Control is TDBGrid) or (Control is TStringGrid) or
      (Control is TListBox)) and TWinControl(Control).Visible then
      Inc(Result);
  end;
end;

function VisibleStringGrid(Form: TForm): TStringGrid;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Form.ComponentCount - 1 do
    if (Form.Components[I] is TStringGrid) and
      TStringGrid(Form.Components[I]).Visible then
    begin
      Result := TStringGrid(Form.Components[I]);
      Exit;
    end;
end;

function VisibleList(Form: TForm): TListBox;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Form.ComponentCount - 1 do
    if (Form.Components[I] is TListBox) and
      TListBox(Form.Components[I]).Visible then
    begin
      Result := TListBox(Form.Components[I]);
      Exit;
    end;
end;

function RecordCells(Grid: TStringGrid): Integer;
var
  Col, Row: Integer;
begin
  Result := 0;
  for Col := 0 to Grid.ColCount - 1 do
    for Row := 1 to Grid.RowCount - 1 do
      if Integer(Grid.Objects[Col, Row]) > 0 then
        Inc(Result);
end;

function FindDemo(Form: TForm): TDemoData;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to Form.ComponentCount - 1 do
    if Form.Components[I] is TDemoData then
    begin
      Result := TDemoData(Form.Components[I]);
      Exit;
    end;
end;

type
  TTestMainForm = class(TMainForm)
  public
    procedure TestMoveGroup(RecNo, GroupIndex: Integer);
    procedure TestMoveDate(RecNo: Integer; TargetDate: TDateTime);
  end;

procedure TTestMainForm.TestMoveGroup(RecNo, GroupIndex: Integer);
begin
  MoveRecordToGroup(RecNo, GroupIndex);
end;

procedure TTestMainForm.TestMoveDate(RecNo: Integer;
  TargetDate: TDateTime);
begin
  MoveRecordToDate(RecNo, TargetDate);
end;

var
  Form: TTestMainForm;
  DataSets, Views: TComboBox;
  Grid: TStringGrid;
  List: TListBox;
  Demo: TDemoData;
  Tasks: TClientDataSet;
  I, J, BeforeRows, RecNo, Col, Row: Integer;
  Ini: TMemIniFile;
begin
  Form := nil;
  try
    PrepareViews;
    Form := TTestMainForm.Create(nil);
    DataSets := FindCombo(Form, 'Usuarios');
    Views := FindCombo(Form, 'Vista 1');
    Demo := FindDemo(Form);
    if (DataSets = nil) or (Views = nil) or (Demo = nil) then
      raise Exception.Create('Selectores de CDS o vista ausentes');
    Tasks := Demo.DataSets[2];
    for I := 0 to 3 do
    begin
      DataSets.ItemIndex := I;
      DataSets.OnChange(DataSets);
      if Views.Items.Count <> 5 then
        raise Exception.Create('Numero de vistas incorrecto');
      for J := 0 to 4 do
      begin
        Views.ItemIndex := J;
        Views.OnChange(Views);
        if VisibleDataControls(Form) <> 1 then
          raise Exception.Create('Vista sin un control de datos unico');
        if J in [1, 2] then
        begin
          List := VisibleList(Form);
          if (List = nil) or (List.Items.Count <> 100) or
            (List.ClientWidth = 0) or (List.ClientHeight = 0) then
            raise Exception.Create('Lista o tarjetas sin 100 registros');
        end;
        if J = 0 then
        begin
          Grid := VisibleStringGrid(Form);
          if (Grid = nil) or (Grid.RowCount < 3) then
            raise Exception.Create('Agrupacion no visible');
          BeforeRows := Grid.RowCount;
          Grid.Row := 1;
          Grid.OnDblClick(Grid);
          if Grid.RowCount >= BeforeRows then
            raise Exception.Create('Grupo no contraido');
        end;
        if J = 3 then
        begin
          Grid := VisibleStringGrid(Form);
          if (Grid = nil) or
            ((I <> 2) and (RecordCells(Grid) <> 100)) or
            ((I = 2) and ((RecordCells(Grid) <> 1) or
              (Grid.ColCount <> 2))) then
            raise Exception.Create('Kanban con columnas incorrectas');
          if I = 2 then
          begin
            Tasks := Demo.DataSets[2];
            RecNo := Integer(Grid.Objects[0, 1]);
            Tasks.RecNo := RecNo;
            if Tasks.FieldByName('Completada').AsBoolean then
              raise Exception.Create('Primera columna no es pendiente');
            Form.TestMoveGroup(RecNo, 1);
            Tasks.RecNo := RecNo;
            if not Tasks.FieldByName('Completada').AsBoolean then
              raise Exception.Create('Arrastre no actualizo el CDS');
            if (Grid.ColCount <> 2) or
              (Pos('(0)', Grid.Cells[0, 0]) = 0) or
              (RecordCells(Grid) <> 1) then
              raise Exception.Create('Columna vacia de kanban desaparecio');
          end;
        end;
        if J = 4 then
        begin
          Grid := VisibleStringGrid(Form);
          if (Grid = nil) or (Grid.ColCount <> 7) then
            raise Exception.Create('Calendario sin siete dias');
          if I = 2 then
          begin
            RecNo := 0;
            for Col := 0 to Grid.ColCount - 1 do
              for Row := 1 to Grid.RowCount - 1 do
                if (RecNo = 0) and
                  (Integer(Grid.Objects[Col, Row]) > 0) then
                  RecNo := Integer(Grid.Objects[Col, Row]);
            if RecNo = 0 then
              raise Exception.Create('Calendario sin tareas del mes');
            Form.TestMoveDate(RecNo, Date);
            Tasks.RecNo := RecNo;
            if Trunc(Tasks.FieldByName('Vencimiento').AsDateTime) <>
              Trunc(Date) then
              raise Exception.Create('Cambio de dia no actualizo el CDS');
          end;
        end;
      end;
      Writeln('OK: ', DataSetNames[I], ' en cinco vistas');
    end;
    Form.Free;
    Form := nil;
    PrepareLegacy;
    Form := TTestMainForm.Create(nil);
    DataSets := FindCombo(Form, 'Usuarios');
    DataSets.ItemIndex := 2;
    DataSets.OnChange(DataSets);
    Form.Free;
    Form := nil;
    Ini := TMemIniFile.Create(ExtractFilePath(ParamStr(0)) +
      'DelphiCDSDemo.ini');
    try
      if Ini.ReadInteger('View_Tareas_1', 'Version', 0) <> 1 then
        raise Exception.Create('INI anterior no migrado');
      if Ini.ReadInteger('View_Tareas_1', 'Width_Titulo', 0) <> 250 then
        raise Exception.Create('Anchura anterior no conservada');
    finally
      Ini.Free;
    end;
    Writeln('OK: migracion del INI anterior');
  except
    on E: Exception do
    begin
      Writeln('ERROR: ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
  Form.Free;
end.
