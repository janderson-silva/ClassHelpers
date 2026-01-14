unit ExemploDatabaseUtilsHelper;

interface

uses
  Data.DB,
  FireDAC.Comp.Client,
  System.SysUtils,
  Vcl.Forms,
  Vcl.StdCtrls,
  DatabaseUtilsHelper;

type
  TExemplo = class
  private
    FQuery: TFDQuery;
    FMemo: TMemo;
  public
    constructor Create(AQuery: TFDQuery; AMemo: TMemo);
    
    // Exemplos de uso dos helpers
    procedure ExemplosQueryHelper;
    procedure ExemplosFieldHelper;
    procedure ExemplosFieldTypeHelper;
    procedure ExemplosStringHelper;
    procedure ExemplosMemoHelper;
    procedure ExemplosUtilsGerais;
  end;

implementation

{ TExemplo }

constructor TExemplo.Create(AQuery: TFDQuery; AMemo: TMemo);
begin
  FQuery := AQuery;
  FMemo := AMemo;
end;

procedure TExemplo.ExemplosQueryHelper;
var
  PrimaryKey, DefaultValue: string;
begin
  FMemo.EscreverTexto('=== Exemplos TFDQueryUtilsHelper ===');
  
  // Obter estrutura completa da tabela
  FQuery.GetFieldsFromTable('public', 'usuarios');
  FMemo.EscreverTexto('Campos da tabela usuarios carregados: ' + IntToStr(FQuery.FieldCount));
  
  // Obter apenas campos NOT NULL (exceto PK)
  FQuery.GetFieldsFromTableNotNull('public', 'usuarios');
  FMemo.EscreverTexto('Campos NOT NULL carregados: ' + IntToStr(FQuery.FieldCount));
  
  // Obter chave primária
  PrimaryKey := FQuery.GetPrimaryKeyField('public', 'usuarios');
  FMemo.EscreverTexto('Chave primária: ' + PrimaryKey);
  
  // Obter valor padrão de um campo
  DefaultValue := FQuery.GetDefaultValueFromField('public', 'usuarios', 'status');
  FMemo.EscreverTexto('Valor padrão do campo status: ' + DefaultValue);
  
  FMemo.EscreverTexto('');
end;

procedure TExemplo.ExemplosFieldHelper;
var
  Field: TField;
  TypeName, DelphiType, DefaultValue: string;
  ComparisonCond, ValidationCond, JSONValue: string;
  FormattedName, LiteralValue: string;
begin
  FMemo.EscreverTexto('=== Exemplos TFieldUtilsHelper ===');
  
  // Simular um campo (você usaria campos reais da sua query)
  if FQuery.FieldCount > 0 then
  begin
    Field := FQuery.Fields[0];
    
    // Informações de tipo
    TypeName := Field.GetFieldTypeName;
    DelphiType := Field.GetDelphiTypeName;
    DefaultValue := Field.GetDefaultValueTyped;
    
    FMemo.EscreverTexto('Campo: ' + Field.FieldName);
    FMemo.EscreverTexto('  Tipo: ' + TypeName);
    FMemo.EscreverTexto('  Tipo Delphi: ' + DelphiType);
    FMemo.EscreverTexto('  Valor padrão: ' + DefaultValue);
    
    // Condições
    ComparisonCond := Field.GetComparisonCondition;
    ValidationCond := Field.GetValidationCondition;
    JSONValue := Field.GetJSONValue;
    
    FMemo.EscreverTexto('  Condição comparação: ' + ComparisonCond);
    FMemo.EscreverTexto('  Condição validação: ' + ValidationCond);
    FMemo.EscreverTexto('  JSON Value: ' + JSONValue);
    
    // Formatação
    FormattedName := Field.FormatFieldName;
    LiteralValue := Field.FormatDelphiLiteral('exemplo');
    
    FMemo.EscreverTexto('  Nome formatado: ' + FormattedName);
    FMemo.EscreverTexto('  Literal formatado: ' + LiteralValue);
  end;
  
  FMemo.EscreverTexto('');
end;

procedure TExemplo.ExemplosFieldTypeHelper;
var
  FieldType: TFieldType;
  TypeName, DelphiType, DefaultValue: string;
  ComparisonCond, ValidationCond, JSONValue: string;
  LiteralValue: string;
