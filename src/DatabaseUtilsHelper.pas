unit DatabaseUtilsHelper;

interface

uses
  Data.DB,
  FireDAC.Comp.Client,
  FireDAC.Stan.Intf,
  System.Classes,
  System.JSON,
  System.StrUtils,
  System.SysUtils,
  Vcl.Forms,
  Vcl.StdCtrls;

type
  // Helper para TFDQuery - Operações relacionadas a schema e metadados
  TFDQueryUtilsHelper = class helper for TFDQuery
  public
    // Operações de schema e metadados
    procedure GetFieldsFromTable(const ASchema, ATable: string);
    procedure GetFieldsFromTableNotNull(const ASchema, ATable: string);
    function GetPrimaryKeyField(const ASchema, ATable: string): string;
    function GetDefaultValueFromField(const ASchema, ATable, AField: string): string;
  end;

  // Helper para TField - Operações relacionadas a tipos e validações
  TFieldUtilsHelper = class helper for TField
  public
    // Informações de tipo
    function GetFieldTypeName: string;
    function GetDelphiTypeName(BooleanToInteger: Boolean = False): string;
    function GetDefaultValueTyped: string;
    
    // Condições e validações
    function GetComparisonCondition: string;
    function GetValidationCondition: string;
    function GetJSONValue: string;
    
    // Formatação
    function FormatFieldName: string;
    function FormatDelphiLiteral(const AValue: string): string;
  end;

  // Helper para String - Operações de formatação
  TStringUtilsHelper = record helper for string
  public
    function PrimeiraMaiuscula: string;
    function FormatarNomeCampo: string;
  end;

  // Helper para TMemo - Operações de escrita
  TMemoUtilsHelper = class helper for TMemo
  public
    procedure EscreverTexto(const txt: string);
  end;

  // Funções utilitárias para tipos de campo
  TFieldTypeUtils = class
  public
    class function GetTypeName(const AFieldType: TFieldType): string;
    class function GetDelphiTypeName(const AFieldType: TFieldType; BooleanToInteger: Boolean = False): string;
    class function GetDefaultValueTyped(const AFieldType: TFieldType): string;
    class function GetComparisonCondition(const AFieldType: TFieldType; const AFieldName: string): string;
    class function GetValidationCondition(const AFieldType: TFieldType; const AFieldName: string): string;
    class function GetJSONValue(const AFieldType: TFieldType; const AFieldName: string): string;
    class function FormatDelphiLiteral(const AFieldType: TFieldType; const AValue: string): string;
  end;

  // Funções utilitárias para String
  TStringUtils = class
  public
    class function PrimeiraMaiuscula(const Value: string): string;
    class function FormatarNomeCampo(const Campo: string): string;
  end;

  // Classe utilitária para operações globais
  TDatabaseUtils = class
  public
    class function GetCabecalhoUnit: string;
  end;

implementation

{ TFDQueryUtilsHelper }

procedure TFDQueryUtilsHelper.GetFieldsFromTable(const ASchema, ATable: string);
begin
  Self.Close;
  Self.SQL.Clear;
  if Trim(ASchema) <> '' then
    Self.SQL.Add('SELECT * FROM ' + ASchema + '.' + ATable + ' WHERE 1=0')
  else
    Self.SQL.Add('SELECT * FROM ' + ATable + ' WHERE 1=0');
  Self.Open;
end;

procedure TFDQueryUtilsHelper.GetFieldsFromTableNotNull(const ASchema, ATable: string);
var
  qry: TFDQuery;
  Lista: TStringList;
  LFields: string;
