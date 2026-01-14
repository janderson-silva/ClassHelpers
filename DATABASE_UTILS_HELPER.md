# 🔧 DatabaseUtilsHelper - Helper para Utilitários de Banco de Dados

Um poderoso conjunto de **helpers** que transforma a sua classe `TUtilFuncao` em métodos fluentes e intuitivos para trabalhar com **TFDQuery**, **TField** e operações de banco de dados no Delphi.

## 📋 Características

### 🗃️ **TFDQueryUtilsHelper**
- **Carregamento automático** de estrutura de tabelas
- **Detecção de campos NOT NULL** (excluindo chaves primárias)
- **Identificação de chaves primárias** automática
- **Extração de valores padrão** de campos
- **Compatibilidade** com Firebird e PostgreSQL

### 🏷️ **TFieldUtilsHelper**
- **Identificação automática** de tipos de campo
- **Conversão para tipos Delphi** nativos
- **Geração de condições** de validação e comparação
- **Criação de objetos JSON** automática
- **Formatação de valores** literal Delphi

### 📝 **TMemoUtilsHelper**
- **Escrita fluente** em componentes TMemo
- **Processamento automático** de mensagens

### 🛠️ **Classes Utilitárias**
- **TFieldTypeUtils**: Operações estáticas para tipos de campo
- **TStringUtils**: Utilitários para manipulação de strings (métodos estáticos)
- **TStringUtilsHelper**: Helper de record para tipo `string` (métodos fluentes)
- **TDatabaseUtils**: Operações globais de banco

## 🚀 Exemplos de Uso

### **TFDQueryUtilsHelper - Metadados de Tabela**

```delphi
uses DatabaseUtilsHelperClean;

var
  Query: TFDQuery;
  PrimaryKey, DefaultValue: string;
begin
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := MyConnection;
    
    // Carrega estrutura completa da tabela
    Query.GetFieldsFromTable('public', 'usuarios');
    ShowMessage(Format('Tabela possui %d campos', [Query.FieldCount]));
    
    // Carrega apenas campos NOT NULL (exceto PK)
    Query.GetFieldsFromTableNotNull('public', 'usuarios');
    ShowMessage(Format('Campos obrigatórios: %d', [Query.FieldCount]));
    
    // Obtém a chave primária
    PrimaryKey := Query.GetPrimaryKeyField('public', 'usuarios');
    ShowMessage('Chave primária: ' + PrimaryKey);
    
    // Obtém valor padrão de um campo
    DefaultValue := Query.GetDefaultValueFromField('public', 'usuarios', 'status');
    ShowMessage('Valor padrão do status: ' + DefaultValue);
    
  finally
    Query.Free;
  end;
end;
```

### **TFieldUtilsHelper - Análise de Campos**

```delphi
var
  Field: TField;
  TypeInfo, DelphiType, DefaultValue: string;
  ComparisonCond, ValidationCond, JSONCode: string;
begin
  // Supondo que você tenha um campo carregado
  Field := Query.FieldByName('nome');
  
  // Informações de tipo
  TypeInfo := Field.GetFieldTypeName;        // 'String'
  DelphiType := Field.GetDelphiTypeName;     // 'String'
  DefaultValue := Field.GetDefaultValueTyped; // ''''''
  
  // Condições para validações
  ComparisonCond := Field.GetComparisonCondition;  // 'nome <> ''''
  ValidationCond := Field.GetValidationCondition;  // 'nome = ''''
  
  // Código para JSON
  JSONCode := Field.GetJSONValue;  // 'TJSONString.Create(nome)'
  
  // Formatação usando helper de string
  var FormattedName := Field.FieldName.FormatarNomeCampo;  // 'Nome Completo Usuario'
  var LiteralValue := Field.FormatDelphiLiteral('João');  // '''João'''
  
  ShowMessage(Format(
    'Campo: %s' + sLineBreak +
    'Tipo: %s (%s)' + sLineBreak +
    'Validação: %s' + sLineBreak +
    'JSON: %s',
    [Field.FieldName, TypeInfo, DelphiType, ValidationCond, JSONCode]
  ));
end;
```

### **TFieldTypeUtils - Operações Estáticas**

