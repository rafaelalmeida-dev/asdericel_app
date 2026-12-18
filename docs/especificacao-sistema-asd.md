# Especificação funcional — Sistema ASD

## 1. Objetivo

Desenvolver no sistema uma gestão centralizada de usuários, associados, atletas,
modalidades, vínculos, fichas e relatórios.

Esta especificação deriva das demandas registradas na planilha
`SISTEMA ASD.xlsx`.

## 2. Perfis e permissões

### 2.1 Administrador

- Deve ter acesso total ao sistema.
- Pode cadastrar, editar, desativar e excluir dados conforme as regras.
- Pode gerenciar usuários, permissões e tabelas de referência.
- Pode gerar todas as fichas e relatórios.

### 2.2 Coordenador/Técnico

- Pode consultar associados e acessar dados de atletas.
- Pode gerenciar vínculos relacionados às modalidades sob sua responsabilidade.
- Não pode alterar configurações administrativas, usuários ou relatórios restritos.

### 2.3 Externo

- Deve ter acesso limitado aos dados destinados à publicação no site.
- Não pode alterar dados administrativos.
- Só pode visualizar dados explicitamente autorizados para publicação.

### 2.4 Requisitos de segurança

- A senha deve poder ser exibida ou ocultada em telas autorizadas.
- A senha deve continuar armazenada por meio seguro.
- Alterações devem registrar o usuário responsável.
- Usuários externos não podem acessar dados internos sem permissão.

## 3. Associados

### 3.1 Tipos

- Sócio fundador.
- Sócio efetivo.
- Sócio contribuinte.
- Sócio honorário.

### 3.2 Funcionalidades

- Cadastro, consulta, edição e desativação.
- Pesquisa por nome ou CPF.
- Filtro por tipo de associado.
- Evitar CPF duplicado.
- Validar CPF e WhatsApp.
- Registrar automaticamente a data ou o ano do cadastro.
- Retornar o histórico de alterações.

### 3.3 Campos comuns

- Nome.
- CPF.
- WhatsApp.
- Estado civil.
- Tipo de associado.
- Data de cadastro.
- Situação do cadastro.

## 4. Estado civil

Opções disponíveis:

- Solteiro(a).
- Casado(a).
- Divorciado(a).
- Viúvo(a).
- Separado(a).

O campo deve ser carregado por uma tabela referencial e não por texto fixo.
Administradores devem poder cadastrar e desativar opções.

## 5. Cadastros gerais

- Incluir campo de WhatsApp.
- Validar o formato do telefone.
- Registrar automaticamente a data ou ano do cadastro.
- Permitir consultar a data de cadastro em filtros e relatórios.
- Remover campos sem embasamento legal ou sem utilização definida.
- Confirmar quais campos atuais deverão ser removidos antes da implementação.
- Remover o cadastro específico de dirigente.
- Considerar dirigente e técnico como funções exercidas por um associado ou atleta,
  não como um cadastro independente.

## 6. Gerenciamento de vínculos

Criar uma aba chamada **Gerenciamento de Vínculos** no menu lateral.

### 6.1 Pesquisa

- Pesquisa por nome.
- Pesquisa por CPF.
- Resultado deve identificar o associado ou atleta e seus vínculos atuais.

### 6.2 Dados do vínculo

Cada vínculo deve conter:

- Pessoa vinculada.
- Modalidade.
- Categoria.
- Sexo.
- Função.
- Situação federada.
- Dados de federação.
- Data de início.
- Data de término, opcional.
- Situação do vínculo.

### 6.3 Regras

- Uma pessoa pode ter vários vínculos.
- Uma pessoa pode participar de várias modalidades.
- Uma pessoa pode participar de várias categorias.
- Uma pessoa pode ter funções diferentes em modalidades distintas.
- O vínculo federado deve registrar os dados exigidos pela federação.
- Modalidade, categoria, sexo e função devem ser campos referenciais.
- Vínculos encerrados devem permanecer disponíveis no histórico.

## 7. Funções de vínculo

Criar uma tabela referencial com, inicialmente:

- Atleta.
- Técnico.
- Auxiliar técnico.
- Massagista.
- Apoio.
- Fisioterapeuta.

O administrador deve poder incluir ou desativar outras funções.

## 8. Ficha do atleta

### 8.1 Operação

- Disponibilizar opção **Gerar ficha** no cadastro do atleta.
- Gerar uma ficha contendo os dados cadastrais e os vínculos do atleta.
- Disponibilizar visualização antes da impressão.
- Permitir download em PDF.
- Permitir impressão para assinatura.
- Registrar a emissão da ficha.

### 8.2 Validações

- Não permitir a geração de ficha incompleta.
- Informar os campos pendentes.
- Garantir legibilidade em impressora comum.
- Adaptar a ficha para visualização em computador e celular.

## 9. Relatórios

Criar uma aba chamada **Relatórios** com filtros e exportação.

### 9.1 Relação geral de associados

- Código.
- Nome.
- CPF.
- Tipo de associado.
- WhatsApp.
- Estado civil.
- Data de cadastro.
- Situação.

### 9.2 Relação de atletas e técnicos por categoria

- Pessoa.
- CPF.
- Modalidade.
- Categoria.
- Sexo.
- Função.
- Situação federada.
- Situação do vínculo.

### 9.3 Filtros

- Nome.
- CPF.
- Tipo de associado.
- Modalidade.
- Categoria.
- Sexo.
- Função.
- Situação federada.
- Data de cadastro.
- Situação do registro.
- Período de início e término do vínculo.

### 9.4 Exportações

- PDF.
- Excel.
- Exportar somente os registros filtrados.
- Cabeçalhos identificados.
- Nome do relatório e data da emissão.
- Layout adequado para impressão.

## 10. Integridade e auditoria

- Impedir registros duplicados por CPF.
- Validar campos obrigatórios.
- Excluir registros somente por usuários autorizados.
- Preferir desativação de registros em vez de exclusão física.
- Registrar usuário, data e hora das alterações.
- Permitir consultar o histórico das alterações.
- Corrigir ou migrar dados antigos antes da implementação, quando necessário.
- Garantir que dados públicos sejam explicitamente autorizados.

## 11. Critérios de aceitação

- O administrador pode cadastrar os perfis de usuário definidos.
- A opção de visualizar senha funciona corretamente conforme a permissão.
- Os tipos de sócio podem ser cadastrados e filtrados.
- Estado civil funciona por tabela referencial.
- WhatsApp e data de cadastro são registrados corretamente.
- Um atleta pode ser vinculado a várias modalidades e categorias.
- Uma pessoa pode ter funções diferentes em modalidades diferentes.
- A ficha pode ser gerada, visualizada, impressa e exportada em PDF.
- Os relatórios podem ser filtrados e exportados em PDF e Excel.
- O sistema funciona em computador e celular.
- Dados sem permissão não ficam disponíveis para usuários externos.

## 12. Pontos pendentes

- Quais campos exatos devem ser removidos do cadastro de atleta.
- Quais dados podem ser publicados no site.
- Quais campos serão obrigatórios em cada cadastro.
- Quem poderá solicitar ou autorizar desativação de registros.
- Quais campos devem aparecer na ficha.
- Qual entidade ou padrão será usado para os dados federados.