begin
  Lista := TStringList.Create;
  qry := TFDQuery.Create(nil);
  try
    qry.Connection := Self.Connection;
    qry.Close;
    qry.SQL.Clear;

    // Detecta o tipo de banco
    case qry.Connection.RDBMSKind of

      TFDRDBMSKinds.Firebird:
        begin
          qry.SQL.Add('SELECT TRIM(rf.RDB$FIELD_NAME) AS column_name');
          qry.SQL.Add('FROM RDB$RELATION_FIELDS rf');
          qry.SQL.Add('WHERE rf.RDB$RELATION_NAME = :table_name');
          qry.SQL.Add('  AND rf.RDB$NULL_FLAG = 1');
          qry.SQL.Add('  AND TRIM(rf.RDB$FIELD_NAME) NOT IN (');
          qry.SQL.Add('    SELECT TRIM(seg.RDB$FIELD_NAME)');
          qry.SQL.Add('    FROM RDB$RELATION_CONSTRAINTS rc');
          qry.SQL.Add('    JOIN RDB$INDEX_SEGMENTS seg ON rc.RDB$INDEX_NAME = seg.RDB$INDEX_NAME');
          qry.SQL.Add('    WHERE rc.RDB$RELATION_NAME = :table_name');
          qry.SQL.Add('      AND rc.RDB$CONSTRAINT_TYPE = ''PRIMARY KEY''');
          qry.SQL.Add('  )');
          qry.SQL.Add('ORDER BY rf.RDB$FIELD_POSITION;');
          qry.ParamByName('table_name').AsString := ATable;
        end;

      TFDRDBMSKinds.PostgreSQL:
        begin
          qry.SQL.Add('SELECT');
          qry.SQL.Add('  c.column_name');
          qry.SQL.Add('FROM information_schema.columns c');
          qry.SQL.Add('WHERE c.table_schema = :table_schema');
          qry.SQL.Add('  AND c.table_name = :table_name');
          qry.SQL.Add('  AND c.is_nullable = ''NO''');
          qry.SQL.Add('  AND c.column_name NOT IN (');
          qry.SQL.Add('    SELECT kcu.column_name');
          qry.SQL.Add('    FROM information_schema.table_constraints tc');
          qry.SQL.Add('    JOIN information_schema.key_column_usage kcu');
          qry.SQL.Add('      ON tc.constraint_name = kcu.constraint_name');
          qry.SQL.Add('     AND tc.constraint_schema = kcu.constraint_schema');
          qry.SQL.Add('    WHERE tc.constraint_type = ''PRIMARY KEY''');
          qry.SQL.Add('      AND tc.table_schema = :table_schema');
          qry.SQL.Add('      AND tc.table_name = :table_name');
          qry.SQL.Add('  )');
          qry.SQL.Add('ORDER BY c.ordinal_position;');
          qry.ParamByName('table_schema').AsString := ASchema;
          qry.ParamByName('table_name').AsString := ATable;
        end;

    else
      raise Exception.Create('Banco de dados não suportado.');
    end;

    qry.Open;
    qry.FetchAll;

    if not qry.IsEmpty then
    begin
      qry.First;
      while not qry.Eof do
      begin
        Lista.Add(Trim(qry.FieldByName('column_name').AsString));
        qry.Next;
      end;

      LFields := Lista.CommaText;

      Self.Close;
      Self.SQL.Clear;
      if Trim(ASchema) <> '' then
        Self.SQL.Add('SELECT ' + LFields + ' FROM ' + ASchema + '.' + ATable + ' WHERE 1=0')
      else
        Self.SQL.Add('SELECT ' + LFields + ' FROM ' + ATable + ' WHERE 1=0');
      Self.Open;
    end;

  finally
    qry.Free;
    Lista.Free;
  end;
end;

function TFDQueryUtilsHelper.GetPrimaryKeyField(const ASchema, ATable: string): string;
var
  qry: TFDQuery;
begin
  Result := '';
  qry := TFDQuery.Create(nil);
  try
    qry.Connection := Self.Connection;
    qry.Close;
    qry.SQL.Clear;

    case qry.Connection.RDBMSKind of
      TFDRDBMSKinds.Firebird:
        begin
          qry.SQL.Add('SELECT sg.RDB$FIELD_NAME AS column_name');
          qry.SQL.Add('FROM RDB$RELATION_CONSTRAINTS rc');
          qry.SQL.Add('JOIN RDB$INDEX_SEGMENTS sg ON rc.RDB$INDEX_NAME = sg.RDB$INDEX_NAME');
          qry.SQL.Add('WHERE rc.RDB$CONSTRAINT_TYPE = ''PRIMARY KEY''');
          qry.SQL.Add('AND rc.RDB$RELATION_NAME = :Tabela');
          qry.ParamByName('Tabela').AsString := UpperCase(ATable);
        end;

      TFDRDBMSKinds.PostgreSQL:
        begin
          qry.SQL.Add('SELECT kcu.column_name');
          qry.SQL.Add('FROM information_schema.table_constraints tc');
          qry.SQL.Add('JOIN information_schema.key_column_usage kcu');
          qry.SQL.Add('ON tc.constraint_name = kcu.constraint_name');
          qry.SQL.Add('AND tc.table_schema = kcu.table_schema');
          qry.SQL.Add('WHERE tc.constraint_type = ''PRIMARY KEY''');
          qry.SQL.Add('AND kcu.table_schema = :Schema');
          qry.SQL.Add('AND kcu.table_name = :Tabela');
          qry.SQL.Add('LIMIT 1');
          qry.ParamByName('Schema').AsString := ASchema;
          qry.ParamByName('Tabela').AsString := ATable;
        end;

    else
      raise Exception.Create('Banco de dados não suportado.');
    end;

    qry.Open;
    if not qry.IsEmpty then
      Result := qry.FieldByName('column_name').AsString;
  finally
    qry.Free;
  end;