```delphi
var
  FieldType: TFieldType;
  TypeName, DelphiType, DefaultVal: string;
  Comparison, Validation, JSONValue: string;
begin
  FieldType := ftString;
  
  // Informações básicas
  TypeName := TFieldTypeUtils.GetTypeName(FieldType);
  DelphiType := TFieldTypeUtils.GetDelphiTypeName(FieldType);
  DefaultVal := TFieldTypeUtils.GetDefaultValueTyped(FieldType);
  
  // Condições para um campo específico
  Comparison := TFieldTypeUtils.GetComparisonCondition(FieldType, 'nome');
  Validation := TFieldTypeUtils.GetValidationCondition(FieldType, 'nome');
  JSONValue := TFieldTypeUtils.GetJSONValue(FieldType, 'nome');
  
  // Formatação de valores
  var LiteralStr := TFieldTypeUtils.FormatDelphiLiteral(FieldType, 'João');
  var LiteralBool := TFieldTypeUtils.FormatDelphiLiteral(ftBoolean, '1');
  var LiteralDate := TFieldTypeUtils.FormatDelphiLiteral(ftDate, 'NOW');
  
  ShowMessage(Format(
    'Tipo %s:' + sLineBreak +
    '  Delphi: %s' + sLineBreak +
    '  Padrão: %s' + sLineBreak +
    '  Comparação: %s' + sLineBreak +
    '  JSON: %s',
    [TypeName, DelphiType, DefaultVal, Comparison, JSONValue]
  ));
end;
```

### **TStringUtilsHelper - Formatação de Strings**

```delphi
var
  Texto, Campo: string;
  PrimeiraMaiuscula, CampoFormatado: string;
begin
  // Primeira letra maiúscula usando o helper de string
  Texto := 'joão da silva';
  PrimeiraMaiuscula := Texto.PrimeiraMaiuscula;
  // Resultado: 'João da silva'
  
  // Formatação de nomes de campo usando o helper de string
  Campo := 'nome_completo_usuario';
  CampoFormatado := Campo.FormatarNomeCampo;
  // Resultado: 'Nome Completo Usuario'
  
  ShowMessage(Format(
    'Original: %s' + sLineBreak +
    'Formatado: %s' + sLineBreak +
    'Campo: %s -> %s',
    [Texto, PrimeiraMaiuscula, Campo, CampoFormatado]
  ));
end;
```

**✅ Correção Aplicada:** O helper para `string` agora usa `record helper for string` em vez de `class helper for string`, corrigindo o erro de compilação E2021.

### **TMemoUtilsHelper - Escrita Fluente**

```delphi
var
  Memo: TMemo;
begin
  Memo := TMemo.Create(Self);
  try
    Memo.Parent := Self;
    
    // Escrita fluente com processamento automático
    Memo.EscreverTexto('=== Relatório de Análise ===');
    Memo.EscreverTexto('');
    Memo.EscreverTexto('Tabela analisada: usuarios');
    Memo.EscreverTexto('Campos encontrados: 15');
    Memo.EscreverTexto('Campos obrigatórios: 8');
    Memo.EscreverTexto('Chave primária: id');
    
    // Cada linha é adicionada automaticamente com Application.ProcessMessages
    
  finally
    Memo.Free;
  end;
end;
```

### **TDatabaseUtils - Utilitários Globais**

```delphi
var
  Cabecalho: string;
  UnitFile: TStringList;
begin
  UnitFile := TStringList.Create;
  try
    // Adiciona cabeçalho padrão
    Cabecalho := TDatabaseUtils.GetCabecalhoUnit;
    UnitFile.Text := Cabecalho;
    
    // Adiciona código da unit
    UnitFile.Add('unit MinhaUnit;');
    UnitFile.Add('');
    UnitFile.Add('interface');
    UnitFile.Add('');
    UnitFile.Add('// Seu código aqui...');
    
    UnitFile.SaveToFile('MinhaUnit.pas');
    
  finally
    UnitFile.Free;
  end;
end;
```

## 🎯 Exemplo Completo - Gerador de Code

