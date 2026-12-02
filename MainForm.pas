unit MainForm;

interface

uses
  Classes, DB, DBClient, Forms, Controls, StdCtrls, ExtCtrls, DBGrids,
  Windows, Grids,
  DemoData, ColumnFilter;

type
  TFilterStateEvent = function(const FieldName: string): Boolean of object;
  TFilterClickEvent = procedure(Column: TColumn) of object;
  TSortStateEvent = function(const FieldName: string): Integer of object;

  TAutoFitDBGrid = class(TDBGrid)
  private
    FStretchInProgress: Boolean;
    FHasBlankColumn: Boolean;
    FOnFilterState: TFilterStateEvent;
    FOnFilterClick: TFilterClickEvent;
    FOnSortState: TSortStateEvent;
    FOnLayoutChanged: TNotifyEvent;
    function SortIconAt(X, Y: Integer): Integer;
    function FilterIconAt(X, Y: Integer): Integer;
  protected
    procedure ColWidthsChanged; override;
    procedure ColumnMoved(FromIndex, ToIndex: Longint); override;
    procedure Resize; override;
    procedure DrawCell(ACol, ARow: Longint; ARect: TRect;
      AState: TGridDrawState); override;
    procedure TitleClick(Column: TColumn); override;
  public
    procedure ShowDataSet(ADataSet: TDataSet);
    procedure StretchBlankColumn;
    function SeparatorColumnAt(X, Y: Integer): Integer;
    function IsDataCellAt(X, Y: Integer): Boolean;
    procedure FitColumn(AIndex: Integer);
    property OnFilterState: TFilterStateEvent read FOnFilterState
      write FOnFilterState;
    property OnFilterClick: TFilterClickEvent read FOnFilterClick
      write FOnFilterClick;
    property OnSortState: TSortStateEvent read FOnSortState
      write FOnSortState;
    property OnLayoutChanged: TNotifyEvent read FOnLayoutChanged
      write FOnLayoutChanged;
  end;

  TMainForm = class(TForm)
  private
    FDemo: TDemoData;
    FSource: TDataSource;
    FSelector: TComboBox;
    FViewSelector: TComboBox;
    FDisplay: TListBox;
    FBoard: TStringGrid;
    FCalendar: TStringGrid;
    FGroupedGrid: TStringGrid;
    FGroupValues: TStringList;
    FGroupField: string;
    FDateField: string;
    FCalendarMonth: TDateTime;
    FCalendarDates: array of TDateTime;
    FDragRecNo: Integer;
    FGroupFields: TStringList;
    FCollapsedGroups: TStringList;
    FGroupPaths: TStringList;
    FGroupHeaderSelected: Boolean;
    FViewType: Integer;
    FTitleField: string;
    FTitleButton: TButton;
    FGroupButton: TButton;
    FPrevMonthButton: TButton;
    FNextMonthButton: TButton;
    FFiltersButton: TButton;
    FSortButton: TButton;
    FMonthLabel: TLabel;
    FCurrentUser: TComboBox;
    FNewViewButton: TButton;
    FDuplicateViewButton: TButton;
    FRenameViewButton: TButton;
    FDeleteViewButton: TButton;
    FInitialViewButton: TButton;
    FGrid: TAutoFitDBGrid;
    FNewButton: TButton;
    FEditButton: TButton;
    FDeleteButton: TButton;
    FSearchButton: TButton;
    FColumnsButton: TButton;
    FExportButton: TButton;
    FSearchFrame: TFrame;
    FSearchEdit: TEdit;
    FFilterCheck: TCheckBox;
    FFooterPanel: TPanel;
    FFooterLabel: TLabel;
    FFilteredDataSet: TClientDataSet;
    FSortedDataSet: TClientDataSet;
    FSortFields: TStringList;
    FColumnFilters: TStringList;
    FHiddenColumns: array[0..3] of TStringList;
    FViews: array[0..3] of TStringList;
    FInitialViewIDs: array[0..3] of Integer;
    FNextViewIDs: array[0..3] of Integer;
    FActiveViewID: Integer;
    FInitialDataSetIndex: Integer;
    FSearchText: string;
    FSettingsPath: string;
    FActiveDataSetIndex: Integer;
    FLoadingConfig: Boolean;
    FSettingsWarningShown: Boolean;
    FConfigSaveTimer: TTimer;
    FDayTimer: TTimer;
    FFilterDay: TDateTime;
    function SelectedDataSet: TClientDataSet;
    procedure SelectDataSet(Sender: TObject);
    procedure SelectView(Sender: TObject);
    procedure NewViewClick(Sender: TObject);
    procedure DuplicateViewClick(Sender: TObject);
    procedure RenameViewClick(Sender: TObject);
    procedure DeleteViewClick(Sender: TObject);
    procedure InitialViewClick(Sender: TObject);
    procedure TitleClick(Sender: TObject);
    procedure UserChanged(Sender: TObject);
    procedure RefreshUserSelector;
    procedure DisplayClick(Sender: TObject);
    procedure DisplayDblClick(Sender: TObject);
    procedure DisplayDrawItem(Control: TWinControl; Index: Integer;
      Rect: TRect; State: TOwnerDrawState);
    procedure RefreshDisplay;
    function ChooseViewType(var ViewType: Integer): Boolean;
    procedure ShowViewType;
    procedure GroupClick(Sender: TObject);
    procedure PrevMonthClick(Sender: TObject);
    procedure NextMonthClick(Sender: TObject);
    procedure FiltersClick(Sender: TObject);
    procedure SortClick(Sender: TObject);
    procedure BoardSelectCell(Sender: TObject; ACol, ARow: Integer;
      var CanSelect: Boolean);
    procedure BoardDblClick(Sender: TObject);
    procedure BoardDrawCell(Sender: TObject; ACol, ARow: Longint;
      Rect: TRect; State: TGridDrawState);
    procedure CalendarDrawCell(Sender: TObject; ACol, ARow: Longint;
      Rect: TRect; State: TGridDrawState);
    procedure BoardMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure BoardDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure BoardDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure RefreshBoard;
    procedure RefreshCalendar;
    procedure RefreshGroupedGrid;
    procedure GroupedSelectCell(Sender: TObject; ACol, ARow: Integer;
      var CanSelect: Boolean);
    procedure GroupedDblClick(Sender: TObject);
    procedure GroupedDrawCell(Sender: TObject; ACol, ARow: Longint;
      Rect: TRect; State: TGridDrawState);
    procedure LoadViewList(Index: Integer);
    procedure RefreshViewSelector;
    procedure SaveViewList(Index: Integer);
    function CurrentSection: string;
    function ViewSection(Index, ViewID: Integer): string;
    procedure CopyViewConfig(Index, SourceID, TargetID: Integer);
    procedure ActivateView(ViewID: Integer);
    function ViewNameValid(const Name: string; IgnoreIndex: Integer): Boolean;
    procedure DataChanged(Sender: TObject; Field: TField);
    procedure UpdateButtons;
    procedure UpdateFooter;
    procedure OpenEditor(AIsNew: Boolean);
    procedure NewClick(Sender: TObject);
    procedure EditClick(Sender: TObject);
    procedure GridDblClick(Sender: TObject);
    procedure DeleteClick(Sender: TObject);
    procedure SearchClick(Sender: TObject);
    procedure ColumnsClick(Sender: TObject);
    procedure ExportClick(Sender: TObject);
    procedure ApplyColumnVisibility;
    procedure CloseSearchClick(Sender: TObject);
    procedure SearchChanged(Sender: TObject);
    procedure ApplySearch;
    procedure SearchFilterRecord(DataSet: TDataSet; var Accept: Boolean);
    procedure GridTitleClick(Column: TColumn);
    procedure GridColumnMoved(Sender: TObject;
      FromIndex, ToIndex: Integer);
    procedure GridLayoutChanged(Sender: TObject);
    procedure ConfigSaveTimerTick(Sender: TObject);
    procedure DayTimerTick(Sender: TObject);
    procedure MarkConfigChanged;
    procedure SaveCurrentConfig;
    procedure LoadCurrentConfig;
    function FindGridColumn(const FieldName: string): TColumn;
    procedure ApplySort;
    procedure ClearSort;
    procedure UpdateSortTitles;
    procedure ClearColumnFilters;
    function GridFilterState(const FieldName: string): Boolean;
    procedure GridFilterClick(Column: TColumn);
    function GridSortState(const FieldName: string): Integer;
    procedure GridDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
  protected
    procedure MoveRecordToGroup(RecNo, GroupIndex: Integer);
    procedure MoveRecordToDate(RecNo: Integer; TargetDate: TDateTime);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  CDSMainForm: TMainForm;

implementation

uses
  SysUtils, Graphics, Dialogs, IniFiles, RecordEditor, ColumnChooser,
  GroupChooser;

function HexEncode(const Value: string): string;
const
  Digits = '0123456789ABCDEF';
var
  I: Integer;
  B: Byte;
begin
  SetLength(Result, Length(Value) * 2);
  for I := 1 to Length(Value) do
  begin
    B := Ord(Value[I]);
    Result[I * 2 - 1] := Digits[(B shr 4) + 1];
    Result[I * 2] := Digits[(B and $0F) + 1];
  end;
end;

function HexDigit(C: Char): Integer;
begin
  case C of
    '0'..'9': Result := Ord(C) - Ord('0');
    'A'..'F': Result := Ord(C) - Ord('A') + 10;
    'a'..'f': Result := Ord(C) - Ord('a') + 10;
  else
    Result := -1;
  end;
end;

function HexDecode(const Value: string): string;
var
  I, HighDigit, LowDigit: Integer;
begin
  Result := '';
  if (Length(Value) mod 2) <> 0 then
    Exit;
  SetLength(Result, Length(Value) div 2);
  for I := 1 to Length(Result) do
  begin
    HighDigit := HexDigit(Value[I * 2 - 1]);
    LowDigit := HexDigit(Value[I * 2]);
    if (HighDigit < 0) or (LowDigit < 0) then
    begin
      Result := '';
      Exit;
    end;
    Result[I] := Char(HighDigit * 16 + LowDigit);
  end;
end;

function DataSetName(Index: Integer): string;
const
  Names: array[0..3] of string =
    ('Usuarios', 'Pacientes', 'Tareas', 'Medicamentos');
begin
  if (Index < Low(Names)) or (Index > High(Names)) then
    Result := ''
  else
    Result := Names[Index];
end;

function GroupSegment(Field: TField): string;
const
  Digits = '0123456789ABCDEF';
var
  Number: Double;
  Bytes: array[0..7] of Byte;
  I: Integer;
begin
  if Field.IsNull or (Field.AsString = '') then
  begin
    Result := '00';
    Exit;
  end;
  Result := '01';
  if Field.DataType = ftBoolean then
  begin
    if Field.AsBoolean then
      Result := Result + '1'
    else
      Result := Result + '0';
  end
  else if Field.DataType in [ftSmallint, ftInteger, ftWord,
    ftFloat, ftCurrency, ftBCD, ftAutoInc, ftLargeint,
    ftDate, ftTime, ftDateTime] then
  begin
    Number := Field.AsFloat;
    Move(Number, Bytes, SizeOf(Number));
    if (Bytes[7] and $80) <> 0 then
      for I := 0 to 7 do
        Bytes[I] := Bytes[I] xor $FF
    else
      Bytes[7] := Bytes[7] xor $80;
    for I := 7 downto 0 do
      Result := Result + Digits[(Bytes[I] shr 4) + 1] +
        Digits[(Bytes[I] and $0F) + 1];
  end
  else
    Result := Result + HexEncode(AnsiUpperCase(Field.AsString));
end;