end;

function TFDQueryUtilsHelper.GetDefaultValueFromField(const ASchema, ATable, AField: string): string;
var
  qry: TFDQuery;
begin
  Result := '';
  qry := TFDQuery.Create(nil);
  try
    qry.Connection := Self.Connection;
    qry.Close;
    qry.SQL.Clear;

    case qry.Connection.RDBMSKind of
      TFDRDBMSKinds.Firebird:
        begin
          qry.SQL.Add('SELECT');
          qry.SQL.Add('  TRIM(');
          qry.SQL.Add('    IIF(POSITION(''DEFAULT'' IN src) = 1,');
          qry.SQL.Add('        TRIM(BOTH '''' FROM SUBSTRING(src FROM 9)),');
          qry.SQL.Add('        src');
          qry.SQL.Add('    )');
          qry.SQL.Add('  ) AS column_default');
          qry.SQL.Add('FROM (');
          qry.SQL.Add('  SELECT COALESCE(rf.RDB$DEFAULT_SOURCE, f.RDB$DEFAULT_SOURCE) AS src');
          qry.SQL.Add('  FROM RDB$RELATION_FIELDS rf');
          qry.SQL.Add('  JOIN RDB$FIELDS f ON f.RDB$FIELD_NAME = rf.RDB$FIELD_SOURCE');
          qry.SQL.Add('  WHERE rf.RDB$RELATION_NAME = :table_name');
          qry.SQL.Add('    AND rf.RDB$FIELD_NAME = :field_name');
          qry.SQL.Add('    AND TRIM(rf.RDB$FIELD_NAME) NOT IN (');
          qry.SQL.Add('      SELECT TRIM(seg.RDB$FIELD_NAME)');
          qry.SQL.Add('      FROM RDB$RELATION_CONSTRAINTS rc');
          qry.SQL.Add('      JOIN RDB$INDEX_SEGMENTS seg ON rc.RDB$INDEX_NAME = seg.RDB$INDEX_NAME');
          qry.SQL.Add('      WHERE rc.RDB$RELATION_NAME = :table_name');
          qry.SQL.Add('        AND rc.RDB$CONSTRAINT_TYPE = ''PRIMARY KEY''');
          qry.SQL.Add('    )');
          qry.SQL.Add(') AS temp');
          qry.ParamByName('table_name').AsString := ATable;
          qry.ParamByName('field_name').AsString := AField;
        end;

      TFDRDBMSKinds.PostgreSQL:
        begin
          qry.SQL.Add('SELECT');
          qry.SQL.Add('  c.column_name,');
          qry.SQL.Add('  CASE');
          qry.SQL.Add('    WHEN c.column_default ~ ''^''''.*''''::'' THEN');
          qry.SQL.Add('      regexp_replace(c.column_default, ''^''''(.*)''''::.*$'', ''\1'')');
          qry.SQL.Add('    ELSE');
          qry.SQL.Add('      c.column_default');
          qry.SQL.Add('  END AS column_default');
          qry.SQL.Add('FROM information_schema.columns c');
          qry.SQL.Add('WHERE c.table_schema = :table_schema');
          qry.SQL.Add('  AND c.table_name = :table_name');
          qry.SQL.Add('  AND c.column_name = :column_name');
          qry.SQL.Add('  AND c.column_default IS NOT NULL');
          qry.SQL.Add('  AND c.column_name NOT IN (');
          qry.SQL.Add('    SELECT kcu.column_name');
          qry.SQL.Add('    FROM information_schema.table_constraints tc');
          qry.SQL.Add('    JOIN information_schema.key_column_usage kcu');
          qry.SQL.Add('      ON tc.constraint_name = kcu.constraint_name');
          qry.SQL.Add('     AND tc.constraint_schema = kcu.constraint_schema');
          qry.SQL.Add('    WHERE tc.constraint_type = ''PRIMARY KEY''');
          qry.SQL.Add('      AND tc.table_schema = :table_schema');
          qry.SQL.Add('      AND tc.table_name = :table_name');
          qry.SQL.Add('  )');
          qry.SQL.Add('ORDER BY c.ordinal_position;');
          qry.ParamByName('table_schema').AsString := ASchema;
          qry.ParamByName('table_name').AsString := ATable;
          qry.ParamByName('column_name').AsString := AField;
        end;

    else
      raise Exception.Create('Banco de dados não suportado.');
    end;

    qry.Open;
    qry.FetchAll;

    if Trim(qry.FieldByName('column_default').AsString) <> '' then
      Result := qry.FieldByName('column_default').AsString;

  finally
    qry.Free;
  end;