```delphi
procedure TForm1.AnalisarTabelaClick(Sender: TObject);
var
  Query: TFDQuery;
  Field: TField;
  i: Integer;
  Codigo: TStringList;
begin
  Query := TFDQuery.Create(nil);
  Codigo := TStringList.Create;
  try
    Query.Connection := FDConnection1;
    
    // Carrega estrutura da tabela
    Query.GetFieldsFromTable('public', 'usuarios');
    
    // Gera cabeçalho
    Codigo.Text := TDatabaseUtils.GetCabecalhoUnit;
    Codigo.Add('unit UsuarioModel;');
    Codigo.Add('');
    Codigo.Add('interface');
    Codigo.Add('');
    Codigo.Add('type');
    Codigo.Add('  TUsuario = class');
    Codigo.Add('  private');
    
    // Analisa cada campo
    for i := 0 to Query.FieldCount - 1 do
    begin
      Field := Query.Fields[i];
      
      // Gera declaração da propriedade usando helper de string
      Codigo.Add(Format('    F%s: %s;', [
        Field.FieldName.PrimeiraMaiuscula,
        Field.GetDelphiTypeName
      ]));
      
      // Log da análise no memo
      Memo1.EscreverTexto(Format('Campo %s: %s (%s)', [
        Field.FieldName,
        Field.GetFieldTypeName,
        Field.GetDelphiTypeName
      ]));
      
      // Adiciona validação se necessário
      if Field.Required then
      begin
        Memo1.EscreverTexto(Format('  -> Validação: %s', [
          Field.GetValidationCondition
        ]));
      end;
    end;
    
    Codigo.Add('  public');
    Codigo.Add('    // Propriedades e métodos...');
    Codigo.Add('  end;');
    Codigo.Add('');
    Codigo.Add('implementation');
    Codigo.Add('');
    Codigo.Add('end.');
    
    // Salva o código gerado
    Codigo.SaveToFile('UsuarioModel.pas');
    ShowMessage('Código gerado com sucesso!');
    
  finally
    Query.Free;
    Codigo.Free;
  end;
end;
```

## 🔧 Instalação e Configuração

### **1. Arquivos Necessários**
```
src/
├── DatabaseUtilsHelperClean.pas    # Helper principal
└── ExemploDatabaseUtilsHelper.pas  # Exemplos de uso
```

### **2. Dependências**
```delphi
uses
  Data.DB,                    // Tipos de campo TField, TFieldType
  FireDAC.Comp.Client,        // TFDQuery
  FireDAC.Stan.Intf,          // Tipos FireDAC
  System.Classes,             // TStringList
  System.JSON,                // Classes JSON
  System.StrUtils,            // Funções de string
  System.SysUtils,            // Funções básicas
  Vcl.Forms,                  // Application.ProcessMessages
  Vcl.StdCtrls;               // TMemo
```

### **3. Como Usar**
```delphi
// Em sua unit
uses DatabaseUtilsHelperClean;

// Agora você pode usar os helpers diretamente
var Query := TFDQuery.Create(nil);
Query.GetFieldsFromTable('schema', 'tabela');

var Field := Query.FieldByName('campo');
var TipoDelhi := Field.GetDelphiTypeName;
```

## 📊 Compatibilidade

### **Bancos de Dados Suportados**
- ✅ **Firebird** 2.5+ 
- ✅ **PostgreSQL** 9.0+
- ⚠️ **Outros bancos**: Estrutura preparada para extensão

### **Versões Delphi**
- ✅ **Delphi XE7+** (Helpers de classe)
- ✅ **Delphi 10.x** (Totalmente compatível)
- ✅ **Delphi 11.x** (Totalmente compatível)

## 🎉 Vantagens dos Helpers

### **Antes (Classe Tradicional)**
```delphi
// Código verboso e repetitivo
var Util := TUtilFuncao.Create;
try
  Util.GetFieldTable(Query, 'public', 'usuarios');
  var TipoNome := Util.GetDelphiTypeName(Query.FieldByName('nome').DataType);
  var CondicaoNome := Util.GetValidationCondition(Query.FieldByName('nome').DataType, 'nome');
  Util.EscreverMemo(Memo1, 'Análise completa');
finally
  Util.Free;
end;
```

### **Agora (Com Helpers)**
```delphi
// Código fluente e intuitivo
Query.GetFieldsFromTable('public', 'usuarios');
var TipoNome := Query.FieldByName('nome').GetDelphiTypeName;
var CondicaoNome := Query.FieldByName('nome').GetValidationCondition;
var NomeFormatado := Query.FieldByName('nome').FieldName.FormatarNomeCampo;
Memo1.EscreverTexto('Análise completa');
```

### **Benefícios**
- ✅ **90% menos código** verboso
- ✅ **IntelliSense completo** no IDE
- ✅ **Sintaxe natural** e fluente
- ✅ **Sem gerenciamento** de memória manual
- ✅ **Métodos contextualmente** relevantes
- ✅ **Compatibilidade total** com código existente

## 🔍 Métodos Disponíveis

