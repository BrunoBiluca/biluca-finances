# Proposal

## Why

O aplicativo ainda não possui o módulo de investimentos, descrito em `openspec/sources/investimentos-module/Descrição inicial.md` e ilustrado pelos protótipos `relatório-de-investimentos.html` e `controle-de-investimentos.html`. Hoje as funcionalidades de contabilidade vivem todas sob o domínio `accountability`, e não há como registrar patrimônio investido, acompanhar sua evolução mensal nem gerir ativos e entradas de forma manual. Este módulo é o primeiro domínio independente da contabilidade e, por isso, precisa nascer isolado, seguindo o visual já implementado e com cores, tipografia e espaçamentos centralizados no sistema de temas.

## What Changes

- Cria o domínio de investimentos com persistência em SQLite, isolado das funcionalidades de contabilidade (`accountability`), com modelos, serviços, blocs e páginas próprios.
- Cria a página **Controle de Investimentos** para gerenciar ativos (criar ativo, selecionar abas por estado, listar ativos em cards com valor atual em destaque e rendimentos de 1, 3 e 12 meses, consultar/inserir entradas por um botão explícito e criar entradas em lote); a modal de histórico permite editar entradas existentes e removê-las mediante confirmação. A etiqueta de estado aparece no canto superior direito, o botão de edição do ativo fica imediatamente à esquerda de "Ver entradas" e o card não é clicável.
- Cria a página **Relatório de Investimentos** com filtro de período (últimos 12 meses, anos individuais, últimos 5 anos e tempo máximo), iniciando a série dos últimos 12 meses no primeiro mês da janela que contenha entradas e omitindo os meses vazios anteriores; inclui gráfico de barras da evolução patrimonial mensal, cards consolidados com a média percentual das relações mensais disponíveis e visão por categoria com donut, um gráfico de linhas unificado com uma série percentual mensal por ativo e tooltip temático que identifica o ativo e o rendimento, tabelas e visão por mês específico. As taxas mensais de crescimento usam como base o patrimônio bruto anterior ajustado pelas entradas e retiradas do mês, sem contar essas movimentações como rendimento; o crescimento consolidado do período e por ativo compõe as relações mensais disponíveis. Na visão mensal, mantém o donut de proporção e o gráfico de linhas combinado por categoria; o gráfico mostra os meses calendário selecionado e anterior, com os rendimentos percentuais disponíveis para cada ativo em ambos. O donut e a tabela continuam representando apenas o mês selecionado, e taxas indisponíveis não geram pontos artificiais.
- Adiciona as duas páginas ao menu lateral e às rotas, mantendo a navegação compartilhada existente e organizando os itens na ordem e nas seções definidas para a barra lateral.
- Adiciona ao sistema de temas os tokens de cor, tipografia e espaçamento necessários às novas telas, em vez de valores fixos nos widgets, para permitir trocas futuras de tema.
- Modela as entidades **Ativo** e **Entrada** com as regras de negócio da descrição (categorias gerenciadas pela pessoa usuária, entradas manuais, aporte calculado e uso da entrada mais tardia do mês nas métricas).
- Cobre as regras de negócio de cálculo de patrimônio, rendimento, relação de crescimento (com base ajustada pelas movimentações mensais e composição de taxas), aporte e proventos com testes unitários, incluindo a comparação dos valores de referência e final usados no rendimento dos cards de ativos.

## Capabilities

### New Capabilities

- `investments-ledger`: gerenciamento de ativos e entradas de investimento (Controle de Investimentos), incluindo criação de ativos, abas por estado, listagem em cards, consulta, inserção, edição e remoção de entradas e criação de entradas em lote.
- `investments-reports`: acompanhamento do patrimônio investido (Relatório de Investimentos), incluindo filtro de período, evolução patrimonial mensal, cards consolidados, visão por categoria e visão por mês específico.

### Modified Capabilities

- `app-navigation`: define a ordem dos itens da barra lateral, os rótulos das seções Contabilidade e Investimentos e a divisão visual entre elas.

## Impact

- `lib/core/investments/` (novo domínio: modelos `Asset`/`Entry`, repositório, blocs, validadores e serviços de métricas).
- `lib/integrations/sqlite/` (novas implementações SQLite do repositório e dos serviços de relatório, e novas migrações em `db_provider.dart`).
- `lib/app/investments_control/` e `lib/app/investments_report/` (novas páginas, widgets e modais).
- `lib/app/themes/` (novos tokens de cor, tipografia e espaçamento em `AppColors` e nos temas claro/escuro).
- `lib/app/routes.dart` e `lib/app/app_layout/sidebar/sidebar.dart` (novas rotas e itens de menu, organizados na ordem e nas seções especificadas).
- `lib/di_container.dart` (registro das novas dependências).
- `test/` (testes unitários de regras de negócio e de serviço, e testes de widget das novas páginas).
- Sem mudança de contrato de publicação.