end;

{ TFieldUtilsHelper }

function TFieldUtilsHelper.GetFieldTypeName: string;
begin
  Result := TFieldTypeUtils.GetTypeName(Self.DataType);
end;

function TFieldUtilsHelper.GetDelphiTypeName(BooleanToInteger: Boolean = False): string;
begin
  Result := TFieldTypeUtils.GetDelphiTypeName(Self.DataType, BooleanToInteger);
end;

function TFieldUtilsHelper.GetDefaultValueTyped: string;
begin
  Result := TFieldTypeUtils.GetDefaultValueTyped(Self.DataType);
end;

function TFieldUtilsHelper.GetComparisonCondition: string;
begin
  Result := TFieldTypeUtils.GetComparisonCondition(Self.DataType, Self.FieldName);
end;

function TFieldUtilsHelper.GetValidationCondition: string;
begin
  Result := TFieldTypeUtils.GetValidationCondition(Self.DataType, Self.FieldName);
end;

function TFieldUtilsHelper.GetJSONValue: string;
begin
  Result := TFieldTypeUtils.GetJSONValue(Self.DataType, Self.FieldName);
end;

function TFieldUtilsHelper.FormatFieldName: string;
begin
  Result := TStringUtils.FormatarNomeCampo(Self.FieldName);
end;

function TFieldUtilsHelper.FormatDelphiLiteral(const AValue: string): string;
begin
  Result := TFieldTypeUtils.FormatDelphiLiteral(Self.DataType, AValue);
end;

{ TFieldTypeUtils }

{ TFieldTypeUtils }

class function TFieldTypeUtils.GetTypeName(const AFieldType: TFieldType): string;
begin
  case AFieldType of
    ftString, ftWideString, ftFixedChar, ftFixedWideChar:
      Result := 'String';
    ftSmallint, ftInteger, ftWord, ftAutoInc, ftLongWord, ftShortint, ftByte:
      Result := 'Integer';
    ftLargeInt:
      Result := 'LargeInt';
    ftFloat, ftCurrency, ftBCD, ftFMTBcd:
      Result := 'Float';
    ftBoolean:
      Result := 'Boolean';
    ftDate, ftDateTime, ftTimeStamp:
      Result := 'DateTime';
    ftMemo, ftWideMemo, ftBlob:
      Result := 'String';
  else
    Result := 'String';
  end;
end;

class function TFieldTypeUtils.GetDelphiTypeName(const AFieldType: TFieldType; BooleanToInteger: Boolean = False): string;
begin
  case AFieldType of
    ftString, ftWideString, ftFixedChar, ftFixedWideChar:
      Result := 'String';
    ftSmallint, ftInteger, ftWord, ftAutoInc, ftLongWord, ftShortint, ftByte:
      Result := 'Integer';
    ftLargeInt:
      Result := 'LargeInt';
    ftFloat, ftCurrency, ftBCD, ftFMTBcd:
      Result := 'Double';
    ftBoolean:
      case BooleanToInteger of
        False: Result := 'Boolean';
        True: Result := 'Integer';
      end;
    ftDate, ftDateTime, ftTimeStamp:
      Result := 'TDateTime';
    ftMemo, ftWideMemo, ftBlob:
      Result := 'String';
  else
    Result := 'String';
  end;