function EscapeCsvField(const Value: string): string;
begin
  if (Pos(';', Value) > 0) or (Pos('"', Value) > 0) or
    (Pos(#13, Value) > 0) or (Pos(#10, Value) > 0) then
    Result := '"' + StringReplace(Value, '"', '""', [rfReplaceAll]) + '"'
  else
    Result := Value;
end;

function FilterOperatorAllowed(Field: TField;
  AOperator: TFilterOperator): Boolean;
begin
  if Field.DataType = ftBoolean then
    Result := AOperator in [foTrue, foFalse]
  else if Field.DataType in [ftSmallint, ftInteger, ftWord, ftFloat,
    ftCurrency, ftBCD, ftAutoInc, ftLargeint, ftDate, ftTime, ftDateTime] then
    Result := AOperator in [foEqual, foNotEqual, foGreater, foLess]
  else
    Result := AOperator in [foContains, foNotContains, foEqual, foNotEqual];
end;

procedure TAutoFitDBGrid.ColWidthsChanged;
begin
  inherited ColWidthsChanged;
  StretchBlankColumn;
  if Assigned(FOnLayoutChanged) then
    FOnLayoutChanged(Self);
end;

procedure TAutoFitDBGrid.ColumnMoved(FromIndex, ToIndex: Longint);
var
  I: Integer;
begin
  inherited ColumnMoved(FromIndex, ToIndex);
  if FHasBlankColumn then
    for I := 0 to Columns.Count - 1 do
      if Columns[I].Field = nil then
      begin
        if I <> Columns.Count - 1 then
          Columns[I].Index := Columns.Count - 1;
        Break;
      end;
  StretchBlankColumn;
end;

procedure TAutoFitDBGrid.Resize;
begin
  inherited Resize;
  StretchBlankColumn;
end;

function TAutoFitDBGrid.SortIconAt(X, Y: Integer): Integer;
var
  Cell: TGridCoord;
  R: TRect;
begin
  Result := -1;
  if not PtInRect(ClientRect, Point(X, Y)) then
    Exit;
  Cell := MouseCoord(X, Y);
  if (Cell.Y <> FixedRows - 1) or (Cell.X < IndicatorOffset) then
    Exit;
  Result := RawToDataColumn(Cell.X);
  if (Result < 0) or (Result >= Columns.Count) then
  begin
    Result := -1;
    Exit;
  end;
  if (Columns[Result].Field = nil) or Columns[Result].Field.IsBlob then
  begin
    Result := -1;
    Exit;
  end;
  R := CellRect(Cell.X, Cell.Y);
  if (X < R.Left + 2) or (X >= R.Left + 22) then
    Result := -1;
end;

function TAutoFitDBGrid.FilterIconAt(X, Y: Integer): Integer;
var
  Cell: TGridCoord;
  R: TRect;
begin
  Result := -1;
  if not PtInRect(ClientRect, Point(X, Y)) then
    Exit;
  Cell := MouseCoord(X, Y);
  if (Cell.Y <> FixedRows - 1) or (Cell.X < IndicatorOffset) then
    Exit;
  Result := RawToDataColumn(Cell.X);
  if (Result < 0) or (Result >= Columns.Count) then
  begin
    Result := -1;
    Exit;
  end;
  if Columns[Result].Field = nil then
  begin
    Result := -1;
    Exit;
  end;
  R := CellRect(Cell.X, Cell.Y);
  if (X < R.Right - 23) or (X >= R.Right - 5) then
    Result := -1;
end;

procedure TAutoFitDBGrid.DrawCell(ACol, ARow: Longint; ARect: TRect;
  AState: TGridDrawState);
var
  DataIndex, X, Y, Direction: Integer;
  Active: Boolean;
  P: array[0..5] of TPoint;
  Arrow: array[0..2] of TPoint;
  R: TRect;
begin
  inherited DrawCell(ACol, ARow, ARect, AState);
  if (ARow <> FixedRows - 1) or (ACol < IndicatorOffset) then
    Exit;
  DataIndex := RawToDataColumn(ACol);
  if (DataIndex < 0) or (DataIndex >= Columns.Count) then
    Exit;
  if Columns[DataIndex].Field = nil then
    Exit;
  if not Columns[DataIndex].Field.IsBlob then
  begin
    Direction := 0;
    if Assigned(FOnSortState) then
      Direction := FOnSortState(Columns[DataIndex].FieldName);
    R := ARect;
    Inc(R.Left, 2);
    R.Right := R.Left + 18;
    Dec(R.Bottom);
    Canvas.Brush.Color := clBtnFace;
    Canvas.FillRect(R);
    X := R.Left + 8;
    Y := (R.Top + R.Bottom) div 2;
    if Direction = 0 then
    begin
      Canvas.Pen.Color := clGrayText;
      Canvas.Brush.Color := clBtnFace;
      Arrow[0] := Point(X - 3, Y - 1);
      Arrow[1] := Point(X + 3, Y - 1);
      Arrow[2] := Point(X, Y - 4);
      Canvas.Polygon(Arrow);
      Arrow[0] := Point(X - 3, Y + 1);
      Arrow[1] := Point(X + 3, Y + 1);
      Arrow[2] := Point(X, Y + 4);
      Canvas.Polygon(Arrow);
    end
    else
    begin
      Canvas.Pen.Color := clBlack;
      Canvas.Brush.Color := clBlack;
      if Direction = 1 then
      begin
        Arrow[0] := Point(X - 3, Y + 2);
        Arrow[1] := Point(X + 3, Y + 2);
        Arrow[2] := Point(X, Y - 3);
      end
      else
      begin
        Arrow[0] := Point(X - 3, Y - 2);
        Arrow[1] := Point(X + 3, Y - 2);
        Arrow[2] := Point(X, Y + 3);
      end;
      Canvas.Polygon(Arrow);
    end;
  end;
  Active := Assigned(FOnFilterState) and
    FOnFilterState(Columns[DataIndex].FieldName);
  R := ARect;
  R.Left := R.Right - 23;
  Dec(R.Right, 5);
  Dec(R.Bottom);
  Canvas.Brush.Color := clBtnFace;
  Canvas.FillRect(R);
  X := (R.Left + R.Right) div 2;
  Y := (R.Top + R.Bottom) div 2;
  P[0] := Point(X - 5, Y - 3);
  P[1] := Point(X + 5, Y - 3);
  P[2] := Point(X + 1, Y);
  P[3] := Point(X + 1, Y + 3);
  P[4] := Point(X - 1, Y + 2);
  P[5] := Point(X - 1, Y);
  if Active then
  begin
    R.Left := X - 6;
    R.Right := X + 6;
    R.Top := Y - 6;
    R.Bottom := Y + 6;
    if R.Top < ARect.Top then
      R.Top := ARect.Top;
    if R.Bottom > ARect.Bottom - 1 then
      R.Bottom := ARect.Bottom - 1;
    Canvas.Brush.Color := RGB(55, 115, 55);
    Canvas.FillRect(R);
    Canvas.Pen.Color := clWhite;
    Canvas.Brush.Color := clWhite;
  end
  else
  begin
    Canvas.Pen.Color := clGrayText;
    Canvas.Brush.Color := clBtnFace;
  end;
  Canvas.Polygon(P);
end;

procedure TAutoFitDBGrid.TitleClick(Column: TColumn);
var
  P: TPoint;
begin
  GetCursorPos(P);
  P := ScreenToClient(P);
  if (FilterIconAt(P.X, P.Y) = Column.Index) and
    Assigned(FOnFilterClick) then
    FOnFilterClick(Column)
  else if SortIconAt(P.X, P.Y) = Column.Index then
    inherited TitleClick(Column);
end;

procedure TAutoFitDBGrid.ShowDataSet(ADataSet: TDataSet);
var
  I: Integer;
  Column: TColumn;
begin
  FHasBlankColumn := False;
  Columns.Clear;
  DataSource.DataSet := ADataSet;
  if ADataSet = nil then
    Exit;
  for I := 0 to ADataSet.FieldCount - 1 do
    if ADataSet.Fields[I].Visible then
    begin
      Column := Columns.Add;
      Column.FieldName := ADataSet.Fields[I].FieldName;
      Column.Width := Column.Width + 24;
      if not Column.Field.IsBlob then
      begin
        Column.Title.Caption := '         ' + Column.Field.DisplayLabel;
        Column.Width := Column.Width + 30;
      end;    end;
  Column := Columns.Add;
  Column.Title.Caption := '';
  Column.ReadOnly := True;
  Column.Width := 24;
  FHasBlankColumn := True;
  StretchBlankColumn;
end;

procedure TAutoFitDBGrid.StretchBlankColumn;
var
  Info: TGridDrawInfo;
  I, UsedWidth, NewWidth: Integer;
  BlankColumn: TColumn;
begin
  if FStretchInProgress or not FHasBlankColumn or (Columns.Count = 0)
    or (ClientWidth <= 0) then
    Exit;
  BlankColumn := Columns[Columns.Count - 1];
  CalcFixedInfo(Info);
  UsedWidth := 0;
  for I := 0 to ColCount - 1 do
    Inc(UsedWidth, ColWidths[I] + Info.Horz.EffectiveLineWidth);
  NewWidth := BlankColumn.Width + ClientWidth - UsedWidth;
  if NewWidth < 24 then
    NewWidth := 24;
  if NewWidth = BlankColumn.Width then
    Exit;
  FStretchInProgress := True;
  try
    BlankColumn.Width := NewWidth;
  finally
    FStretchInProgress := False;
  end;
end;
function TAutoFitDBGrid.SeparatorColumnAt(X, Y: Integer): Integer;
var
  Info: TGridDrawInfo;
  State: TGridState;
  RawIndex, SizingPos, SizingOfs: Integer;
begin
  Result := -1;
  if not (dgColumnResize in Options) then
    Exit;
  CalcDrawInfo(Info);
  CalcSizingState(X, Y, State, RawIndex, SizingPos, SizingOfs, Info);
  if (State <> gsColSizing) or (RawIndex < IndicatorOffset) then
    Exit;
  Result := RawToDataColumn(RawIndex);
  if (Result < 0) or (Result >= Columns.Count) then
    Result := -1;
  if (Result >= 0) and (Columns[Result].Field = nil) then
    Result := -1;
end;

function TAutoFitDBGrid.IsDataCellAt(X, Y: Integer): Boolean;
var
  Cell: TGridCoord;
  DataIndex: Integer;
begin
  Cell := MouseCoord(X, Y);
  Result := (Cell.Y >= FixedRows) and (Cell.X >= IndicatorOffset);
  if not Result then
    Exit;
  DataIndex := RawToDataColumn(Cell.X);
  Result := (DataIndex >= 0) and (DataIndex < Columns.Count);
  if Result then
    Result := Columns[DataIndex].Field <> nil;
end;

procedure TAutoFitDBGrid.FitColumn(AIndex: Integer);
var
  C: TDataSet;
  Field: TField;
  Bookmark: TBookmark;
  SavedFont: TFont;
  NewWidth, TextWidth: Integer;
begin
  if (AIndex < 0) or (AIndex >= Columns.Count) then
    Exit;
  Field := Columns[AIndex].Field;
  if Field = nil then
    Exit;
  SavedFont := TFont.Create;
  try
    SavedFont.Assign(Canvas.Font);
    Canvas.Font.Assign(Columns[AIndex].Title.Font);
    NewWidth := Canvas.TextWidth(Columns[AIndex].Title.Caption) + 40;
    if (Field <> nil) and (DataSource <> nil) then
    begin
      C := DataSource.DataSet;
      if (C <> nil) and C.Active and not C.IsEmpty then
      begin
        Canvas.Font.Assign(Columns[AIndex].Font);
        Bookmark := C.GetBookmark;
        C.DisableControls;
        try
          try
            C.First;
            while not C.Eof do
            begin
              TextWidth := Canvas.TextWidth(Field.DisplayText) + 16;
              if TextWidth > NewWidth then
                NewWidth := TextWidth;
              C.Next;
            end;
          finally
            C.GotoBookmark(Bookmark);
          end;
        finally
          C.FreeBookmark(Bookmark);
          C.EnableControls;
        end;
      end;
    end;
    if NewWidth < 40 then
      NewWidth := 40;
    if NewWidth > 600 then
      NewWidth := 600;
    Columns[AIndex].Width := NewWidth;
  finally
    Canvas.Font.Assign(SavedFont);
    SavedFont.Free;
  end;
end;
constructor TMainForm.Create(AOwner: TComponent);
var
  Bar: TPanel;
  SelectorLabel: TLabel;
  SearchLabel: TLabel;
  CloseSearchButton: TButton;
  I: Integer;
begin
  inherited CreateNew(AOwner);
  FLoadingConfig := True;
  FActiveDataSetIndex := -1;
  FActiveViewID := -1;
  FSettingsPath := ExtractFilePath(ParamStr(0)) + 'DelphiCDSDemo.ini';
  Caption := 'Gestion generica de ClientDataSet';
  Position := poScreenCenter;
  Width := 980;
  Height := 600;
  Constraints.MinWidth := 910;

  FDemo := TDemoData.Create(Self);
  FSource := TDataSource.Create(Self);
  FSortFields := TStringList.Create;
  FColumnFilters := TStringList.Create;
  FGroupValues := TStringList.Create;
  FGroupFields := TStringList.Create;
  FCollapsedGroups := TStringList.Create;
  FGroupPaths := TStringList.Create;
  for I := Low(FHiddenColumns) to High(FHiddenColumns) do
  begin
    FHiddenColumns[I] := TStringList.Create;
    FViews[I] := TStringList.Create;
    LoadViewList(I);
  end;
  FConfigSaveTimer := TTimer.Create(Self);
  FConfigSaveTimer.Enabled := False;
  FConfigSaveTimer.Interval := 350;
  FConfigSaveTimer.OnTimer := ConfigSaveTimerTick;
  FFilterDay := Trunc(Date);
  FDayTimer := TTimer.Create(Self);
  FDayTimer.Interval := 60000;
  FDayTimer.OnTimer := DayTimerTick;

  Bar := TPanel.Create(Self);
  Bar.Parent := Self;
  Bar.Align := alTop;
  Bar.Height := 142;
  Bar.BevelOuter := bvNone;

  SelectorLabel := TLabel.Create(Self);
  SelectorLabel.Parent := Bar;
  SelectorLabel.Left := 16;
  SelectorLabel.Top := 10;
  SelectorLabel.Caption := 'Conjunto de datos';

  FSelector := TComboBox.Create(Self);
  FSelector.Parent := Bar;
  FSelector.Left := 16;
  FSelector.Top := 29;
  FSelector.Width := 240;
  FSelector.Style := csDropDownList;
  FSelector.Items.Add('Usuarios');
  FSelector.Items.Add('Pacientes');
  FSelector.Items.Add('Tareas');
  FSelector.Items.Add('Medicamentos');
  FSelector.ItemIndex := FInitialDataSetIndex;
  FSelector.OnChange := SelectDataSet;

  FViewSelector := TComboBox.Create(Self);
  FViewSelector.Parent := Bar;
  FViewSelector.Left := 16;
  FViewSelector.Top := 78;
  FViewSelector.Width := 240;
  FViewSelector.Style := csDropDownList;
  FViewSelector.OnChange := SelectView;

  FNewViewButton := TButton.Create(Self);
  FNewViewButton.Parent := Bar;
  FNewViewButton.SetBounds(270, 77, 90, 25);
  FNewViewButton.Caption := 'Nueva vista';
  FNewViewButton.OnClick := NewViewClick;

  FDuplicateViewButton := TButton.Create(Self);
  FDuplicateViewButton.Parent := Bar;
  FDuplicateViewButton.SetBounds(367, 77, 90, 25);
  FDuplicateViewButton.Caption := 'Duplicar';
  FDuplicateViewButton.OnClick := DuplicateViewClick;

  FRenameViewButton := TButton.Create(Self);
  FRenameViewButton.Parent := Bar;
  FRenameViewButton.SetBounds(464, 77, 90, 25);
  FRenameViewButton.Caption := 'Renombrar';
  FRenameViewButton.OnClick := RenameViewClick;

  FDeleteViewButton := TButton.Create(Self);
  FDeleteViewButton.Parent := Bar;
  FDeleteViewButton.SetBounds(561, 77, 90, 25);
  FDeleteViewButton.Caption := 'Borrar vista';
  FDeleteViewButton.OnClick := DeleteViewClick;

  FInitialViewButton := TButton.Create(Self);
  FInitialViewButton.Parent := Bar;
  FInitialViewButton.SetBounds(658, 77, 160, 25);
  FInitialViewButton.Caption := 'Usar al iniciar';
  FInitialViewButton.OnClick := InitialViewClick;

  FTitleButton := TButton.Create(Self);
  FTitleButton.Parent := Bar;
  FTitleButton.SetBounds(825, 77, 110, 25);
  FTitleButton.Caption := 'Titulo...';
  FTitleButton.OnClick := TitleClick;

  SelectorLabel := TLabel.Create(Self);
  SelectorLabel.Parent := Bar;
  SelectorLabel.Left := 16;
  SelectorLabel.Top := 116;
  SelectorLabel.Caption := 'Usuario actual';

  FCurrentUser := TComboBox.Create(Self);
  FCurrentUser.Parent := Bar;
  FCurrentUser.SetBounds(112, 112, 220, 24);
  FCurrentUser.Style := csDropDownList;
  FDemo.DataSets[0].First;
  while not FDemo.DataSets[0].Eof do
  begin
    FCurrentUser.Items.Add(
      FDemo.DataSets[0].FieldByName('Nombre').AsString);
    FDemo.DataSets[0].Next;
  end;
  FCurrentUser.ItemIndex := 0;
  CurrentFilterUser := FCurrentUser.Text;
  FCurrentUser.OnChange := UserChanged;

  FGroupButton := TButton.Create(Self);
  FGroupButton.Parent := Bar;
  FGroupButton.SetBounds(348, 111, 100, 25);
  FGroupButton.Caption := 'Campo...';
  FGroupButton.OnClick := GroupClick;

  FPrevMonthButton := TButton.Create(Self);
  FPrevMonthButton.Parent := Bar;
  FPrevMonthButton.SetBounds(460, 111, 95, 25);
  FPrevMonthButton.Caption := 'Mes anterior';
  FPrevMonthButton.OnClick := PrevMonthClick;

  FNextMonthButton := TButton.Create(Self);
  FNextMonthButton.Parent := Bar;
  FNextMonthButton.SetBounds(563, 111, 95, 25);
  FNextMonthButton.Caption := 'Mes siguiente';
  FNextMonthButton.OnClick := NextMonthClick;

  FFiltersButton := TButton.Create(Self);
  FFiltersButton.Parent := Bar;
  FFiltersButton.SetBounds(670, 111, 95, 25);
  FFiltersButton.Caption := 'Filtros...';
  FFiltersButton.OnClick := FiltersClick;

  FSortButton := TButton.Create(Self);
  FSortButton.Parent := Bar;
  FSortButton.SetBounds(773, 111, 95, 25);
  FSortButton.Caption := 'Ordenar...';
  FSortButton.OnClick := SortClick;

  FMonthLabel := TLabel.Create(Self);
  FMonthLabel.Parent := Bar;
  FMonthLabel.SetBounds(876, 117, 95, 18);
  FMonthLabel.Alignment := taRightJustify;
  FMonthLabel.Visible := False;

  FNewButton := TButton.Create(Self);
  FNewButton.Parent := Bar;
  FNewButton.Left := 290;
  FNewButton.Top := 28;
  FNewButton.Width := 90;
  FNewButton.Caption := 'Nuevo';
  FNewButton.OnClick := NewClick;

  FEditButton := TButton.Create(Self);
  FEditButton.Parent := Bar;
  FEditButton.Left := 390;
  FEditButton.Top := 28;
  FEditButton.Width := 90;
  FEditButton.Caption := 'Editar';
  FEditButton.OnClick := EditClick;

  FDeleteButton := TButton.Create(Self);
  FDeleteButton.Parent := Bar;
  FDeleteButton.Left := 490;
  FDeleteButton.Top := 28;
  FDeleteButton.Width := 90;
  FDeleteButton.Caption := 'Borrar';
  FDeleteButton.OnClick := DeleteClick;

  FSearchButton := TButton.Create(Self);
  FSearchButton.Parent := Bar;
  FSearchButton.Left := 590;
  FSearchButton.Top := 28;
  FSearchButton.Width := 90;
  FSearchButton.Caption := 'Buscar';
  FSearchButton.OnClick := SearchClick;

  FColumnsButton := TButton.Create(Self);
  FColumnsButton.Parent := Bar;
  FColumnsButton.Left := 690;
  FColumnsButton.Top := 28;
  FColumnsButton.Width := 90;
  FColumnsButton.Caption := 'Columnas...';
  FColumnsButton.OnClick := ColumnsClick;

  FExportButton := TButton.Create(Self);
  FExportButton.Parent := Bar;
  FExportButton.Left := 790;
  FExportButton.Top := 28;
  FExportButton.Width := 90;
  FExportButton.Caption := 'Exportar...';
  FExportButton.OnClick := ExportClick;

  FSearchFrame := TFrame.Create(Self);
  FSearchFrame.Parent := Self;
  FSearchFrame.Align := alTop;
  FSearchFrame.Height := 44;
  FSearchFrame.Visible := False;

  SearchLabel := TLabel.Create(Self);
  SearchLabel.Parent := FSearchFrame;
  SearchLabel.Left := 16;
  SearchLabel.Top := 14;
  SearchLabel.Caption := 'Buscar texto:';

  FSearchEdit := TEdit.Create(Self);
  FSearchEdit.Parent := FSearchFrame;
  FSearchEdit.Left := 105;
  FSearchEdit.Top := 10;
  FSearchEdit.Width := FSearchFrame.Width - 305;
  FSearchEdit.Anchors := [akLeft, akTop, akRight];
  FSearchEdit.OnChange := SearchChanged;

  FFilterCheck := TCheckBox.Create(Self);
  FFilterCheck.Parent := FSearchFrame;
  FFilterCheck.Left := FSearchFrame.Width - 190;
  FFilterCheck.Top := 12;
  FFilterCheck.Width := 85;
  FFilterCheck.Caption := 'Filtrar';
  FFilterCheck.Anchors := [akTop, akRight];
  FFilterCheck.OnClick := SearchChanged;

  CloseSearchButton := TButton.Create(Self);
  CloseSearchButton.Parent := FSearchFrame;
  CloseSearchButton.Left := FSearchFrame.Width - 91;
  CloseSearchButton.Top := 9;
  CloseSearchButton.Width := 75;
  CloseSearchButton.Caption := 'Cerrar';
  CloseSearchButton.Anchors := [akTop, akRight];
  CloseSearchButton.OnClick := CloseSearchClick;

  FGrid := TAutoFitDBGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.Align := alClient;
  FGrid.ReadOnly := True;
  FGrid.Options := (FGrid.Options +
    [dgRowSelect, dgAlwaysShowSelection]) -
    [dgEditing];
  FGrid.DataSource := FSource;
  FGrid.OnDblClick := GridDblClick;
  FGrid.Hint := 'Flechas: ordenar; Mayus + clic: combinar; embudo: filtrar.';
  FGrid.ShowHint := True;
  FGrid.OnDrawColumnCell := GridDrawColumnCell;
  FGrid.OnTitleClick := GridTitleClick;
  FGrid.OnFilterState := GridFilterState;
  FGrid.OnFilterClick := GridFilterClick;
  FGrid.OnSortState := GridSortState;
  FGrid.OnColumnMoved := GridColumnMoved;
  FGrid.OnLayoutChanged := GridLayoutChanged;

  FDisplay := TListBox.Create(Self);
  FDisplay.Parent := Self;
  FDisplay.Align := alClient;
  FDisplay.Visible := False;
  FDisplay.Style := lbOwnerDrawFixed;
  FDisplay.ItemHeight := 34;
  FDisplay.OnClick := DisplayClick;
  FDisplay.OnDblClick := DisplayDblClick;
  FDisplay.OnDrawItem := DisplayDrawItem;

  FBoard := TStringGrid.Create(Self);
  FBoard.Parent := Self;
  FBoard.Align := alClient;
  FBoard.Visible := False;
  FBoard.DefaultColWidth := 200;
  FBoard.DefaultRowHeight := 56;
  FBoard.FixedCols := 0;
  FBoard.OnSelectCell := BoardSelectCell;
  FBoard.OnDblClick := BoardDblClick;
  FBoard.OnDrawCell := BoardDrawCell;
  FBoard.OnMouseDown := BoardMouseDown;
  FBoard.OnDragOver := BoardDragOver;
  FBoard.OnDragDrop := BoardDragDrop;

  FCalendar := TStringGrid.Create(Self);
  FCalendar.Parent := Self;
  FCalendar.Align := alClient;
  FCalendar.Visible := False;
  FCalendar.ColCount := 7;
  FCalendar.FixedCols := 0;
  FCalendar.DefaultColWidth := 125;
  FCalendar.DefaultRowHeight := 42;
  FCalendar.OnSelectCell := BoardSelectCell;
  FCalendar.OnDblClick := BoardDblClick;
  FCalendar.OnDrawCell := CalendarDrawCell;
  FCalendar.OnMouseDown := BoardMouseDown;
  FCalendar.OnDragOver := BoardDragOver;
  FCalendar.OnDragDrop := BoardDragDrop;
  FCalendarMonth := Date;

  FGroupedGrid := TStringGrid.Create(Self);
  FGroupedGrid.Parent := Self;
  FGroupedGrid.Align := alClient;
  FGroupedGrid.Visible := False;
  FGroupedGrid.FixedCols := 0;
  FGroupedGrid.DefaultColWidth := 150;
  FGroupedGrid.OnSelectCell := GroupedSelectCell;
  FGroupedGrid.OnDblClick := GroupedDblClick;
  FGroupedGrid.OnDrawCell := GroupedDrawCell;

  FFooterPanel := TPanel.Create(Self);
  FFooterPanel.Parent := Self;
  FFooterPanel.Align := alBottom;
  FFooterPanel.Height := 24;
  FFooterPanel.BevelOuter := bvNone;

  FFooterLabel := TLabel.Create(Self);
  FFooterLabel.Parent := FFooterPanel;
  FFooterLabel.Align := alRight;
  FFooterLabel.Alignment := taRightJustify;
  FFooterLabel.Layout := tlCenter;
  FFooterLabel.AutoSize := False;
  FFooterLabel.Width := 258;
  FFooterLabel.Caption := 'Registro 0 de 0 ';

  FSource.OnDataChange := DataChanged;
  SelectDataSet(nil);
end;

destructor TMainForm.Destroy;
var
  I: Integer;
begin
  FConfigSaveTimer.Enabled := False;
  SaveCurrentConfig;
  FGrid.OnFilterState := nil;
  FGrid.OnFilterClick := nil;
  FGrid.OnSortState := nil;
  FGrid.OnLayoutChanged := nil;
  ClearColumnFilters;
  FColumnFilters.Free;
  FSortFields.Free;
  FGroupValues.Free;
  FGroupFields.Free;
  FCollapsedGroups.Free;
  FGroupPaths.Free;
  for I := Low(FHiddenColumns) to High(FHiddenColumns) do
  begin
    FHiddenColumns[I].Free;
    FViews[I].Free;
  end;
  inherited Destroy;
end;

function TMainForm.SelectedDataSet: TClientDataSet;
begin
  Result := nil;
  if FSelector.ItemIndex >= 0 then
    Result := FDemo.DataSets[FSelector.ItemIndex];
end;

function TMainForm.ViewSection(Index, ViewID: Integer): string;
begin
  Result := 'View_' + DataSetName(Index) + '_' + IntToStr(ViewID);
end;

function TMainForm.CurrentSection: string;
begin
  Result := ViewSection(FActiveDataSetIndex, FActiveViewID);
end;

procedure TMainForm.LoadViewList(Index: Integer);
var
  Ini: TMemIniFile;
  Section, Name: string;
  I, Count, ID, MaxID: Integer;
begin
  FViews[Index].Clear;
  Ini := TMemIniFile.Create(FSettingsPath);
  try
    if Index = 0 then
    begin
      FInitialDataSetIndex := Ini.ReadInteger('Views', 'InitialDataSet', 0);
      if (FInitialDataSetIndex < 0) or (FInitialDataSetIndex > 3) then
        FInitialDataSetIndex := 0;
    end;
    Section := 'Views_' + DataSetName(Index);
    Count := Ini.ReadInteger(Section, 'Count', 0);
    if Count > 100 then
      Count := 100;
    MaxID := 0;
    for I := 1 to Count do
    begin
      ID := Ini.ReadInteger(Section, 'ID' + IntToStr(I), 0);
      Name := HexDecode(Ini.ReadString(Section, 'Name' + IntToStr(I), ''));
      if (ID > 0) and (Name <> '') and
        (FViews[Index].IndexOf(Name) < 0) then
      begin
        FViews[Index].AddObject(Name, TObject(ID));
        if ID > MaxID then
          MaxID := ID;
      end;
    end;
    if FViews[Index].Count = 0 then
    begin
      FViews[Index].AddObject('Todas', TObject(1));
      MaxID := 1;
    end;
    FInitialViewIDs[Index] := Ini.ReadInteger(Section, 'InitialID',
      Integer(FViews[Index].Objects[0]));
    FNextViewIDs[Index] := Ini.ReadInteger(Section, 'NextID', MaxID + 1);
    if FNextViewIDs[Index] <= MaxID then
      FNextViewIDs[Index] := MaxID + 1;
  finally
    Ini.Free;
  end;
end;

procedure TMainForm.SaveViewList(Index: Integer);
var
  Ini: TMemIniFile;
  Section, Key: string;
  I: Integer;
begin
  Ini := TMemIniFile.Create(FSettingsPath);
  try
    Ini.WriteInteger('Views', 'InitialDataSet', FInitialDataSetIndex);
    Section := 'Views_' + DataSetName(Index);
    Ini.EraseSection(Section);
    Ini.WriteInteger(Section, 'Count', FViews[Index].Count);
    Ini.WriteInteger(Section, 'InitialID', FInitialViewIDs[Index]);
    Ini.WriteInteger(Section, 'NextID', FNextViewIDs[Index]);
    for I := 0 to FViews[Index].Count - 1 do
    begin
      Key := IntToStr(I + 1);
      Ini.WriteInteger(Section, 'ID' + Key,
        Integer(FViews[Index].Objects[I]));
      Ini.WriteString(Section, 'Name' + Key,
        HexEncode(FViews[Index][I]));
    end;
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;

procedure TMainForm.RefreshViewSelector;
var
  I: Integer;
begin
  FViewSelector.OnChange := nil;
  try
    FViewSelector.Items.Clear;
    if FActiveDataSetIndex < 0 then
      Exit;
    for I := 0 to FViews[FActiveDataSetIndex].Count - 1 do
    begin
      FViewSelector.Items.Add(FViews[FActiveDataSetIndex][I]);
      if Integer(FViews[FActiveDataSetIndex].Objects[I]) = FActiveViewID then
        FViewSelector.ItemIndex := I;
    end;
  finally
    FViewSelector.OnChange := SelectView;
  end;
end;

procedure TMainForm.CopyViewConfig(Index, SourceID, TargetID: Integer);
var
  Ini: TMemIniFile;
  Values: TStringList;
  I, P: Integer;
begin
  Ini := TMemIniFile.Create(FSettingsPath);
  Values := TStringList.Create;
  try
    Ini.ReadSectionValues(ViewSection(Index, SourceID), Values);
    for I := 0 to Values.Count - 1 do
    begin
      P := Pos('=', Values[I]);
      if P > 0 then
        Ini.WriteString(ViewSection(Index, TargetID),
          Copy(Values[I], 1, P - 1), Copy(Values[I], P + 1, MaxInt));
    end;
    Ini.UpdateFile;
  finally
    Values.Free;
    Ini.Free;
  end;
end;

function TMainForm.ChooseViewType(var ViewType: Integer): Boolean;
var
  Form: TForm;
  Choice: TComboBox;
  OKButton, CancelButton: TButton;
begin
  Form := TForm.CreateNew(Self);
  try
    Form.Caption := 'Tipo de vista';
    Form.Position := poMainFormCenter;
    Form.BorderStyle := bsDialog;
    Form.ClientWidth := 270;
    Form.ClientHeight := 105;
    Choice := TComboBox.Create(Form);
    Choice.Parent := Form;
    Choice.SetBounds(16, 16, 238, 24);
    Choice.Style := csDropDownList;
    Choice.Items.Add('Tabla');
    Choice.Items.Add('Lista');
    Choice.Items.Add('Tarjetas');
    Choice.Items.Add('Kanban');
    Choice.Items.Add('Calendario');
    Choice.ItemIndex := 0;
    OKButton := TButton.Create(Form);
    OKButton.Parent := Form;
    OKButton.SetBounds(63, 61, 90, 26);
    OKButton.Caption := 'Aceptar';
    OKButton.ModalResult := mrOK;
    CancelButton := TButton.Create(Form);
    CancelButton.Parent := Form;
    CancelButton.SetBounds(164, 61, 90, 26);
    CancelButton.Caption := 'Cancelar';
    CancelButton.ModalResult := mrCancel;
    Result := Form.ShowModal = mrOK;
    if Result then
      ViewType := Choice.ItemIndex;
  finally
    Form.Free;
  end;
end;

procedure TMainForm.ShowViewType;
begin
  FGrid.Visible := (FViewType = 0) and (FGroupFields.Count = 0);
  FGroupedGrid.Visible := (FViewType = 0) and
    (FGroupFields.Count > 0);
  FDisplay.Visible := FViewType in [1, 2];
  FBoard.Visible := FViewType = 3;
  FCalendar.Visible := FViewType = 4;
  case FViewType of
    0: if FGroupFields.Count = 0 then
         FGrid.BringToFront
       else
         FGroupedGrid.BringToFront;
    1, 2: FDisplay.BringToFront;
    3: FBoard.BringToFront;
    4: FCalendar.BringToFront;
  end;
  FTitleButton.Visible := FViewType in [1, 2, 3, 4];
  FGroupButton.Visible := FViewType in [0, 3, 4];
  if FViewType = 0 then
    FGroupButton.Caption := 'Agrupar...'
  else
    FGroupButton.Caption := 'Campo...';
  FPrevMonthButton.Visible := FViewType = 4;
  FNextMonthButton.Visible := FViewType = 4;
  FMonthLabel.Visible := FViewType = 4;
  FColumnsButton.Enabled := True;
  if FViewType = 1 then
    FDisplay.ItemHeight := 34
  else
    FDisplay.ItemHeight := 70;
  RefreshDisplay;
  RefreshBoard;
  RefreshCalendar;
  RefreshGroupedGrid;
  if FDisplay.Visible then
    FDisplay.Invalidate;
end;

procedure TMainForm.TitleClick(Sender: TObject);
var
  Name: string;
  C: TClientDataSet;
begin
  C := SelectedDataSet;
  Name := FTitleField;
  if not InputQuery('Campo de titulo', 'Nombre del campo:', Name) then
    Exit;
  Name := Trim(Name);
  if (C = nil) or (C.FindField(Name) = nil) then
  begin
    MessageDlg('El campo no existe en este conjunto.',
      mtWarning, [mbOK], 0);
    Exit;
  end;
  FTitleField := C.FindField(Name).FieldName;
  MarkConfigChanged;
  RefreshDisplay;
  RefreshBoard;
  RefreshCalendar;
  RefreshGroupedGrid;
end;

procedure TMainForm.UserChanged(Sender: TObject);
begin
  CurrentFilterUser := FCurrentUser.Text;
  ApplySearch;
end;

procedure TMainForm.RefreshUserSelector;
var
  Users: TClientDataSet;
  Bookmark: TBookmark;
  Name: string;
  Index: Integer;
  WasFiltered: Boolean;
begin
  Users := FDemo.DataSets[0];
  Name := FCurrentUser.Text;
  FCurrentUser.OnChange := nil;
  try
    FCurrentUser.Items.Clear;
    WasFiltered := Users.Filtered;
    Users.DisableControls;
    try
      if not Users.IsEmpty then
        Bookmark := Users.GetBookmark
      else
        Bookmark := nil;
      if WasFiltered then
        Users.Filtered := False;
      Users.First;
      while not Users.Eof do
      begin
        FCurrentUser.Items.Add(
          Users.FieldByName('Nombre').AsString);
        Users.Next;
      end;
      if WasFiltered then
        Users.Filtered := True;
      if Bookmark <> nil then
      begin
        try
          Users.GotoBookmark(Bookmark);
        except
        end;
        Users.FreeBookmark(Bookmark);
      end;
    finally
      Users.EnableControls;
    end;
    Index := FCurrentUser.Items.IndexOf(Name);
    if Index < 0 then
      Index := 0;
    FCurrentUser.ItemIndex := Index;
    CurrentFilterUser := FCurrentUser.Text;
  finally
    FCurrentUser.OnChange := UserChanged;
  end;
end;

procedure TMainForm.GroupClick(Sender: TObject);
var
  Name: string;
  Field: TField;
  Chooser: TGroupChooserForm;
begin
  if FViewType = 0 then
  begin
    Chooser := TGroupChooserForm.CreateForGrid(Self, FGrid,
      FGroupFields);
    try
      if Chooser.ShowModal = mrOK then
      begin
        FGroupFields.Assign(Chooser.Fields);
        FCollapsedGroups.Clear;
        MarkConfigChanged;
        ShowViewType;
      end;
    finally
      Chooser.Free;
    end;
    Exit;
  end;
  if FViewType = 3 then
    Name := FGroupField
  else
    Name := FDateField;
  if not InputQuery('Campo de la vista', 'Nombre del campo:', Name) then
    Exit;
  Field := SelectedDataSet.FindField(Trim(Name));
  if (Field = nil) or
    ((FViewType = 3) and not (Field.DataType in
      [ftBoolean, ftString, ftSmallint, ftInteger, ftFloat,
      ftCurrency, ftBCD])) or
    ((FViewType = 4) and not (Field.DataType in
      [ftDate, ftDateTime])) then
  begin
    MessageDlg('El campo no es valido para esta vista.',
      mtWarning, [mbOK], 0);
    Exit;
  end;
  if FViewType = 3 then
  begin
    if FGroupField <> Field.FieldName then
      FGroupValues.Clear;
    FGroupField := Field.FieldName;
  end
  else
    FDateField := Field.FieldName;
  MarkConfigChanged;
  RefreshBoard;
  RefreshCalendar;
end;

procedure TMainForm.PrevMonthClick(Sender: TObject);
var
  Y, M, D: Word;
begin
  DecodeDate(FCalendarMonth, Y, M, D);
  if M = 1 then
  begin
    Dec(Y);
    M := 12;
  end
  else
    Dec(M);
  FCalendarMonth := EncodeDate(Y, M, 1);
  RefreshCalendar;
end;

procedure TMainForm.NextMonthClick(Sender: TObject);
var
  Y, M, D: Word;
begin
  DecodeDate(FCalendarMonth, Y, M, D);
  if M = 12 then
  begin
    Inc(Y);
    M := 1;
  end
  else
    Inc(M);
  FCalendarMonth := EncodeDate(Y, M, 1);
  RefreshCalendar;
end;

procedure TMainForm.FiltersClick(Sender: TObject);
var
  Name: string;
  Column: TColumn;
begin
  Name := FTitleField;
  if not InputQuery('Filtro', 'Campo visible:', Name) then
    Exit;
  Column := FindGridColumn(Trim(Name));
  if (Column = nil) or not Column.Visible then
  begin
    MessageDlg('El campo no es visible.', mtWarning, [mbOK], 0);
    Exit;
  end;
  GridFilterClick(Column);
end;

procedure TMainForm.SortClick(Sender: TObject);
var
  TextValue, Part, Name: string;
  Parts, NewSort: TStringList;
  I, Direction: Integer;
  Column: TColumn;
begin
  TextValue := '';
  for I := 0 to FSortFields.Count - 1 do
  begin
    if I > 0 then
      TextValue := TextValue + ';';
    if Integer(FSortFields.Objects[I]) = 2 then
      TextValue := TextValue + '-'
    else
      TextValue := TextValue + '+';
    TextValue := TextValue + FSortFields[I];
  end;
  if not InputQuery('Ordenar',
    'Criterios +Campo o -Campo separados por ; (vacio = sin orden):',
    TextValue) then
    Exit;
  Parts := TStringList.Create;
  NewSort := TStringList.Create;
  try
    ExtractStrings([';'], [' '], PChar(TextValue), Parts);
    for I := 0 to Parts.Count - 1 do
    begin
      Part := Trim(Parts[I]);
      if Part = '' then
        Continue;
      Direction := 1;
      if Part[1] = '-' then
        Direction := 2;
      if Part[1] in ['+', '-'] then
        Name := Copy(Part, 2, MaxInt)
      else
        Name := Part;
      Column := FindGridColumn(Name);
      if (Column = nil) or not Column.Visible or
        Column.Field.IsBlob or (NewSort.IndexOf(Name) >= 0) then
      begin
        MessageDlg('Criterio de orden no valido: ' + Part,
          mtWarning, [mbOK], 0);
        Exit;
      end;
      NewSort.AddObject(Column.FieldName, TObject(Direction));
    end;
    FSortFields.Assign(NewSort);
    ApplySort;
    MarkConfigChanged;
  finally
    NewSort.Free;
    Parts.Free;
  end;
end;

procedure TMainForm.BoardSelectCell(Sender: TObject;
  ACol, ARow: Integer; var CanSelect: Boolean);
var
  Grid: TStringGrid;
  RecNo: Integer;
begin
  Grid := TStringGrid(Sender);
  RecNo := Integer(Grid.Objects[ACol, ARow]);
  if RecNo > 0 then
    SelectedDataSet.RecNo := RecNo;
end;

procedure TMainForm.BoardDblClick(Sender: TObject);
var
  Grid: TStringGrid;
begin
  Grid := TStringGrid(Sender);
  if Integer(Grid.Objects[Grid.Col, Grid.Row]) > 0 then
    OpenEditor(False);
end;

procedure TMainForm.BoardDrawCell(Sender: TObject; ACol, ARow: Longint;
  Rect: TRect; State: TGridDrawState);
var
  TextRect: TRect;
  CellText: string;
begin
  CellText := FBoard.Cells[ACol, ARow];
  if (ARow > 0) and not FFilterCheck.Checked and
    (FSearchText <> '') and
    (Pos(FSearchText, AnsiUpperCase(CellText)) > 0) then
    FBoard.Canvas.Brush.Color := clYellow
  else
    FBoard.Canvas.Brush.Color := clWindow;
  FBoard.Canvas.FillRect(Rect);
  TextRect := Rect;
  Inc(TextRect.Left, 5);
  Inc(TextRect.Top, 4);
  Dec(TextRect.Right, 4);
  if ARow = 0 then
    FBoard.Canvas.Font.Style := [fsBold]
  else
    FBoard.Canvas.Font.Style := [];
  DrawText(FBoard.Canvas.Handle, PChar(CellText), Length(CellText),
    TextRect, DT_LEFT or DT_WORDBREAK or DT_NOPREFIX);
end;

procedure TMainForm.CalendarDrawCell(Sender: TObject;
  ACol, ARow: Longint; Rect: TRect; State: TGridDrawState);
var
  CellText: string;
begin
  CellText := FCalendar.Cells[ACol, ARow];
  if (Integer(FCalendar.Objects[ACol, ARow]) > 0) and
    not FFilterCheck.Checked and (FSearchText <> '') and
    (Pos(FSearchText, AnsiUpperCase(CellText)) > 0) then
    FCalendar.Canvas.Brush.Color := clYellow
  else
    FCalendar.Canvas.Brush.Color := clWindow;
  FCalendar.Canvas.FillRect(Rect);
  FCalendar.Canvas.TextOut(Rect.Left + 5, Rect.Top + 4,
    CellText);
end;

procedure TMainForm.BoardMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Grid: TStringGrid;
  Col, Row: Integer;
begin
  FDragRecNo := 0;
  if Button <> mbLeft then
    Exit;
  Grid := TStringGrid(Sender);
  Grid.MouseToCell(X, Y, Col, Row);
  if (Col < 0) or (Row < 0) then
    Exit;
  FDragRecNo := Integer(Grid.Objects[Col, Row]);
  if FDragRecNo > 0 then
    Grid.BeginDrag(False, 5);
end;

procedure TMainForm.BoardDragOver(Sender, Source: TObject;
  X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  Col, Row: Integer;
begin
  Accept := (Sender = Source) and (FDragRecNo > 0);
  if not Accept then
    Exit;
  TStringGrid(Sender).MouseToCell(X, Y, Col, Row);
  if Sender = FBoard then
    Accept := (Col >= 0) and (Col < FGroupValues.Count)
  else
    Accept := (Col >= 0) and (Col < 7) and (Row >= 0) and
      (Row < FCalendar.RowCount) and
      (FCalendarDates[Row * 7 + Col] > 0);
end;

procedure TMainForm.BoardDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  Col, Row: Integer;
begin
  TStringGrid(Sender).MouseToCell(X, Y, Col, Row);
  if Sender = FBoard then
  begin
    if (Col >= 0) and (Col < FGroupValues.Count) then
      MoveRecordToGroup(FDragRecNo, Col);
  end
  else if (Col >= 0) and (Col < 7) and (Row >= 0) and
    (Row < FCalendar.RowCount) and
    (FCalendarDates[Row * 7 + Col] > 0) then
    MoveRecordToDate(FDragRecNo, FCalendarDates[Row * 7 + Col]);
  FDragRecNo := 0;
end;

procedure TMainForm.MoveRecordToGroup(RecNo, GroupIndex: Integer);
var
  C: TClientDataSet;
  Field: TField;
  Value: string;
begin
  if (RecNo <= 0) or (GroupIndex < 0) then
    Exit;
  C := SelectedDataSet;
  C.RecNo := RecNo;
  Field := C.FieldByName(FGroupField);
  Value := FGroupValues[GroupIndex];
  try
    C.Edit;
    if Value = #1 then
      Field.Clear
    else if Field.DataType = ftBoolean then
      Field.AsBoolean := Value = '1'
    else
      Field.AsString := Value;
    C.Post;
    ApplySearch;
  except
    on E: Exception do
    begin
      if C.State = dsEdit then
        C.Cancel;
      MessageDlg('No se pudo mover la tarjeta: ' + E.Message,
        mtError, [mbOK], 0);
      RefreshBoard;
    end;
  end;
end;

procedure TMainForm.MoveRecordToDate(RecNo: Integer;
  TargetDate: TDateTime);
var
  C: TClientDataSet;
begin
  if RecNo <= 0 then
    Exit;
  C := SelectedDataSet;
  C.RecNo := RecNo;
  try
    C.Edit;
    C.FieldByName(FDateField).AsDateTime := TargetDate;
    C.Post;
    ApplySearch;
  except
    on E: Exception do
    begin
      if C.State = dsEdit then
        C.Cancel;
      MessageDlg('No se pudo mover el registro: ' + E.Message,
        mtError, [mbOK], 0);
      RefreshCalendar;
    end;
  end;
end;

procedure TMainForm.RefreshBoard;
var
  C: TClientDataSet;
  Field: TField;
  Bookmark: TBookmark;
  Counts, Positions: array of Integer;
  I, J, Col, MaxCount: Integer;
  Key, LabelText, Details: string;
  WasFiltered, AddedGroup: Boolean;
begin
  if not Assigned(FBoard) or (FViewType <> 3) then
    Exit;
  C := SelectedDataSet;
  if (C = nil) or not C.Active then
    Exit;
  Field := C.FindField(FGroupField);
  if Field = nil then
    Exit;
  Bookmark := nil;
  if not C.IsEmpty then
    Bookmark := C.GetBookmark;
  WasFiltered := C.Filtered;
  AddedGroup := False;
  C.DisableControls;
  try
    if WasFiltered then
      C.Filtered := False;
    C.First;
    while not C.Eof do
    begin
      if Field.IsNull then
        Key := #1
      else if Field.DataType = ftBoolean then
        if Field.AsBoolean then
          Key := '1'
        else
          Key := '0'
      else
        Key := Field.AsString;
      if FGroupValues.IndexOf(Key) < 0 then
      begin
        FGroupValues.Add(Key);
        AddedGroup := True;
      end;
      C.Next;
    end;
    if WasFiltered then
      C.Filtered := True;
    if Bookmark <> nil then
      try
        C.GotoBookmark(Bookmark);
      except
      end;
  finally
    if C.Filtered <> WasFiltered then
      C.Filtered := WasFiltered;
    if Bookmark <> nil then
      C.FreeBookmark(Bookmark);
    C.EnableControls;
  end;
  if AddedGroup then
    MarkConfigChanged;
  SetLength(Counts, FGroupValues.Count);
  SetLength(Positions, FGroupValues.Count);
  MaxCount := 0;
  if not C.IsEmpty then
  begin
    Bookmark := C.GetBookmark;
    C.DisableControls;
    try
      C.First;
      while not C.Eof do
      begin
        if Field.IsNull then
          Key := #1
        else if Field.DataType = ftBoolean then
          if Field.AsBoolean then
            Key := '1'
          else
            Key := '0'
        else
          Key := Field.AsString;
        Col := FGroupValues.IndexOf(Key);
        if Col >= 0 then
        begin
          Inc(Counts[Col]);
          if Counts[Col] > MaxCount then
            MaxCount := Counts[Col];
        end;
        C.Next;
      end;
      C.GotoBookmark(Bookmark);
      C.FreeBookmark(Bookmark);
    finally
      C.EnableControls;
    end;
  end;
  Col := FGroupValues.Count;
  if Col < 1 then
    Col := 1;
  FBoard.ColCount := Col;
  FBoard.RowCount := MaxCount + 1;
  if FBoard.RowCount < 2 then
    FBoard.RowCount := 2;
  for I := 0 to FBoard.ColCount - 1 do
    for J := 0 to FBoard.RowCount - 1 do
    begin
      FBoard.Cells[I, J] := '';
      FBoard.Objects[I, J] := nil;
    end;
  if FGroupValues.Count = 0 then
    FBoard.Cells[0, 0] := 'Sin registros';
  for I := 0 to FGroupValues.Count - 1 do
  begin
    Key := FGroupValues[I];
    if Key = #1 then
      LabelText := 'Sin valor'
    else if Field.DataType = ftBoolean then
      if Key = '1' then
        LabelText := 'Verdadero'
      else
        LabelText := 'Falso'
    else
      LabelText := Key;
    FBoard.Cells[I, 0] := LabelText + ' (' + IntToStr(Counts[I]) + ')';
  end;
  if C.IsEmpty then
    Exit;
  Bookmark := C.GetBookmark;
  C.DisableControls;
  try
    C.First;
    while not C.Eof do
    begin
      if Field.IsNull then
        Key := #1
      else if Field.DataType = ftBoolean then
        if Field.AsBoolean then
          Key := '1'
        else
          Key := '0'
      else
        Key := Field.AsString;
      Col := FGroupValues.IndexOf(Key);
      if Col >= 0 then
      begin
        Inc(Positions[Col]);
        Details := '';
        for J := 0 to FGrid.Columns.Count - 1 do
          if (FGrid.Columns[J].Field <> nil) and
            FGrid.Columns[J].Visible and
            (FGrid.Columns[J].FieldName <> FTitleField) then
          begin
            if Details <> '' then
              Details := Details + ' | ';
            Details := Details +
              FGrid.Columns[J].Field.DisplayLabel + ': ' +
              FGrid.Columns[J].Field.DisplayText;
          end;
        FBoard.Cells[Col, Positions[Col]] :=
          C.FieldByName(FTitleField).DisplayText + #13#10 + Details;
        FBoard.Objects[Col, Positions[Col]] := TObject(C.RecNo);
      end;
      C.Next;
    end;
    C.GotoBookmark(Bookmark);
    C.FreeBookmark(Bookmark);
  finally
    C.EnableControls;
  end;
end;

procedure TMainForm.RefreshCalendar;
var
  C: TClientDataSet;
  Field: TField;
  Bookmark: TBookmark;
  Counts, Positions: array[0..41] of Integer;
  WeekRows, WeekSizes: array[0..5] of Integer;
  Y, M, D: Word;
  MonthStart, NextMonth, ItemDate: TDateTime;
  Offset, Days, I, J, Week, Col, DayIndex, Row, RowCount,
    NullCount, NullRow, NullPosition: Integer;
begin
  if not Assigned(FCalendar) or (FViewType <> 4) then
    Exit;
  C := SelectedDataSet;
  if (C = nil) or not C.Active then
    Exit;
  Field := C.FindField(FDateField);
  if Field = nil then
    Exit;
  DecodeDate(FCalendarMonth, Y, M, D);
  MonthStart := EncodeDate(Y, M, 1);
  FMonthLabel.Caption := FormatDateTime('mmm yyyy', MonthStart);
  if M = 12 then
    NextMonth := EncodeDate(Y + 1, 1, 1)
  else
    NextMonth := EncodeDate(Y, M + 1, 1);
  Days := Trunc(NextMonth - MonthStart);
  Offset := (DayOfWeek(MonthStart) + 5) mod 7;
  for I := 0 to 41 do
  begin
    Counts[I] := 0;
    Positions[I] := 0;
  end;
  for I := 0 to 5 do
    WeekSizes[I] := 0;
  NullCount := 0;
  NullPosition := 0;
  if not C.IsEmpty then
  begin
    Bookmark := C.GetBookmark;
    C.DisableControls;
    try
      C.First;
      while not C.Eof do
      begin
        if Field.IsNull then
          Inc(NullCount)
        else
        begin
          ItemDate := Trunc(Field.AsDateTime);
          if (ItemDate >= MonthStart) and (ItemDate < NextMonth) then
          begin
            DayIndex := Offset + Trunc(ItemDate - MonthStart);
            Inc(Counts[DayIndex]);
          end;
        end;
        C.Next;
      end;
      C.GotoBookmark(Bookmark);
      C.FreeBookmark(Bookmark);
    finally
      C.EnableControls;
    end;
  end;
  for I := 0 to 41 do
  begin
    Week := I div 7;
    if Counts[I] > WeekSizes[Week] then
      WeekSizes[Week] := Counts[I];
  end;
  RowCount := 1;
  for I := 0 to 5 do
  begin
    WeekRows[I] := RowCount;
    Inc(RowCount, 1 + WeekSizes[I]);
  end;
  NullRow := RowCount;
  Inc(RowCount, 1 + NullCount);
  FCalendar.RowCount := RowCount;
  SetLength(FCalendarDates, RowCount * 7);
  for I := 0 to RowCount * 7 - 1 do
    FCalendarDates[I] := 0;
  for I := 0 to 6 do
    for J := 0 to RowCount - 1 do
    begin
      FCalendar.Cells[I, J] := '';
      FCalendar.Objects[I, J] := nil;
    end;
  FCalendar.Cells[0, 0] :=
    FormatDateTime('mmmm yyyy', MonthStart) + '  Lun';
  FCalendar.Cells[1, 0] := 'Mar';
  FCalendar.Cells[2, 0] := 'Mie';
  FCalendar.Cells[3, 0] := 'Jue';
  FCalendar.Cells[4, 0] := 'Vie';
  FCalendar.Cells[5, 0] := 'Sab';
  FCalendar.Cells[6, 0] := 'Dom';
  for I := 1 to Days do
  begin
    DayIndex := Offset + I - 1;
    Week := DayIndex div 7;
    Col := DayIndex mod 7;
    FCalendar.Cells[Col, WeekRows[Week]] := IntToStr(I);
    for J := WeekRows[Week] to WeekRows[Week] + WeekSizes[Week] do
      FCalendarDates[J * 7 + Col] := MonthStart + I - 1;
  end;
  FCalendar.Cells[0, NullRow] := 'Sin fecha';
  if C.IsEmpty then
    Exit;
  Bookmark := C.GetBookmark;
  C.DisableControls;
  try
    C.First;
    while not C.Eof do
    begin
      Row := -1;
      Col := 0;
      if Field.IsNull then
      begin
        Inc(NullPosition);
        Row := NullRow + NullPosition;
      end
      else
      begin
        ItemDate := Trunc(Field.AsDateTime);
        if (ItemDate >= MonthStart) and (ItemDate < NextMonth) then
        begin
          DayIndex := Offset + Trunc(ItemDate - MonthStart);
          Week := DayIndex div 7;
          Col := DayIndex mod 7;
          Inc(Positions[DayIndex]);
          Row := WeekRows[Week] + Positions[DayIndex];
        end;
      end;
      if Row >= 0 then
      begin
        FCalendar.Cells[Col, Row] :=
          C.FieldByName(FTitleField).DisplayText;
        FCalendar.Objects[Col, Row] := TObject(C.RecNo);
      end;
      C.Next;
    end;
    C.GotoBookmark(Bookmark);
    C.FreeBookmark(Bookmark);
  finally
    C.EnableControls;
  end;
end;

procedure TMainForm.GroupedSelectCell(Sender: TObject;
  ACol, ARow: Integer; var CanSelect: Boolean);
var
  RowID: Integer;
begin
  RowID := Integer(FGroupedGrid.Objects[0, ARow]);
  FGroupHeaderSelected := RowID < 0;
  if RowID > 0 then
    SelectedDataSet.RecNo := RowID;
  UpdateButtons;
end;

procedure TMainForm.GroupedDblClick(Sender: TObject);
var
  RowID, Index: Integer;
  Path: string;
begin
  RowID := Integer(FGroupedGrid.Objects[0, FGroupedGrid.Row]);
  if RowID > 0 then
  begin
    SelectedDataSet.RecNo := RowID;
    OpenEditor(False);
  end
  else if RowID < 0 then
  begin
    Index := -RowID - 1;
    if (Index < 0) or (Index >= FGroupPaths.Count) then
      Exit;
    Path := FGroupPaths[Index];
    Index := FCollapsedGroups.IndexOf(Path);
    if Index < 0 then
      FCollapsedGroups.Add(Path)
    else
      FCollapsedGroups.Delete(Index);
    RefreshGroupedGrid;
  end;
end;

procedure TMainForm.GroupedDrawCell(Sender: TObject;
  ACol, ARow: Longint; Rect: TRect; State: TGridDrawState);
var
  RowID: Integer;
  CellText: string;
begin
  RowID := 0;
  if ARow > 0 then
    RowID := Integer(FGroupedGrid.Objects[0, ARow]);
  CellText := FGroupedGrid.Cells[ACol, ARow];
  if (RowID > 0) and not FFilterCheck.Checked and
    (FSearchText <> '') and
    (Pos(FSearchText, AnsiUpperCase(CellText)) > 0) then
    FGroupedGrid.Canvas.Brush.Color := clYellow
  else if ARow = 0 then
    FGroupedGrid.Canvas.Brush.Color := clBtnFace
  else if RowID < 0 then
    FGroupedGrid.Canvas.Brush.Color := $00E8F3EA
  else
    FGroupedGrid.Canvas.Brush.Color := clWindow;
  FGroupedGrid.Canvas.FillRect(Rect);
  if (ARow = 0) or (RowID < 0) then
    FGroupedGrid.Canvas.Font.Style := [fsBold]
  else
    FGroupedGrid.Canvas.Font.Style := [];
  FGroupedGrid.Canvas.TextOut(Rect.Left + 5, Rect.Top + 4,
    CellText);
end;

procedure TMainForm.RefreshGroupedGrid;
var
  C: TClientDataSet;
  SortedRows, Counts, DisplayRows, LastPrefixes: TStringList;
  Bookmark: TBookmark;
  I, J, K, RecNo, Col, Row, PathIndex: Integer;
  Key, Path, Segment, TextValue, LabelText: string;
  ParentCollapsed: Boolean;
  Field: TField;
begin
  if not Assigned(FGroupedGrid) or (FViewType <> 0) or
    (FGroupFields.Count = 0) then
    Exit;
  C := SelectedDataSet;
  if (C = nil) or not C.Active then
    Exit;
  SortedRows := TStringList.Create;
  Counts := TStringList.Create;
  DisplayRows := TStringList.Create;
  LastPrefixes := TStringList.Create;
  try
    SortedRows.Sorted := True;
    FGroupPaths.Clear;
    for I := 0 to FGroupFields.Count - 1 do
      LastPrefixes.Add('');
    if not C.IsEmpty then
    begin
      Bookmark := C.GetBookmark;
      C.DisableControls;
      try
        C.First;
        while not C.Eof do
        begin
          Path := '';
          for I := 0 to FGroupFields.Count - 1 do
          begin
            Field := C.FieldByName(FGroupFields[I]);
            Segment := GroupSegment(Field);
            Path := Path + Segment + '.';
            Counts.Values[Path] := IntToStr(
              StrToIntDef(Counts.Values[Path], 0) + 1);
          end;
          Key := Path + '|' + Format('%.6d', [C.RecNo]);
          SortedRows.AddObject(Key, TObject(C.RecNo));
          C.Next;
        end;
        C.GotoBookmark(Bookmark);
        C.FreeBookmark(Bookmark);
      finally
        C.EnableControls;
      end;
      Bookmark := C.GetBookmark;
      C.DisableControls;
      try
        for I := 0 to SortedRows.Count - 1 do
        begin
          RecNo := Integer(SortedRows.Objects[I]);
          C.RecNo := RecNo;
          Path := '';
          ParentCollapsed := False;
          for J := 0 to FGroupFields.Count - 1 do
          begin
            Field := C.FieldByName(FGroupFields[J]);
            Segment := GroupSegment(Field);
            if Segment = '00' then
            begin
              TextValue := 'Sin valor';
            end
            else
            begin
              TextValue := Field.DisplayText;
            end;
            Path := Path + Segment + '.';
            if LastPrefixes[J] <> Path then
            begin
              LastPrefixes[J] := Path;
              for K := J + 1 to LastPrefixes.Count - 1 do
                LastPrefixes[K] := '';
              if not ParentCollapsed then
              begin
                PathIndex := FGroupPaths.Add(Path);
                LabelText := StringOfChar(' ', J * 2) +
                  Field.DisplayLabel + ': ' + TextValue + ' (' +
                  Counts.Values[Path] + ')';
                DisplayRows.AddObject(LabelText,
                  TObject(-PathIndex - 1));
              end;
            end;
            if FCollapsedGroups.IndexOf(Path) >= 0 then
              ParentCollapsed := True;
          end;
          if not ParentCollapsed then
            DisplayRows.AddObject('', TObject(RecNo));
        end;
        C.GotoBookmark(Bookmark);
        C.FreeBookmark(Bookmark);
      finally
        C.EnableControls;
      end;
    end;
    Col := 0;
    for I := 0 to FGrid.Columns.Count - 1 do
      if (FGrid.Columns[I].Field <> nil) and
        FGrid.Columns[I].Visible then
        Inc(Col);
    if Col < 1 then
      Col := 1;
    FGroupedGrid.ColCount := Col;
    FGroupedGrid.RowCount := DisplayRows.Count + 1;
    if FGroupedGrid.RowCount < 2 then
      FGroupedGrid.RowCount := 2;
    for I := 0 to FGroupedGrid.ColCount - 1 do
      for J := 0 to FGroupedGrid.RowCount - 1 do
      begin
        FGroupedGrid.Cells[I, J] := '';
        FGroupedGrid.Objects[I, J] := nil;
      end;
    Col := 0;
    for I := 0 to FGrid.Columns.Count - 1 do
      if (FGrid.Columns[I].Field <> nil) and
        FGrid.Columns[I].Visible then
      begin
        FGroupedGrid.Cells[Col, 0] :=
          FGrid.Columns[I].Field.DisplayLabel;
        Inc(Col);
      end;
    if not C.IsEmpty then
    begin
      Bookmark := C.GetBookmark;
      C.DisableControls;
      try
        for I := 0 to DisplayRows.Count - 1 do
        begin
          Row := I + 1;
          RecNo := Integer(DisplayRows.Objects[I]);
          FGroupedGrid.Objects[0, Row] := TObject(RecNo);
          if RecNo < 0 then
            FGroupedGrid.Cells[0, Row] := DisplayRows[I]
          else
          begin
            C.RecNo := RecNo;
            Col := 0;
            for J := 0 to FGrid.Columns.Count - 1 do
              if (FGrid.Columns[J].Field <> nil) and
                FGrid.Columns[J].Visible then
              begin
                FGroupedGrid.Cells[Col, Row] :=
                  FGrid.Columns[J].Field.DisplayText;
                Inc(Col);
              end;
          end;
        end;
        C.GotoBookmark(Bookmark);
        C.FreeBookmark(Bookmark);
      finally
        C.EnableControls;
      end;
    end;
    FGroupHeaderSelected := False;
  finally
    LastPrefixes.Free;
    DisplayRows.Free;
    Counts.Free;
    SortedRows.Free;
  end;
end;

procedure TMainForm.DisplayClick(Sender: TObject);
var
  C: TClientDataSet;
begin
  C := SelectedDataSet;
  if (C <> nil) and (FDisplay.ItemIndex >= 0) then
    C.RecNo := Integer(FDisplay.Items.Objects[FDisplay.ItemIndex]);
end;

procedure TMainForm.DisplayDblClick(Sender: TObject);
begin
  DisplayClick(Sender);
  OpenEditor(False);
end;

procedure TMainForm.DisplayDrawItem(Control: TWinControl; Index: Integer;
  Rect: TRect; State: TOwnerDrawState);
var
  S, TitleText, DetailText: string;
  P: Integer;
begin
  S := FDisplay.Items[Index];
  if not FFilterCheck.Checked and (FSearchText <> '') and
    (Pos(FSearchText, AnsiUpperCase(S)) > 0) then
  begin
    FDisplay.Canvas.Brush.Color := clYellow;
    FDisplay.Canvas.Font.Color := clWindowText;
  end
  else if odSelected in State then
  begin
    FDisplay.Canvas.Brush.Color := clHighlight;
    FDisplay.Canvas.Font.Color := clHighlightText;
  end
  else
  begin
    FDisplay.Canvas.Brush.Color := clWindow;
    FDisplay.Canvas.Font.Color := clWindowText;
  end;
  FDisplay.Canvas.FillRect(Rect);
  P := Pos(#9, S);
  if P > 0 then
  begin
    TitleText := Copy(S, 1, P - 1);
    DetailText := Copy(S, P + 1, MaxInt);
  end
  else
  begin
    TitleText := S;
    DetailText := '';
  end;
  FDisplay.Canvas.Font.Style := [fsBold];
  FDisplay.Canvas.TextOut(Rect.Left + 8, Rect.Top + 5, TitleText);
  FDisplay.Canvas.Font.Style := [];
  FDisplay.Canvas.TextOut(Rect.Left + 8, Rect.Top + 22, DetailText);
end;

procedure TMainForm.RefreshDisplay;
var
  C: TClientDataSet;
  Bookmark: TBookmark;
  I, SelectedRecNo: Integer;
  S, Details: string;
begin
  if not Assigned(FDisplay) or (FViewType = 0) then
    Exit;
  C := SelectedDataSet;
  if (C = nil) or not C.Active then
    Exit;
  SelectedRecNo := C.RecNo;
  FDisplay.Items.BeginUpdate;
  try
    FDisplay.Items.Clear;
    if C.IsEmpty then
      Exit;
    Bookmark := C.GetBookmark;
    C.DisableControls;
    try
      C.First;
      while not C.Eof do
      begin
        S := C.FieldByName(FTitleField).DisplayText;
        Details := '';
        for I := 0 to FGrid.Columns.Count - 1 do
          if (FGrid.Columns[I].Field <> nil) and
            FGrid.Columns[I].Visible and
            (FGrid.Columns[I].FieldName <> FTitleField) then
          begin
            if Details <> '' then
              Details := Details + '  |  ';
            Details := Details + FGrid.Columns[I].Field.DisplayLabel +
              ': ' + FGrid.Columns[I].Field.DisplayText;
          end;
        FDisplay.Items.AddObject(S + #9 + Details, TObject(C.RecNo));
        C.Next;
      end;
      try
        C.GotoBookmark(Bookmark);
      except
      end;
      C.FreeBookmark(Bookmark);
    finally
      C.EnableControls;
    end;
    for I := 0 to FDisplay.Items.Count - 1 do
      if Integer(FDisplay.Items.Objects[I]) = SelectedRecNo then
      begin
        FDisplay.ItemIndex := I;
        Break;
      end;
  finally
    FDisplay.Items.EndUpdate;
  end;
end;

procedure TMainForm.SelectDataSet(Sender: TObject);
var
  I, ViewID: Integer;
begin
  FConfigSaveTimer.Enabled := False;
  SaveCurrentConfig;
  FActiveDataSetIndex := FSelector.ItemIndex;
  ViewID := FInitialViewIDs[FActiveDataSetIndex];
  for I := 0 to FViews[FActiveDataSetIndex].Count - 1 do
    if Integer(FViews[FActiveDataSetIndex].Objects[I]) = ViewID then
      Break;
  if I = FViews[FActiveDataSetIndex].Count then
    ViewID := Integer(FViews[FActiveDataSetIndex].Objects[0]);
  ActivateView(ViewID);
end;

procedure TMainForm.ActivateView(ViewID: Integer);
var
  C: TClientDataSet;
begin
  FLoadingConfig := True;
  FGroupHeaderSelected := False;
  try
    if FFilteredDataSet <> nil then
    begin
      FFilteredDataSet.Filtered := False;
      FFilteredDataSet.OnFilterRecord := nil;
      FFilteredDataSet := nil;
    end;
    ClearSort;
    ClearColumnFilters;
    FActiveViewID := ViewID;
    C := SelectedDataSet;
    if C <> nil then
      if C.Active then
        if not C.IsEmpty then
          C.First;
    FGrid.ShowDataSet(C);
    LoadCurrentConfig;
    FCalendarMonth := Date;
    ApplySearch;
    ShowViewType;
    RefreshViewSelector;
    UpdateButtons;
  finally
    FLoadingConfig := False;
  end;
end;

procedure TMainForm.SelectView(Sender: TObject);
var
  C: TClientDataSet;
  Bookmark: TBookmark;
  HadRecord: Boolean;
begin
  if FViewSelector.ItemIndex < 0 then
    Exit;
  FConfigSaveTimer.Enabled := False;
  SaveCurrentConfig;
  C := SelectedDataSet;
  HadRecord := (C <> nil) and not C.IsEmpty;
  if HadRecord then
    Bookmark := C.GetBookmark;
  ActivateView(Integer(FViews[FActiveDataSetIndex].Objects[
    FViewSelector.ItemIndex]));
  if HadRecord then
  begin
    try
      C.GotoBookmark(Bookmark);
    except
    end;
    C.FreeBookmark(Bookmark);
    RefreshDisplay;
    RefreshBoard;
    RefreshCalendar;
    RefreshGroupedGrid;
    UpdateButtons;
  end;
end;

function TMainForm.ViewNameValid(const Name: string;
  IgnoreIndex: Integer): Boolean;
var
  I: Integer;
begin
  Result := Trim(Name) <> '';
  if not Result then
    Exit;
  for I := 0 to FViews[FActiveDataSetIndex].Count - 1 do
    if (I <> IgnoreIndex) and
      (AnsiCompareText(Trim(Name),
      FViews[FActiveDataSetIndex][I]) = 0) then
    begin
      Result := False;
      Exit;
    end;
end;

procedure TMainForm.NewViewClick(Sender: TObject);
var
  Name: string;
  ID, Index, ViewType: Integer;
  Ini: TMemIniFile;
begin
  ViewType := FViewType;
  if Sender <> FDuplicateViewButton then
  begin
    ViewType := 0;
    if not ChooseViewType(ViewType) then
      Exit;
  end;
  if Sender = FDuplicateViewButton then
    Name := FViews[FActiveDataSetIndex][FViewSelector.ItemIndex] + ' copia'
  else
    Name := 'Nueva vista';
  if not InputQuery('Nueva vista', 'Nombre:', Name) then
    Exit;
  Name := Trim(Name);
  if not ViewNameValid(Name, -1) then
  begin
    MessageDlg('El nombre debe ser unico y no estar vacio.',
      mtWarning, [mbOK], 0);
    Exit;
  end;
  FConfigSaveTimer.Enabled := False;
  SaveCurrentConfig;
  ID := FNextViewIDs[FActiveDataSetIndex];
  Inc(FNextViewIDs[FActiveDataSetIndex]);
  CopyViewConfig(FActiveDataSetIndex, FActiveViewID, ID);
  Ini := TMemIniFile.Create(FSettingsPath);
  try
    Ini.WriteInteger(ViewSection(FActiveDataSetIndex, ID),
      'ViewType', ViewType);
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
  Index := FViews[FActiveDataSetIndex].AddObject(Name, TObject(ID));
  SaveViewList(FActiveDataSetIndex);
  ActivateView(Integer(FViews[FActiveDataSetIndex].Objects[Index]));
end;

procedure TMainForm.DuplicateViewClick(Sender: TObject);
begin
  NewViewClick(FDuplicateViewButton);
end;

procedure TMainForm.RenameViewClick(Sender: TObject);
var
  Name: string;
  Index: Integer;
begin
  Index := FViewSelector.ItemIndex;
  if Index < 0 then
    Exit;
  Name := FViews[FActiveDataSetIndex][Index];
  if not InputQuery('Renombrar vista', 'Nombre:', Name) then
    Exit;
  Name := Trim(Name);
  if not ViewNameValid(Name, Index) then
  begin
    MessageDlg('El nombre debe ser unico y no estar vacio.',
      mtWarning, [mbOK], 0);
    Exit;
  end;
  FViews[FActiveDataSetIndex][Index] := Name;
  SaveViewList(FActiveDataSetIndex);
  RefreshViewSelector;
end;

procedure TMainForm.DeleteViewClick(Sender: TObject);
var
  Ini: TMemIniFile;
  Index, ID: Integer;
begin
  Index := FViewSelector.ItemIndex;
  if (Index < 0) or (FViews[FActiveDataSetIndex].Count <= 1) then
    Exit;
  if MessageDlg('Borrar esta vista?', mtConfirmation,
    [mbYes, mbNo], 0) <> mrYes then
    Exit;
  ID := Integer(FViews[FActiveDataSetIndex].Objects[Index]);
  FConfigSaveTimer.Enabled := False;
  FViews[FActiveDataSetIndex].Delete(Index);
  if FInitialViewIDs[FActiveDataSetIndex] = ID then
    FInitialViewIDs[FActiveDataSetIndex] :=
      Integer(FViews[FActiveDataSetIndex].Objects[0]);
  FActiveViewID := -1;
  Ini := TMemIniFile.Create(FSettingsPath);
  try
    Ini.EraseSection(ViewSection(FActiveDataSetIndex, ID));
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
  SaveViewList(FActiveDataSetIndex);
  ActivateView(Integer(FViews[FActiveDataSetIndex].Objects[0]));
end;

procedure TMainForm.InitialViewClick(Sender: TObject);
begin
  if FViewSelector.ItemIndex < 0 then
    Exit;
  FInitialDataSetIndex := FActiveDataSetIndex;
  FInitialViewIDs[FActiveDataSetIndex] := FActiveViewID;
  SaveViewList(FActiveDataSetIndex);
  MessageDlg('Este conjunto y vista se abriran al iniciar.',
    mtInformation, [mbOK], 0);
end;

function TMainForm.FindGridColumn(const FieldName: string): TColumn;
var
  I: Integer;
begin
  Result := nil;
  for I := 0 to FGrid.Columns.Count - 1 do
    if (FGrid.Columns[I].Field <> nil) and
      (AnsiCompareText(FGrid.Columns[I].FieldName, FieldName) = 0) then
    begin
      Result := FGrid.Columns[I];
      Exit;
    end;
end;

procedure TMainForm.MarkConfigChanged;
begin
  if FLoadingConfig or (FActiveDataSetIndex < 0) then
    Exit;
  FConfigSaveTimer.Enabled := False;
  FConfigSaveTimer.Enabled := True;
end;

procedure TMainForm.GridLayoutChanged(Sender: TObject);
begin
  MarkConfigChanged;
end;

procedure TMainForm.GridColumnMoved(Sender: TObject;
  FromIndex, ToIndex: Integer);
begin
  MarkConfigChanged;
end;

procedure TMainForm.ConfigSaveTimerTick(Sender: TObject);
begin
  FConfigSaveTimer.Enabled := False;
  SaveCurrentConfig;
end;

procedure TMainForm.DayTimerTick(Sender: TObject);
begin
  if Trunc(Date) <> FFilterDay then
  begin
    FFilterDay := Trunc(Date);
    ApplySearch;
  end;
end;

procedure TMainForm.SaveCurrentConfig;
var
  Ini: TMemIniFile;
  Section, Key, Suffix: string;
  I, J, Count, WidthValue: Integer;
  OldWidths: array of Integer;
  Column: TColumn;
  Filter: TColumnFilter;
  Condition: TFilterCondition;
begin
  if FLoadingConfig or (FActiveDataSetIndex < 0) or
    (FActiveDataSetIndex >= FSelector.Items.Count) then
    Exit;
  if FGrid.DataSource.DataSet <> FDemo.DataSets[FActiveDataSetIndex] then
    Exit;
  Section := CurrentSection;
  Ini := nil;
  try
    Ini := TMemIniFile.Create(FSettingsPath);
    SetLength(OldWidths, FGrid.Columns.Count);
    for I := 0 to FGrid.Columns.Count - 1 do
      if FGrid.Columns[I].Field <> nil then
        OldWidths[I] := Ini.ReadInteger(Section,
          'Width_' + FGrid.Columns[I].FieldName, 80);
    Ini.EraseSection(Section);
    Ini.WriteInteger(Section, 'Version', 1);
    Ini.WriteInteger(Section, 'ViewType', FViewType);
    Ini.WriteString(Section, 'TitleField', FTitleField);
    Ini.WriteString(Section, 'GroupField', FGroupField);
    Ini.WriteInteger(Section, 'BoardValueCount', FGroupValues.Count);
    for I := 0 to FGroupValues.Count - 1 do
      Ini.WriteString(Section, 'BoardValue' + IntToStr(I + 1),
        HexEncode(FGroupValues[I]));
    Ini.WriteString(Section, 'DateField', FDateField);
    Ini.WriteInteger(Section, 'GroupCount', FGroupFields.Count);
    for I := 0 to FGroupFields.Count - 1 do
      Ini.WriteString(Section, 'GroupField' + IntToStr(I + 1),
        FGroupFields[I]);
    Count := 0;
    for I := 0 to FGrid.Columns.Count - 1 do
    begin
      Column := FGrid.Columns[I];
      if Column.Field = nil then
        Continue;
      Inc(Count);
      Ini.WriteString(Section, 'Column' + IntToStr(Count),
        Column.FieldName);
      WidthValue := Column.Width;
      if WidthValue < 40 then
        WidthValue := OldWidths[I];
      Ini.WriteInteger(Section, 'Width_' + Column.FieldName, WidthValue);
      Ini.WriteBool(Section, 'Visible_' + Column.FieldName, Column.Visible);
    end;
    Ini.WriteInteger(Section, 'ColumnCount', Count);

    Ini.WriteInteger(Section, 'SortCount', FSortFields.Count);
    for I := 0 to FSortFields.Count - 1 do
    begin
      Key := IntToStr(I + 1);
      Ini.WriteString(Section, 'SortField' + Key, FSortFields[I]);
      Ini.WriteInteger(Section, 'SortDirection' + Key,
        Integer(FSortFields.Objects[I]));
    end;

    Ini.WriteInteger(Section, 'FilterCount', FColumnFilters.Count);
    for I := 0 to FColumnFilters.Count - 1 do
    begin
      Filter := TColumnFilter(FColumnFilters.Objects[I]);
      Key := IntToStr(I + 1);
      Ini.WriteString(Section, 'FilterField' + Key, Filter.FieldName);
      Ini.WriteInteger(Section, 'ConditionCount' + Key, Filter.Count);
      for J := 0 to Filter.Count - 1 do
      begin
        Condition := Filter.Conditions[J];
        Suffix := Key + '_' + IntToStr(J + 1);
        Ini.WriteInteger(Section, 'Operator' + Suffix,
          Ord(Condition.Operator));
        Ini.WriteInteger(Section, 'Join' + Suffix, Ord(Condition.Join));
        Ini.WriteString(Section, 'Value' + Suffix,
          HexEncode(Condition.Value));
      end;
    end;
    Ini.UpdateFile;
  except
    on E: Exception do
      if not FSettingsWarningShown then
      begin
        FSettingsWarningShown := True;
        MessageDlg('No se pudo guardar la configuracion en ' +
          FSettingsPath + ': ' + E.Message, mtWarning, [mbOK], 0);
      end;
  end;
  Ini.Free;
end;

procedure TMainForm.LoadCurrentConfig;
var
  Ini: TMemIniFile;
  Section, FieldName, Key, Suffix, Value: string;
  I, J, Count, Position, WidthValue, Direction, OpValue, JoinValue: Integer;
  VisibleCount: Integer;
  Column: TColumn;
  Filter: TColumnFilter;
  Condition: TFilterCondition;
  Seen: TStringList;
begin
  if (FActiveDataSetIndex < 0) or
    (FActiveDataSetIndex >= FSelector.Items.Count) then
    Exit;
  FHiddenColumns[FActiveDataSetIndex].Clear;
  FViewType := 0;
  FGroupFields.Clear;
  FGroupValues.Clear;
  FCollapsedGroups.Clear;
  FTitleField := SelectedDataSet.Fields[0].FieldName;
  FGroupField := '';
  FDateField := '';
  for I := 0 to SelectedDataSet.FieldCount - 1 do
  begin
    if (FGroupField = '') and
      (SelectedDataSet.Fields[I].DataType = ftBoolean) then
      FGroupField := SelectedDataSet.Fields[I].FieldName;
    if (FDateField = '') and
      (SelectedDataSet.Fields[I].DataType = ftDate) then
      FDateField := SelectedDataSet.Fields[I].FieldName;
  end;
  if FGroupField = '' then
    FGroupField := SelectedDataSet.Fields[0].FieldName;
  FSearchEdit.Text := '';
  FFilterCheck.Checked := False;
  FSearchText := '';
  if not FileExists(FSettingsPath) then
    Exit;
  Section := CurrentSection;
  Ini := TMemIniFile.Create(FSettingsPath);
  Seen := TStringList.Create;
  try
    if Ini.ReadInteger(Section, 'Version', 0) <> 1 then
      if FActiveViewID = 1 then
        Section := FSelector.Items[FActiveDataSetIndex];
    if Ini.ReadInteger(Section, 'Version', 0) <> 1 then
      Exit;
    FViewType := Ini.ReadInteger(Section, 'ViewType', 0);
    if not (FViewType in [0, 1, 2, 3, 4]) then
      FViewType := 0;
    FieldName := Ini.ReadString(Section, 'TitleField', FTitleField);
    if SelectedDataSet.FindField(FieldName) <> nil then
      FTitleField := FieldName;
    FieldName := Ini.ReadString(Section, 'GroupField', FGroupField);
    if SelectedDataSet.FindField(FieldName) <> nil then
      FGroupField := FieldName;
    Count := Ini.ReadInteger(Section, 'BoardValueCount', 0);
    if Count > 1000 then
      Count := 1000;
    for I := 1 to Count do
    begin
      Value := HexDecode(Ini.ReadString(Section,
        'BoardValue' + IntToStr(I), ''));
      if (Value <> '') and (FGroupValues.IndexOf(Value) < 0) then
        FGroupValues.Add(Value);
    end;
    FieldName := Ini.ReadString(Section, 'DateField', FDateField);
    if SelectedDataSet.FindField(FieldName) <> nil then
      FDateField := FieldName;
    Count := Ini.ReadInteger(Section, 'GroupCount', 0);
    if Count > SelectedDataSet.FieldCount then
      Count := SelectedDataSet.FieldCount;
    for I := 1 to Count do
    begin
      FieldName := Ini.ReadString(Section,
        'GroupField' + IntToStr(I), '');
      Column := FindGridColumn(FieldName);
      if (Column <> nil) and not Column.Field.IsBlob and
        (FGroupFields.IndexOf(FieldName) < 0) then
        FGroupFields.Add(FieldName);
    end;
    Count := Ini.ReadInteger(Section, 'ColumnCount', 0);
    if Count > FGrid.Columns.Count then
      Count := FGrid.Columns.Count;
    Position := 0;
    for I := 1 to Count do
    begin
      FieldName := Ini.ReadString(Section, 'Column' + IntToStr(I), '');
      Column := FindGridColumn(FieldName);
      if (Column <> nil) and (Seen.IndexOf(FieldName) < 0) then
      begin
        Column.Index := Position;
        Seen.Add(FieldName);
        Inc(Position);
      end;
    end;

    VisibleCount := 0;
    for I := 0 to FGrid.Columns.Count - 1 do
    begin
      Column := FGrid.Columns[I];
      if Column.Field = nil then
        Continue;
      if Ini.ReadBool(Section, 'Visible_' + Column.FieldName, True) then
        Inc(VisibleCount)
      else
        FHiddenColumns[FActiveDataSetIndex].Add(Column.FieldName);
    end;
    if (VisibleCount = 0) and (FGrid.Columns.Count > 1) and
      (FGrid.Columns[0].Field <> nil) then
    begin
      J := FHiddenColumns[FActiveDataSetIndex].IndexOf(
        FGrid.Columns[0].FieldName);
      if J >= 0 then
        FHiddenColumns[FActiveDataSetIndex].Delete(J);
    end;
    ApplyColumnVisibility;
    for I := FGroupFields.Count - 1 downto 0 do
      if FHiddenColumns[FActiveDataSetIndex].IndexOf(
        FGroupFields[I]) >= 0 then
        FGroupFields.Delete(I);

    Count := Ini.ReadInteger(Section, 'SortCount', 0);
    if Count > 16 then
      Count := 16;
    for I := 1 to Count do
    begin
      Key := IntToStr(I);
      FieldName := Ini.ReadString(Section, 'SortField' + Key, '');
      Direction := Ini.ReadInteger(Section, 'SortDirection' + Key, 0);
      Column := FindGridColumn(FieldName);
      if (Column <> nil) and Column.Visible and
        not Column.Field.IsBlob and (Direction in [1, 2]) and
        (FSortFields.IndexOf(FieldName) < 0) then
        FSortFields.AddObject(FieldName, TObject(Direction));
    end;
    if FSortFields.Count > 0 then
      ApplySort;

    Count := Ini.ReadInteger(Section, 'FilterCount', 0);
    if Count > 1000 then
      Count := 1000;
    for I := 1 to Count do
    begin
      Key := IntToStr(I);
      FieldName := Ini.ReadString(Section, 'FilterField' + Key, '');
      Column := FindGridColumn(FieldName);
      if (Column = nil) or not Column.Visible or
        (FColumnFilters.IndexOf(FieldName) >= 0) then
        Continue;
      Filter := TColumnFilter.Create(FieldName);
      try
        J := Ini.ReadInteger(Section, 'ConditionCount' + Key, 0);
        if J > 1000 then
          J := 1000;
        for Position := 1 to J do
        begin
          Suffix := Key + '_' + IntToStr(Position);
          OpValue := Ini.ReadInteger(Section, 'Operator' + Suffix, -1);
          JoinValue := Ini.ReadInteger(Section, 'Join' + Suffix, -1);
          if (OpValue < Ord(Low(TFilterOperator))) or
            (OpValue > Ord(High(TFilterOperator))) or
            (JoinValue < Ord(Low(TFilterJoin))) or
            (JoinValue > Ord(High(TFilterJoin))) then
            Continue;
          if not FilterOperatorAllowed(Column.Field,
            TFilterOperator(OpValue)) then
            Continue;
          Value := HexDecode(Ini.ReadString(Section,
            'Value' + Suffix, ''));
          if (Value = '') and not
            (TFilterOperator(OpValue) in [foTrue, foFalse]) then
            Continue;
          Condition := TFilterCondition.Create;
          try
            Condition.Operator := TFilterOperator(OpValue);
            Condition.Join := TFilterJoin(JoinValue);
            Condition.SetValueForField(Column.Field, Value);
            Filter.Add(Condition);
          except
            Condition.Free;
          end;
        end;
        if Filter.Count > 0 then
        begin
          FColumnFilters.AddObject(FieldName, Filter);
          Filter := nil;
        end;
      finally
        Filter.Free;
      end;
    end;

    for I := 0 to FGrid.Columns.Count - 1 do
    begin
      Column := FGrid.Columns[I];
      if Column.Field = nil then
        Continue;
      WidthValue := Ini.ReadInteger(Section,
        'Width_' + Column.FieldName, Column.Width);
      if (WidthValue >= 40) and (WidthValue <= 2000) then
        Column.Width := WidthValue;
    end;
    FGrid.StretchBlankColumn;
  finally
    Seen.Free;
    Ini.Free;
  end;
end;

procedure TMainForm.DataChanged(Sender: TObject; Field: TField);
begin
  UpdateButtons;
end;

procedure TMainForm.UpdateButtons;
var
  C: TClientDataSet;
  CanEdit: Boolean;
begin
  C := SelectedDataSet;
  CanEdit := Assigned(C) and C.Active;
  if CanEdit then
    CanEdit := C.CanModify;
  FNewButton.Enabled := CanEdit;
  FExportButton.Enabled := CanEdit;
  if CanEdit then
  begin
    FEditButton.Enabled := not C.IsEmpty and not FGroupHeaderSelected;
    FDeleteButton.Enabled := not C.IsEmpty and not FGroupHeaderSelected;
  end
  else
  begin
    FEditButton.Enabled := False;
    FDeleteButton.Enabled := False;
  end;
  UpdateFooter;
end;

procedure TMainForm.UpdateFooter;
var
  C: TClientDataSet;
  X, Y: Integer;
begin
  X := 0;
  Y := 0;
  C := SelectedDataSet;
  if Assigned(C) and C.Active and (FGrid.DataSource.DataSet = C) then
    if not C.IsEmpty then
    begin
      Y := C.RecordCount;
      try
        X := C.RecNo;
      except
        X := 0;
      end;
      if X < 1 then
        X := 0
      else if X > Y then
        X := Y;
    end;
  if Assigned(FFooterLabel) then
    FFooterLabel.Caption := Format('Registro %d de %d ', [X, Y]);
end;

procedure TMainForm.OpenEditor(AIsNew: Boolean);
var
  C: TClientDataSet;
  Editor: TRecordEditorForm;
  CDSName: string;
begin
  C := SelectedDataSet;
  if not Assigned(C) or not C.Active or not C.CanModify then
    Exit;
  if not AIsNew and C.IsEmpty then
    Exit;
  CDSName := '';
  if (FSelector.ItemIndex >= 0) and
    (FSelector.ItemIndex < FSelector.Items.Count) then
    CDSName := FSelector.Items[FSelector.ItemIndex];

  try
    if AIsNew then
      C.Append
    else
      C.Edit;
    try
      Editor := TRecordEditorForm.CreateEditor(Self, C, AIsNew, CDSName);
      try
        Editor.ShowModal;
      finally
        Editor.Free;
      end;
    finally
      if C.State in [dsEdit, dsInsert] then
        C.Cancel;
    end;
  except
    on E: Exception do
      MessageDlg('No se pudo abrir el registro: ' + E.Message,
        mtError, [mbOK], 0);
  end;
  if FActiveDataSetIndex = 0 then
    RefreshUserSelector;
  RefreshDisplay;
  RefreshBoard;
  RefreshCalendar;
  RefreshGroupedGrid;
  UpdateButtons;
end;

procedure TMainForm.NewClick(Sender: TObject);
begin
  OpenEditor(True);
end;

procedure TMainForm.EditClick(Sender: TObject);
begin
  OpenEditor(False);
end;

procedure TMainForm.GridDblClick(Sender: TObject);
var
  P: TPoint;
  ColumnIndex: Integer;
begin
  GetCursorPos(P);
  P := FGrid.ScreenToClient(P);
  if not PtInRect(FGrid.ClientRect, P) then
    Exit;
  ColumnIndex := FGrid.SeparatorColumnAt(P.X, P.Y);
  if ColumnIndex >= 0 then
    FGrid.FitColumn(ColumnIndex)
  else if FGrid.IsDataCellAt(P.X, P.Y) then
    OpenEditor(False);
end;
procedure TMainForm.DeleteClick(Sender: TObject);
var
  C: TClientDataSet;
begin
  C := SelectedDataSet;
  if not Assigned(C) or not C.Active or C.IsEmpty then
    Exit;
  if MessageDlg('Borrar el registro seleccionado?', mtConfirmation,
    [mbYes, mbNo], 0) <> mrYes then
    Exit;
  try
    C.Delete;
  except
    on E: Exception do
      MessageDlg('No se pudo borrar: ' + E.Message, mtError, [mbOK], 0);
  end;
  if FActiveDataSetIndex = 0 then
    RefreshUserSelector;
  RefreshDisplay;
  RefreshBoard;
  RefreshCalendar;
  RefreshGroupedGrid;
  UpdateButtons;
end;

procedure TMainForm.ApplyColumnVisibility;
var
  I: Integer;
  Hidden: TStringList;
begin
  if (FSelector.ItemIndex < Low(FHiddenColumns)) or
    (FSelector.ItemIndex > High(FHiddenColumns)) then
    Exit;
  Hidden := FHiddenColumns[FSelector.ItemIndex];
  for I := 0 to FGrid.Columns.Count - 1 do
    if FGrid.Columns[I].Field <> nil then
      FGrid.Columns[I].Visible :=
        Hidden.IndexOf(FGrid.Columns[I].FieldName) < 0;
  FGrid.StretchBlankColumn;
end;

procedure TMainForm.ColumnsClick(Sender: TObject);
var
  Chooser: TColumnChooserForm;
  NewHidden: TStringList;
  I: Integer;
  Changed, SortChanged: Boolean;
  Column: TColumn;
begin
  if (FSelector.ItemIndex < Low(FHiddenColumns)) or
    (FSelector.ItemIndex > High(FHiddenColumns)) then
    Exit;
  Chooser := TColumnChooserForm.CreateForGrid(Self, FGrid);
  try
    if Chooser.ShowModal <> mrOk then
      Exit;
    NewHidden := TStringList.Create;
    try
      Changed := False;
      for I := 0 to FGrid.Columns.Count - 1 do
      begin
        Column := FGrid.Columns[I];
        if Column.Field = nil then
          Continue;
        if Column.Visible <> Chooser.ColumnVisible(Column) then
          Changed := True;
        if not Chooser.ColumnVisible(Column) then
          NewHidden.Add(Column.FieldName);
      end;
      for I := 0 to Chooser.ColumnCount - 1 do
        if Chooser.Columns[I].Index <> I then
          Changed := True;
      if not Changed then
        Exit;
      if FFilteredDataSet <> nil then
      begin
        FFilteredDataSet.Filtered := False;
        FFilteredDataSet.OnFilterRecord := nil;
        FFilteredDataSet := nil;
      end;
      for I := FColumnFilters.Count - 1 downto 0 do
        if NewHidden.IndexOf(FColumnFilters[I]) >= 0 then
        begin
          FColumnFilters.Objects[I].Free;
          FColumnFilters.Delete(I);
        end;
      SortChanged := False;
      for I := FSortFields.Count - 1 downto 0 do
        if NewHidden.IndexOf(FSortFields[I]) >= 0 then
        begin
          FSortFields.Delete(I);
          SortChanged := True;
        end;
      for I := FGroupFields.Count - 1 downto 0 do
        if NewHidden.IndexOf(FGroupFields[I]) >= 0 then
          FGroupFields.Delete(I);
      for I := 0 to Chooser.ColumnCount - 1 do
        Chooser.Columns[I].Index := I;
      SaveCurrentConfig;
      FHiddenColumns[FSelector.ItemIndex].Assign(NewHidden);
      ApplyColumnVisibility;
      if SortChanged then
        ApplySort;
      ApplySearch;
      ShowViewType;
      MarkConfigChanged;
    finally
      NewHidden.Free;
    end;
  finally
    Chooser.Free;
  end;
end;

procedure TMainForm.ExportClick(Sender: TObject);
var
  C: TClientDataSet;
  Dialog: TSaveDialog;
  Stream: TFileStream;
  Columns: TList;
  I, Exported: Integer;
  Line, Utf8Line: string;
  Utf8Data: UTF8String;
  Bom: array[0..2] of Byte;
  Bookmark: TBookmark;

  procedure WriteLine(const S: string);
  begin
    Utf8Line := S + #13#10;
    Utf8Data := UTF8Encode(Utf8Line);
    if Length(Utf8Data) > 0 then
      Stream.WriteBuffer(PChar(Utf8Data)^, Length(Utf8Data));
  end;

  function BuildLine(Header: Boolean): string;
  var
    J: Integer;
    Column: TColumn;
  begin
    Result := '';
    for J := 0 to Columns.Count - 1 do
    begin
      Column := TColumn(Columns[J]);
      if J > 0 then
        Result := Result + ';';
      if Header then
        Result := Result + EscapeCsvField(Column.Field.DisplayLabel)
      else
        Result := Result + EscapeCsvField(Column.Field.DisplayText);
    end;
  end;

begin
  C := SelectedDataSet;
  if not Assigned(C) or not C.Active then
    Exit;
  Columns := TList.Create;
  try
    try
      for I := 0 to FGrid.Columns.Count - 1 do
        if (FGrid.Columns[I].Field <> nil) and
          (FGrid.Columns[I].Visible or
          ((FViewType <> 0) and
          (FGrid.Columns[I].FieldName = FTitleField)) or
          ((FViewType = 3) and
          (FGrid.Columns[I].FieldName = FGroupField)) or
          ((FViewType = 4) and
          (FGrid.Columns[I].FieldName = FDateField))) then
          Columns.Add(FGrid.Columns[I]);
      if Columns.Count = 0 then
      begin
        MessageDlg('No hay columnas visibles para exportar.',
          mtInformation, [mbOK], 0);
        Exit;
      end;
      if C.IsEmpty then
      begin
        MessageDlg('No hay registros para exportar.',
          mtInformation, [mbOK], 0);
        Exit;
      end;
      Dialog := TSaveDialog.Create(Self);
      try
        Dialog.Filter := 'CSV (*.csv)|*.csv';
        Dialog.DefaultExt := 'csv';
        if (FSelector.ItemIndex >= 0) and
          (FSelector.ItemIndex < FSelector.Items.Count) then
          Dialog.FileName := FSelector.Items[FSelector.ItemIndex] + '.csv'
        else
          Dialog.FileName := 'Datos.csv';
        Dialog.Options := Dialog.Options + [ofOverwritePrompt,
          ofPathMustExist, ofHideReadOnly];
        if not Dialog.Execute then
          Exit;
        Line := Dialog.FileName;
      finally
        Dialog.Free;
      end;
      Stream := TFileStream.Create(Line, fmCreate);
      try
        Bom[0] := $EF;
        Bom[1] := $BB;
        Bom[2] := $BF;
        Stream.WriteBuffer(Bom, SizeOf(Bom));
        Bookmark := C.GetBookmark;
        C.DisableControls;
        try
          try
            C.First;
            WriteLine(BuildLine(True));
            Exported := 0;
            while not C.Eof do
            begin
              WriteLine(BuildLine(False));
              Inc(Exported);
              C.Next;
            end;
          finally
            try
              C.GotoBookmark(Bookmark);
            except
            end;
            C.FreeBookmark(Bookmark);
          end;
        finally
          C.EnableControls;
        end;
      finally
        Stream.Free;
      end;
      MessageDlg(Format('Se exportaron %d registros a %s.',
        [Exported, Line]), mtInformation, [mbOK], 0);
    except
      on E: Exception do
        MessageDlg('No se pudo exportar: ' + E.Message,
          mtError, [mbOK], 0);
    end;
  finally
    Columns.Free;
  end;
end;

procedure TMainForm.SearchClick(Sender: TObject);
begin
  FSearchFrame.Visible := True;
  FSearchEdit.SetFocus;
  FSearchEdit.SelectAll;
end;

procedure TMainForm.CloseSearchClick(Sender: TObject);
begin
  FSearchEdit.Clear;
  FFilterCheck.Checked := False;
  FSearchFrame.Visible := False;
  FGrid.SetFocus;
end;

procedure TMainForm.SearchChanged(Sender: TObject);
begin
  if FLoadingConfig then
    Exit;
  FSearchText := AnsiUpperCase(FSearchEdit.Text);
  ApplySearch;
end;

procedure TMainForm.ApplySearch;
var
  C: TClientDataSet;
begin
  if FFilteredDataSet <> nil then
  begin
    FFilteredDataSet.Filtered := False;
    FFilteredDataSet.OnFilterRecord := nil;
    FFilteredDataSet := nil;
  end;
  C := SelectedDataSet;
  if (C <> nil) and C.Active and
    ((FColumnFilters.Count > 0) or
    (FFilterCheck.Checked and (FSearchText <> ''))) then
  begin
    C.OnFilterRecord := SearchFilterRecord;
    C.Filtered := True;
    FFilteredDataSet := C;
    if not C.IsEmpty then
      C.First;
  end;
  FGrid.Invalidate;
  RefreshDisplay;
  RefreshBoard;
  RefreshCalendar;
  RefreshGroupedGrid;
  UpdateButtons;
end;

procedure TMainForm.SearchFilterRecord(DataSet: TDataSet;
  var Accept: Boolean);
var
  I: Integer;
  Field: TField;
  ColumnFilter: TColumnFilter;
begin
  Accept := True;
  for I := 0 to FColumnFilters.Count - 1 do
  begin
    ColumnFilter := TColumnFilter(FColumnFilters.Objects[I]);
    Field := DataSet.FieldByName(ColumnFilter.FieldName);
    if not ColumnFilter.Matches(Field) then
    begin
      Accept := False;
      Exit;
    end;
  end;
  if not FFilterCheck.Checked or (FSearchText = '') then
    Exit;
  Accept := False;
  for I := 0 to FGrid.Columns.Count - 1 do
    if FGrid.Columns[I].Visible or
      ((FViewType <> 0) and
      (FGrid.Columns[I].FieldName = FTitleField)) or
      ((FViewType = 3) and
      (FGrid.Columns[I].FieldName = FGroupField)) or
      ((FViewType = 4) and
      (FGrid.Columns[I].FieldName = FDateField)) then
    begin
      Field := FGrid.Columns[I].Field;
      if (Field <> nil) and
        (Pos(FSearchText, AnsiUpperCase(Field.DisplayText)) > 0) then
      begin
        Accept := True;
        Exit;
      end;
    end;
end;

procedure TMainForm.ClearColumnFilters;
var
  I: Integer;
begin
  for I := 0 to FColumnFilters.Count - 1 do
    FColumnFilters.Objects[I].Free;
  FColumnFilters.Clear;
end;

function TMainForm.GridFilterState(const FieldName: string): Boolean;
begin
  Result := FColumnFilters.IndexOf(FieldName) >= 0;
end;

function TMainForm.GridSortState(const FieldName: string): Integer;
var
  Index: Integer;
begin
  Result := 0;
  Index := FSortFields.IndexOf(FieldName);
  if Index >= 0 then
    Result := Integer(FSortFields.Objects[Index]);
end;

procedure TMainForm.GridFilterClick(Column: TColumn);
var
  Index: Integer;
  Existing, NewFilter: TColumnFilter;
  Editor: TColumnFilterDialog;
begin
  if Column.Field = nil then
    Exit;
  Index := FColumnFilters.IndexOf(Column.FieldName);
  Existing := nil;
  if Index >= 0 then
    Existing := TColumnFilter(FColumnFilters.Objects[Index]);
  Editor := TColumnFilterDialog.CreateForField(Self, Column.Field, Existing);
  try
    if Editor.ShowModal <> mrOk then
      Exit;
    NewFilter := Editor.TakeFilter;
  finally
    Editor.Free;
  end;
  if Index >= 0 then
  begin
    Existing.Free;
    FColumnFilters.Delete(Index);
  end;
  if NewFilter <> nil then
    FColumnFilters.AddObject(Column.FieldName, NewFilter);
  ApplySearch;
  MarkConfigChanged;
end;

procedure TMainForm.GridTitleClick(Column: TColumn);
var
  P: TPoint;
  OldIndex, NextDirection: Integer;
  FieldName: string;
  AddSecondary: Boolean;
begin
  if (Column.Field = nil) or Column.Field.IsBlob then
    Exit;
  GetCursorPos(P);
  P := FGrid.ScreenToClient(P);
  if FGrid.SeparatorColumnAt(P.X, P.Y) >= 0 then
    Exit;
  FieldName := Column.FieldName;
  OldIndex := FSortFields.IndexOf(FieldName);
  if OldIndex < 0 then
    NextDirection := 1
  else
    NextDirection := (Integer(FSortFields.Objects[OldIndex]) + 1) mod 3;
  AddSecondary := GetKeyState(VK_SHIFT) < 0;
  if AddSecondary then
  begin
    if OldIndex >= 0 then
      FSortFields.Delete(OldIndex);
  end
  else
    FSortFields.Clear;
  if NextDirection <> 0 then
  begin
    if AddSecondary and (OldIndex >= 0) then
      FSortFields.InsertObject(OldIndex, FieldName, TObject(NextDirection))
    else
      FSortFields.AddObject(FieldName, TObject(NextDirection));
  end;
  ApplySort;
  MarkConfigChanged;
end;

procedure TMainForm.ClearSort;
begin
  if FSortedDataSet <> nil then
  begin
    FSortedDataSet.IndexName := '';
    FSortedDataSet.DeleteIndex('GridSort');
    FSortedDataSet := nil;
  end;
  FSortFields.Clear;
end;

procedure TMainForm.ApplySort;
var
  C: TClientDataSet;
  I: Integer;
  Fields, DescFields: string;
begin
  if FSortedDataSet <> nil then
  begin
    FSortedDataSet.IndexName := '';
    FSortedDataSet.DeleteIndex('GridSort');
    FSortedDataSet := nil;
  end;
  C := SelectedDataSet;
  if (C <> nil) and C.Active and (FSortFields.Count > 0) then
  begin
    Fields := '';
    DescFields := '';
    for I := 0 to FSortFields.Count - 1 do
    begin
      if Fields <> '' then
        Fields := Fields + ';';
      Fields := Fields + FSortFields[I];
      if Integer(FSortFields.Objects[I]) = 2 then
      begin
        if DescFields <> '' then
          DescFields := DescFields + ';';
        DescFields := DescFields + FSortFields[I];
      end;
    end;
    C.AddIndex('GridSort', Fields, [], DescFields);
    C.IndexName := 'GridSort';
    FSortedDataSet := C;
  end;
  if (C <> nil) and C.Active and not C.IsEmpty then
    C.First;
  UpdateSortTitles;
  RefreshDisplay;
  RefreshBoard;
  RefreshCalendar;
  RefreshGroupedGrid;
  UpdateFooter;
end;

procedure TMainForm.UpdateSortTitles;
var
  I, SortIndex, MinWidth: Integer;
  Column: TColumn;
  SavedFont: TFont;
begin
  SavedFont := TFont.Create;
  try
    SavedFont.Assign(FGrid.Canvas.Font);
    for I := 0 to FGrid.Columns.Count - 1 do
    begin
      Column := FGrid.Columns[I];
      if Column.Field = nil then
        Continue;
      if Column.Field.IsBlob then
        Column.Title.Caption := Column.Field.DisplayLabel
      else
        Column.Title.Caption := '         ' + Column.Field.DisplayLabel;
      SortIndex := FSortFields.IndexOf(Column.FieldName);
      if SortIndex >= 0 then
      begin
        FGrid.Canvas.Font.Assign(Column.Title.Font);
        MinWidth := FGrid.Canvas.TextWidth(Column.Title.Caption) + 36;
        if Column.Width < MinWidth then
          Column.Width := MinWidth;
      end;
    end;
  finally
    FGrid.Canvas.Font.Assign(SavedFont);
    SavedFont.Free;
  end;
  FGrid.Invalidate;
end;

procedure TMainForm.GridDrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  if FFilterCheck.Checked or (FSearchText = '') or (Column.Field = nil) then
    Exit;
  if Pos(FSearchText, AnsiUpperCase(Column.Field.DisplayText)) = 0 then
    Exit;
  FGrid.Canvas.Brush.Color := clYellow;
  FGrid.Canvas.Font.Color := clBlack;
  FGrid.DefaultDrawColumnCell(Rect, DataCol, Column, State);
end;

end.
