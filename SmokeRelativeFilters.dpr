program SmokeRelativeFilters;

{$APPTYPE CONSOLE}

uses
  SysUtils, DB, DBClient, MidasLib, DemoData, ColumnFilter;

var
  Demo: TDemoData;
  Tasks: TClientDataSet;
  Condition: TFilterCondition;
begin
  Demo := nil;
  Condition := nil;
  try
    Demo := TDemoData.Create(nil);
    Tasks := Demo.DataSets[2];
    Tasks.Append;
    Tasks.FieldByName('Titulo').AsString := 'Prueba relativa';
    Tasks.FieldByName('Responsable').AsString := 'Ana Garcia';
    Tasks.FieldByName('Vencimiento').AsDateTime := Date;
    Tasks.FieldByName('Completada').AsBoolean := False;
    Tasks.Post;

    CurrentFilterUser := 'Ana Garcia';
    Condition := TFilterCondition.Create;
    Condition.Operator := foEqual;
    Condition.SetValueForField(Tasks.FieldByName('Responsable'),
      '@usuario');
    if not Condition.Matches(Tasks.FieldByName('Responsable')) then
      raise Exception.Create('Usuario actual no coincide');
    CurrentFilterUser := 'Luis Moreno';
    if Condition.Matches(Tasks.FieldByName('Responsable')) then
      raise Exception.Create('Usuario incorrecto coincide');

    Condition.SetValueForField(Tasks.FieldByName('Vencimiento'),
      '@semana');
    if not Condition.Matches(Tasks.FieldByName('Vencimiento')) then
      raise Exception.Create('Semana actual no coincide');

    Tasks.Edit;
    Tasks.FieldByName('Completada').AsBoolean := True;
    Tasks.Post;
    if Trunc(Tasks.FieldByName('FechaFinalizacion').AsDateTime) <>
      Trunc(Date) then
      raise Exception.Create('Fecha de finalizacion no registrada');
    Condition.SetValueForField(
      Tasks.FieldByName('FechaFinalizacion'), '@mes');
    if not Condition.Matches(
      Tasks.FieldByName('FechaFinalizacion')) then
      raise Exception.Create('Mes actual no coincide');

    Tasks.Edit;
    Tasks.FieldByName('Completada').AsBoolean := False;
    Tasks.Post;
    if not Tasks.FieldByName('FechaFinalizacion').IsNull then
      raise Exception.Create('Fecha de finalizacion no borrada');
    Writeln('OK: usuario, semana, mes y finalizacion');
  except
    on E: Exception do
    begin
      Writeln('ERROR: ', E.ClassName, ': ', E.Message);
      Halt(1);
    end;
  end;
  Condition.Free;
  Demo.Free;
end.