end;

class function TFieldTypeUtils.GetDefaultValueTyped(const AFieldType: TFieldType): string;
begin
  case AFieldType of
    ftString, ftWideString, ftFixedChar, ftFixedWideChar, ftMemo, ftWideMemo, ftBlob:
      Result := '''''';
    ftSmallint, ftInteger, ftWord, ftAutoInc, ftLongWord, ftShortint, ftByte,
    ftLargeInt, ftFloat, ftCurrency, ftBCD, ftFMTBcd:
      Result := '0';
    ftBoolean:
      Result := 'False';
    ftDate, ftDateTime, ftTimeStamp:
      Result := '0';
  else
    Result := '''''';
  end;
end;

class function TFieldTypeUtils.GetComparisonCondition(const AFieldType: TFieldType; const AFieldName: string): string;
begin
  case AFieldType of
    ftString, ftWideString, ftFixedChar, ftFixedWideChar, ftMemo, ftWideMemo:
      Result := Format('%s <> ''''', [AFieldName]);
    ftSmallint, ftInteger, ftWord, ftAutoInc, ftLongWord, ftShortint, ftByte, ftLargeInt:
      Result := Format('%s > 0', [AFieldName]);
    ftFloat, ftCurrency, ftBCD, ftFMTBcd:
      Result := Format('%s <> 0', [AFieldName]);
    ftBoolean:
      Result := Format('%s = True', [AFieldName]);
    ftDate, ftDateTime, ftTimeStamp:
      Result := Format('%s <> 0', [AFieldName]);
    ftBlob:
      Result := Format('%s <> Null', [AFieldName]);
  else
    Result := Format('%s <> ''''', [AFieldName]);
  end;
end;

class function TFieldTypeUtils.GetValidationCondition(const AFieldType: TFieldType; const AFieldName: string): string;
begin
  case AFieldType of
    ftString, ftWideString, ftFixedChar, ftFixedWideChar, ftMemo, ftWideMemo:
      Result := Format('%s = ''''', [AFieldName]);
    ftSmallint, ftInteger, ftWord, ftAutoInc, ftLongWord, ftShortint, ftByte, ftLargeInt:
      Result := Format('%s = 0', [AFieldName]);
    ftFloat, ftCurrency, ftBCD, ftFMTBcd:
      Result := Format('%s = 0', [AFieldName]);
    ftBoolean:
      Result := Format('%s = False', [AFieldName]);
    ftDate, ftDateTime, ftTimeStamp:
      Result := Format('%s = 0', [AFieldName]);
    ftBlob:
      Result := Format('%s IS NULL', [AFieldName]);
  else
    Result := Format('%s = ''''', [AFieldName]);
  end;
end;

class function TFieldTypeUtils.GetJSONValue(const AFieldType: TFieldType; const AFieldName: string): string;
begin
  case AFieldType of
    ftString, ftWideString, ftFixedChar, ftFixedWideChar, ftMemo, ftWideMemo:
      Result := 'TJSONString.Create(' + AFieldName + ')';
    ftSmallint, ftInteger, ftWord, ftAutoInc, ftLongWord, ftShortint, ftByte, ftLargeInt,
    ftFloat, ftCurrency, ftBCD, ftFMTBcd:
      Result := 'TJSONNumber.Create(' + AFieldName + ')';
    ftBoolean:
      Result := 'TJSONBool.Create(' + AFieldName + ')';
    ftDate, ftDateTime, ftTimeStamp:
      Result := 'TJSONString.Create(FormatDateTime(''yyyy-mm-dd'', ' + AFieldName + '))';
    ftBlob:
      Result := 'TJSONString.Create(' + AFieldName + ')';
  else
    Result := 'TJSONString.Create(' + AFieldName + ')';
  end;
end;

class function TFieldTypeUtils.FormatDelphiLiteral(const AFieldType: TFieldType; const AValue: string): string;
var
  ValorUpper: string;
