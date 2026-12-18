# Tarefas de implementação — Sistema ASD

## Status desta implementação

Implementadas nesta etapa:

- Migração dos campos de associados: tipo de sócio, WhatsApp, data de cadastro e situação.
- Modelo e telas de Gerenciamento de Vínculos.
- Ficha imprimível do atleta.
- Relatórios HTML e exportação CSV.
- Dados referenciais iniciais de perfis, Estado Civil e funções.
- Opção de visualizar senha nos formulários de usuário.

## 1. Usuários e permissões

- [ ] Criar os perfis Administrador, Coordenador/Técnico e Externo.
- [ ] Definir permissões por perfil.
- [ ] Restringir ações administrativas ao Administrador.
- [ ] Restringir dados internos ao perfil Externo.
- [ ] Adicionar opção para visualizar ou ocultar a senha em telas autorizadas.
- [ ] Registrar usuário e data das alterações relevantes.

## 2. Associados

- [ ] Criar o campo Tipo de Sócio.
- [ ] Cadastrar Sócio fundador.
- [ ] Cadastrar Sócio efetivo.
- [ ] Cadastrar Sócio contribuinte.
- [ ] Cadastrar Sócio honorário.
- [ ] Permitir pesquisar associado por nome e CPF.
- [ ] Permitir filtrar associados por tipo.
- [ ] Permitir editar e desativar associados.
- [ ] Impedir CPF duplicado.

## 3. Cadastros gerais

- [ ] Incluir o campo WhatsApp.
- [ ] Validar o formato do WhatsApp.
- [ ] Registrar automaticamente a data ou ano do cadastro.
- [ ] Exibir a data de cadastro nos detalhes e relatórios.
- [ ] Criar ou corrigir a tabela referencial de Estado Civil.
- [ ] Incluir Solteiro(a), Casado(a), Divorciado(a), Viúvo(a) e Separado(a).
- [ ] Permitir manter as opções de Estado Civil no cadastro administrativo.
- [ ] Identificar e remover campos sem embasamento legal.
- [ ] Remover o cadastro específico de dirigente.
- [ ] Confirmar os campos obrigatórios de cada cadastro.

## 4. Gerenciamento de vínculos

- [ ] Criar a aba Gerenciamento de Vínculos no menu lateral.
- [ ] Pesquisar associados e atletas por nome ou CPF.
- [ ] Exibir vínculos atuais no resultado da pesquisa.
- [ ] Criar vínculo entre pessoa e modalidade.
- [ ] Permitir múltiplas modalidades por pessoa.
- [ ] Permitir múltiplas categorias por pessoa.
- [ ] Permitir informar sexo no vínculo.
- [ ] Permitir informar situação federada.
- [ ] Permitir cadastrar os dados da federação.
- [ ] Permitir função diferente em modalidades diferentes.
- [ ] Permitir encerrar ou desativar vínculos.
- [ ] Manter os vínculos encerrados disponíveis no histórico.

## 5. Tabela de funções

- [ ] Criar tabela referencial de funções.
- [ ] Cadastrar Atleta.
- [ ] Cadastrar Técnico.
- [ ] Cadastrar Auxiliar técnico.
- [ ] Cadastrar Massagista.
- [ ] Cadastrar Apoio.
- [ ] Cadastrar Fisioterapeuta.
- [ ] Permitir incluir e desativar novas funções.

## 6. Ficha do atleta

- [ ] Adicionar ação Gerar ficha no cadastro do atleta.
- [ ] Montar ficha com os dados cadastrais.
- [ ] Incluir vínculos de modalidades, categorias e funções.
- [ ] Validar campos obrigatórios antes da geração.
- [ ] Informar campos pendentes ao usuário.
- [ ] Permitir visualização antes da impressão.
- [ ] Permitir download em PDF.
- [ ] Permitir impressão para assinatura.
- [ ] Registrar o histórico de emissão da ficha.
- [ ] Testar o layout em computador e celular.

## 7. Relatórios

- [ ] Criar aba Relatórios no menu lateral.
- [ ] Criar relação geral de associados.
- [ ] Criar relação de atletas e técnicos por categoria.
- [ ] Filtrar por nome.
- [ ] Filtrar por CPF.
- [ ] Filtrar por tipo de associado.
- [ ] Filtrar por modalidade.
- [ ] Filtrar por categoria.
- [ ] Filtrar por sexo.
- [ ] Filtrar por função.
- [ ] Filtrar por situação federada.
- [ ] Filtrar por data de cadastro.
- [ ] Filtrar por situação do registro.
- [ ] Filtrar por período do vínculo.
- [ ] Exportar somente os registros filtrados.
- [ ] Exportar relatório em PDF.
- [ ] Exportar relatório em Excel.
- [ ] Incluir nome do relatório e data de emissão.
- [ ] Validar impressão e legibilidade dos relatórios.

## 8. Integridade dos dados

- [ ] Validar CPF.
- [ ] Validar campos obrigatórios.
- [ ] Impedir CPF duplicado.
- [ ] Preferir desativação a exclusão física.
- [ ] Registrar alterações realizadas nos cadastros.
- [ ] Permitir consulta ao histórico de alterações.
- [ ] Revisar dados existentes antes das migrações.
- [ ] Garantir autorização explícita para dados publicados no site.

## 9. Testes

- [ ] Testar acesso do Administrador.
- [ ] Testar acesso do Coordenador/Técnico.
- [ ] Testar acesso do usuário Externo.
- [ ] Testar visualização e ocultação da senha.
- [ ] Testar cadastro dos tipos de associado.
- [ ] Testar Estado Civil por tabela referencial.
- [ ] Testar vínculo com várias modalidades.
- [ ] Testar vínculo com várias categorias.
- [ ] Testar funções diferentes em modalidades diferentes.
- [ ] Testar ficha em PDF.
- [ ] Testar impressão da ficha.
- [ ] Testar relatório em PDF.
- [ ] Testar relatório em Excel.
- [ ] Testar sistema em computador.
- [ ] Testar sistema em celular.

## 10. Entrega

- [ ] Corrigir erros encontrados nos testes.
- [ ] Documentar operações administrativas.
- [ ] Capacitar os responsáveis pelo uso do sistema.
- [ ] Confirmar decisões pendentes da especificação.
- [ ] Publicar o sistema após aprovação dos responsáveis.