begin
  FMemo.EscreverTexto('=== Exemplos TFieldTypeUtils ===');
  
  // Exemplo com diferentes tipos
  FieldType := ftString;
  
  TypeName := TFieldTypeUtils.GetTypeName(FieldType);
  DelphiType := TFieldTypeUtils.GetDelphiTypeName(FieldType);
  DefaultValue := TFieldTypeUtils.GetDefaultValueTyped(FieldType);
  
  FMemo.EscreverTexto('Tipo String:');
  FMemo.EscreverTexto('  Nome: ' + TypeName);
  FMemo.EscreverTexto('  Delphi: ' + DelphiType);
  FMemo.EscreverTexto('  Padrão: ' + DefaultValue);
  
  // Condições para campo específico
  ComparisonCond := TFieldTypeUtils.GetComparisonCondition(FieldType, 'nome');
  ValidationCond := TFieldTypeUtils.GetValidationCondition(FieldType, 'nome');
  JSONValue := TFieldTypeUtils.GetJSONValue(FieldType, 'nome');
  LiteralValue := TFieldTypeUtils.FormatDelphiLiteral(FieldType, 'João');
  
  FMemo.EscreverTexto('  Comparação: ' + ComparisonCond);
  FMemo.EscreverTexto('  Validação: ' + ValidationCond);
  FMemo.EscreverTexto('  JSON: ' + JSONValue);
  FMemo.EscreverTexto('  Literal: ' + LiteralValue);
  
  // Exemplo com Boolean
  FieldType := ftBoolean;
  FMemo.EscreverTexto('');
  FMemo.EscreverTexto('Tipo Boolean:');
  FMemo.EscreverTexto('  Nome: ' + TFieldTypeUtils.GetTypeName(FieldType));
  FMemo.EscreverTexto('  Delphi: ' + TFieldTypeUtils.GetDelphiTypeName(FieldType));
  FMemo.EscreverTexto('  Delphi (como Integer): ' + TFieldTypeUtils.GetDelphiTypeName(FieldType, True));
  FMemo.EscreverTexto('  Literal True: ' + TFieldTypeUtils.FormatDelphiLiteral(FieldType, '1'));
  FMemo.EscreverTexto('  Literal False: ' + TFieldTypeUtils.FormatDelphiLiteral(FieldType, '0'));
  
  FMemo.EscreverTexto('');
end;

procedure TExemplo.ExemplosStringHelper;
var
  Texto, Campo: string;
  PrimeiraMaiuscula, CampoFormatado: string;
begin
  FMemo.EscreverTexto('=== Exemplos TStringUtilsHelper ===');
  
  // Primeira maiúscula
  Texto := 'joão da silva';
  PrimeiraMaiuscula := Texto.PrimeiraMaiuscula;
  FMemo.EscreverTexto('Original: ' + Texto);
  FMemo.EscreverTexto('Primeira maiúscula: ' + PrimeiraMaiuscula);
  
  // Formatação de nome de campo
  Campo := 'nome_completo_usuario';
  CampoFormatado := Campo.FormatarNomeCampo;
  FMemo.EscreverTexto('Campo original: ' + Campo);
  FMemo.EscreverTexto('Campo formatado: ' + CampoFormatado);
  
  FMemo.EscreverTexto('');
end;

procedure TExemplo.ExemplosMemoHelper;
begin
  FMemo.EscreverTexto('=== Exemplos TMemoUtilsHelper ===');
  
  // Este próprio método já demonstra o uso do helper
  FMemo.EscreverTexto('Esta linha foi escrita usando o helper TMemoUtilsHelper.EscreverTexto');
  FMemo.EscreverTexto('O helper automaticamente adiciona a linha e processa mensagens');
  
  FMemo.EscreverTexto('');
end;

procedure TExemplo.ExemplosUtilsGerais;
var
  Cabecalho: string;
begin
  FMemo.EscreverTexto('=== Exemplos TDatabaseUtils ===');
  
  // Cabeçalho padrão para units
  Cabecalho := TDatabaseUtils.GetCabecalhoUnit;
  FMemo.EscreverTexto('Cabeçalho gerado:');
  FMemo.EscreverTexto(Cabecalho);
end;

end.