begin
  ValorUpper := UpperCase(Trim(AValue));

  case AFieldType of
    ftString, ftWideString, ftFixedChar, ftFixedWideChar, ftMemo, ftWideMemo, ftBlob:
      Result := QuotedStr(AValue);
    ftBoolean:
      begin
        if (ValorUpper = '1') or (ValorUpper = 'TRUE') then
          Result := 'True'
        else
          Result := 'False';
      end;
    ftInteger, ftSmallint, ftWord, ftAutoInc, ftLongWord, ftShortint, ftByte, ftLargeInt,
    ftFloat, ftCurrency, ftBCD, ftFMTBcd:
      Result := AValue;
    ftDate, ftDateTime, ftTimeStamp:
      begin
        if (ValorUpper = 'CURRENT_DATE') then
          Result := 'Date'
        else if (ValorUpper = 'CURRENT_TIMESTAMP') or (ValorUpper = 'NOW') then
          Result := 'Now'
        else
          Result := 'StrToDateTime(' + QuotedStr(AValue) + ')';
      end;
  else
    Result := QuotedStr(AValue);
  end;
end;

{ TStringUtilsHelper }

function TStringUtilsHelper.PrimeiraMaiuscula: string;
begin
  if Self = '' then
    Exit('');
  Result := UpperCase(Self[1]) + LowerCase(Copy(Self, 2, MaxInt));
end;

function TStringUtilsHelper.FormatarNomeCampo: string;
var
  Palavras: TStringList;
  i: Integer;
begin
  Result := '';
  Palavras := TStringList.Create;
  try
    Palavras.CommaText := StringReplace(Self, '_', ',', [rfReplaceAll]);
    for i := 0 to Palavras.Count - 1 do
    begin
      if Palavras[i] <> '' then
        Result := Result + UpperCase(Palavras[i][1]) + LowerCase(Copy(Palavras[i], 2, MaxInt)) + ' ';
    end;
    Result := Trim(Result);
  finally
    Palavras.Free;
  end;
end;

{ TMemoUtilsHelper }

procedure TMemoUtilsHelper.EscreverTexto(const txt: string);
begin
  Self.Lines.Add(txt);
  Application.ProcessMessages;
end;

{ TDatabaseUtils }

class function TDatabaseUtils.GetCabecalhoUnit: string;
begin
  Result := '';
  Result := Result + '{*******************************************************************************}' + sLineBreak;
  Result := Result + '{ Projeto: Gerador de API                                                       }' + sLineBreak;
  Result := Result + '{                                                                               }' + sLineBreak;
  Result := Result + '{ O objetivo da aplicação é facilitar a criação de Interface, model e controller}' + sLineBreak;
  Result := Result + '{ para Insert, Update, Delete e Select a partir de tabelas do banco de dados    }' + sLineBreak;
  Result := Result + '{ (Postgres ou Firebird), respeitando a tipagem, PK e FK                        }' + sLineBreak;
  Result := Result + '{*******************************************************************************}' + sLineBreak;
  Result := Result + '{                                                                               }' + sLineBreak;
  Result := Result + '{ Desenvolvido por JANDERSON APARECIDO DA SILVA                                 }' + sLineBreak;
  Result := Result + '{ Email: janderson_rm@hotmail.com                                               }' + sLineBreak;
  Result := Result + '{                                                                               }' + sLineBreak;
  Result := Result + '{*******************************************************************************}' + sLineBreak + sLineBreak + sLineBreak;
end;

{ TStringUtils }

class function TStringUtils.PrimeiraMaiuscula(const Value: string): string;
begin
  if Value = '' then
    Exit('');
  Result := UpperCase(Value[1]) + LowerCase(Copy(Value, 2, MaxInt));
end;

class function TStringUtils.FormatarNomeCampo(const Campo: string): string;
var
  Palavras: TStringList;
  i: Integer;
begin
  Result := '';
  Palavras := TStringList.Create;
  try
    Palavras.CommaText := StringReplace(Campo, '_', ',', [rfReplaceAll]);
    for i := 0 to Palavras.Count - 1 do
    begin
      if Palavras[i] <> '' then
        Result := Result + UpperCase(Palavras[i][1]) + LowerCase(Copy(Palavras[i], 2, MaxInt)) + ' ';
    end;
    Result := Trim(Result);
  finally
    Palavras.Free;
  end;
end;

end.