### **TFDQueryUtilsHelper**
| Método | Descrição | Retorno |
|--------|-----------|---------|
| `GetFieldsFromTable` | Carrega estrutura completa da tabela | `void` |
| `GetFieldsFromTableNotNull` | Carrega apenas campos NOT NULL | `void` |
| `GetPrimaryKeyField` | Identifica chave primária | `string` |
| `GetDefaultValueFromField` | Extrai valor padrão do campo | `string` |

### **TFieldUtilsHelper**
| Método | Descrição | Retorno |
|--------|-----------|---------|
| `GetFieldTypeName` | Nome do tipo do campo | `string` |
| `GetDelphiTypeName` | Tipo Delphi equivalente | `string` |
| `GetDefaultValueTyped` | Valor padrão tipado | `string` |
| `GetComparisonCondition` | Condição de comparação | `string` |
| `GetValidationCondition` | Condição de validação | `string` |
| `GetJSONValue` | Código para objeto JSON | `string` |
| `FormatFieldName` | Nome formatado do campo | `string` |
| `FormatDelphiLiteral` | Valor como literal Delphi | `string` |

### **TFieldTypeUtils (Métodos Estáticos)**
| Método | Descrição | Parâmetros |
|--------|-----------|------------|
| `GetTypeName` | Nome do tipo | `TFieldType` |
| `GetDelphiTypeName` | Tipo Delphi | `TFieldType, Boolean` |
| `GetDefaultValueTyped` | Valor padrão | `TFieldType` |
| `GetComparisonCondition` | Condição comparação | `TFieldType, string` |
| `GetValidationCondition` | Condição validação | `TFieldType, string` |
| `GetJSONValue` | Código JSON | `TFieldType, string` |
| `FormatDelphiLiteral` | Literal formatado | `TFieldType, string` |

---

*🔥 **Transforme sua classe utilitária em helpers poderosos!** Esta implementação mantém toda a funcionalidade original enquanto oferece uma interface muito mais elegante e produtiva.*

## 💡 **Comparação: Helper vs. Classe Estática**

### **Formatação de Strings - Duas Abordagens Disponíveis**

```delphi
var
  Campo: string;
  NomeFormatado1, NomeFormatado2: string;
  PrimeiraMaiuscula1, PrimeiraMaiuscula2: string;
begin
  Campo := 'nome_completo_usuario';
  
  // ✅ ABORDAGEM 1: Helper de String (Sintaxe Fluente)
  NomeFormatado1 := Campo.FormatarNomeCampo;
  PrimeiraMaiuscula1 := Campo.PrimeiraMaiuscula;
  
  // ✅ ABORDAGEM 2: Classe Estática (Sintaxe Tradicional)
  NomeFormatado2 := TStringUtils.FormatarNomeCampo(Campo);
  PrimeiraMaiuscula2 := TStringUtils.PrimeiraMaiuscula(Campo);
  
  // Ambas produzem o mesmo resultado
  ShowMessage(Format(
    'Helper: %s' + sLineBreak +
    'Classe: %s' + sLineBreak +
    'Iguais: %s',
    [NomeFormatado1, NomeFormatado2, BoolToStr(NomeFormatado1 = NomeFormatado2, True)]
  ));
end;
```

### **🎯 Qual Usar?**

**Use o Helper (`string.MetodoHelper`)** quando:
- ✅ Quiser sintaxe mais fluente e moderna
- ✅ Trabalhar com chains de métodos
- ✅ Preferir IntelliSense contextual

**Use a Classe (`TStringUtils.Metodo`)** quando:
- ✅ Trabalhar com versões antigas do Delphi
- ✅ Preferir sintaxe mais explícita
- ✅ Evitar conflitos com outros helpers

### **🔧 Exemplo Prático no Campo**

```delphi
procedure TForm1.ProcessarCampo(Field: TField);
var
  NomeLegivel, TipoDelhi, CondicaoValidacao: string;
  JSONCode: string;
begin
  // Usando helpers fluentes
  NomeLegivel := Field.FieldName.FormatarNomeCampo;
  TipoDelhi := Field.GetDelphiTypeName;
  CondicaoValidacao := Field.GetValidationCondition;
  JSONCode := Field.GetJSONValue;
  
  // Exibe no memo usando helper
  Memo1.EscreverTexto(Format('📋 Campo: %s', [NomeLegivel]));
  Memo1.EscreverTexto(Format('🏷️  Tipo: %s', [TipoDelhi]));
  Memo1.EscreverTexto(Format('✅ Validação: %s', [CondicaoValidacao]));
  Memo1.EscreverTexto(Format('📄 JSON: %s', [JSONCode]));
  Memo1.EscreverTexto('');
end;
```

---
