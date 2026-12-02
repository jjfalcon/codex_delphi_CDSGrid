unit GroupChooser;

interface

uses
  Classes, Forms, Controls, StdCtrls, DBGrids;

type
  TGroupChooserForm = class(TForm)
  private
    FFields: TStringList;
    FAvailable: TComboBox;
    FSelected: TListBox;
    procedure AddClick(Sender: TObject);
    procedure RemoveClick(Sender: TObject);
    procedure UpClick(Sender: TObject);
    procedure DownClick(Sender: TObject);
    procedure ClearClick(Sender: TObject);
  public
    constructor CreateForGrid(AOwner: TComponent; Grid: TDBGrid;
      CurrentFields: TStrings);
    destructor Destroy; override;
    property Fields: TStringList read FFields;
  end;

implementation

uses
  SysUtils, DB;

constructor TGroupChooserForm.CreateForGrid(AOwner: TComponent;
  Grid: TDBGrid; CurrentFields: TStrings);
var
  I: Integer;
  Button: TButton;
  LabelControl: TLabel;
begin
  inherited CreateNew(AOwner);
  Caption := 'Agrupar registros';
  Position := poMainFormCenter;
  BorderStyle := bsDialog;
  ClientWidth := 430;
  ClientHeight := 310;
  FFields := TStringList.Create;
  FFields.Assign(CurrentFields);

  LabelControl := TLabel.Create(Self);
  LabelControl.Parent := Self;
  LabelControl.SetBounds(16, 16, 200, 17);
  LabelControl.Caption := 'Campo visible';

  FAvailable := TComboBox.Create(Self);
  FAvailable.Parent := Self;
  FAvailable.SetBounds(16, 36, 210, 24);
  FAvailable.Style := csDropDownList;
  for I := 0 to Grid.Columns.Count - 1 do
    if (Grid.Columns[I].Field <> nil) and Grid.Columns[I].Visible and
      not Grid.Columns[I].Field.IsBlob then
      FAvailable.Items.Add(Grid.Columns[I].FieldName);
  if FAvailable.Items.Count > 0 then
    FAvailable.ItemIndex := 0;

  Button := TButton.Create(Self);
  Button.Parent := Self;
  Button.SetBounds(240, 35, 80, 25);
  Button.Caption := 'Agregar';
  Button.OnClick := AddClick;

  FSelected := TListBox.Create(Self);
  FSelected.Parent := Self;
  FSelected.SetBounds(16, 77, 304, 175);
  FSelected.Items.Assign(FFields);

  Button := TButton.Create(Self);
  Button.Parent := Self;
  Button.SetBounds(334, 77, 80, 25);
  Button.Caption := 'Quitar';
  Button.OnClick := RemoveClick;

  Button := TButton.Create(Self);
  Button.Parent := Self;
  Button.SetBounds(334, 110, 80, 25);
  Button.Caption := 'Subir';
  Button.OnClick := UpClick;

  Button := TButton.Create(Self);
  Button.Parent := Self;
  Button.SetBounds(334, 143, 80, 25);
  Button.Caption := 'Bajar';
  Button.OnClick := DownClick;

  Button := TButton.Create(Self);
  Button.Parent := Self;
  Button.SetBounds(334, 176, 80, 25);
  Button.Caption := 'Sin agrupar';
  Button.OnClick := ClearClick;

  Button := TButton.Create(Self);
  Button.Parent := Self;
  Button.SetBounds(220, 268, 95, 27);
  Button.Caption := 'Aceptar';
  Button.ModalResult := mrOK;

  Button := TButton.Create(Self);
  Button.Parent := Self;
  Button.SetBounds(321, 268, 95, 27);
  Button.Caption := 'Cancelar';
  Button.ModalResult := mrCancel;
end;

destructor TGroupChooserForm.Destroy;
begin
  FFields.Free;
  inherited Destroy;
end;

procedure TGroupChooserForm.AddClick(Sender: TObject);
begin
  if (FAvailable.ItemIndex < 0) or
    (FFields.IndexOf(FAvailable.Text) >= 0) then
    Exit;
  FFields.Add(FAvailable.Text);
  FSelected.Items.Assign(FFields);
  FSelected.ItemIndex := FFields.Count - 1;
end;

procedure TGroupChooserForm.RemoveClick(Sender: TObject);
var
  I: Integer;
begin
  I := FSelected.ItemIndex;
  if I < 0 then
    Exit;
  FFields.Delete(I);
  FSelected.Items.Assign(FFields);
  if I >= FFields.Count then
    I := FFields.Count - 1;
  FSelected.ItemIndex := I;
end;

procedure TGroupChooserForm.UpClick(Sender: TObject);
var
  I: Integer;
begin
  I := FSelected.ItemIndex;
  if I <= 0 then
    Exit;
  FFields.Exchange(I, I - 1);
  FSelected.Items.Assign(FFields);
  FSelected.ItemIndex := I - 1;
end;

procedure TGroupChooserForm.DownClick(Sender: TObject);
var
  I: Integer;
begin
  I := FSelected.ItemIndex;
  if (I < 0) or (I >= FFields.Count - 1) then
    Exit;
  FFields.Exchange(I, I + 1);
  FSelected.Items.Assign(FFields);
  FSelected.ItemIndex := I + 1;
end;

procedure TGroupChooserForm.ClearClick(Sender: TObject);
begin
  FFields.Clear;
  FSelected.Items.Clear;
end;

end.
