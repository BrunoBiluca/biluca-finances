# Tasks

## 1. Temas e modelos de domínio

- [x] 1.1 Estender `AppColors` com os tokens semânticos do módulo (séries do donut/linha, cor e gradiente da barra de patrimônio) e criar o `ThemeExtension` de métricas `AppSpacing`, preenchendo os três temas e o `AppColors.fallback`; verificar com `flutter analyze` e `flutter test test/app/themes/`
- [x] 1.2 Criar os modelos `Asset`, `InvestmentCategory` e `Entry` em `lib/core/investments/models/` com `toMap`/`fromMap` e as propriedades da descrição; verificar com `flutter analyze` e `flutter test test/core/investments/`

## 2. Persistência e repositório

- [x] 2.1 Adicionar as migrações aditivas `investment_assets`, `investment_categories` e `investment_entries` em `DBProvider.migrationsSQL`; verificar com `flutter test test/integrations/sqlite/db_provider_migration_test.dart`
- [x] 2.2 Estender a interface `InvestmentsRepo` em `lib/core/investments/services/` com operações para atualizar e remover uma entrada existente, preservando sua identidade e ativo associado; verificar com `flutter analyze`
- [x] 2.3 Estender `SQLiteInvestmentsRepo` em `lib/integrations/sqlite/` e o fake usado pelos testes com atualização e remoção de entradas; verificar com `flutter test test/integrations/sqlite/investments_repo_test.dart`
- [x] 2.4 Registrar as novas dependências em `lib/di_container.dart`; verificar com `flutter analyze`

## 3. Regras de negócio e métricas

- [x] 3.1 Criar o serviço puro de relatório em `lib/core/investments/services/` com as fórmulas de patrimônio mensal pela entrada mais tardia, relação com o mês anterior, rendimento, consolidados do período e do mês e rendimento do investimento; verificar com `flutter test test/core/investments/investment_report_service_test.dart`
- [x] 3.2 Criar validações de negócio para o lote (valores obrigatórios e provento condicionado ao ativo) e para o aporte do ativo; verificar com `flutter test test/core/investments/`

## 4. Controle de investimentos

- [x] 4.1 Adicionar as rotas `/investments-report` e `/investments-control` em `lib/app/routes.dart` e os itens no menu lateral; verificar com `flutter test test/app/app_layout/sidebar/sidebar_test.dart`
- [x] 4.2 Criar `InvestmentsControlBloc` com estados e eventos para abas, listagem e ações de criar ativo, criar lote e adicionar entrada; verificar com `flutter test test/app/investments_control/investments_control_bloc_test.dart`
- [x] 4.3 Criar a página de controle com as três abas (padrão ativos) e os cards com nome, categoria, vencimento, estado, última entrada e rendimentos de 3 e 12 meses; verificar com `flutter test test/app/investments_control/investments_control_page_test.dart`
- [x] 4.4 Criar o formulário de criação de ativo com seleção/criação de categoria, vencimento, estado e proventos; verificar com `flutter test test/app/investments_control/`
- [x] 4.5 Criar a modal de criação de entradas em lote com a tabela de ativos ativos, campos automáticos/obrigatórios/condicionais e salvamento habilitado apenas com todos os valores obrigatórios; verificar com `flutter test test/app/investments_control/`
- [x] 4.6 Criar a modal de entradas de um ativo com a lista de entradas e o botão de adicionar nova entrada; verificar com `flutter test test/app/investments_control/`
- [x] 4.7 Adicionar à modal de histórico ações para editar e remover cada entrada, incluindo formulário preenchido, confirmação antes da remoção, atualização do BLoC e testes de persistência e interface; verificar com `flutter test test/app/investments_control/`

## 5. Relatório de investimentos

- [x] 5.1 Criar `InvestmentsReportBloc` e os estados de carregamento do relatório por período e por mês; verificar com `flutter test test/app/investments_report/`
- [x] 5.2 Criar a página de relatório com o filtro de período (últimos 12 meses padrão, anos, 5 anos e tempo máximo); verificar com `flutter test test/app/investments_report/investments_report_page_test.dart`
- [x] 5.3 Criar o gráfico de barras da evolução patrimonial mensal com tooltip de patrimônio total bruto, relação com o mês anterior e rendimento do mês; verificar com `flutter test test/app/investments_report/`
- [x] 5.4 Criar os cards consolidados do período com total de patrimônio, rendimento, relação de crescimento, investido, retirado, aporte e proventos; verificar com `flutter test test/app/investments_report/`
- [x] 5.5 Criar a visão por categoria com donut, visualização de rendimentos mensais por ativo e tabela de resumo do período; verificar com `flutter test test/app/investments_report/`
- [x] 5.6 Criar a visão de mês específico com os cards do mês e as tabelas por categoria; verificar com `flutter test test/app/investments_report/`
- [x] 5.7 Ajustar `InvestmentReportService.monthsFor` para que o período dos últimos 12 meses comece no primeiro mês da janela com entradas, omitindo os meses vazios anteriores e mantendo os meses seguintes até o atual; preservar o tratamento existente quando a janela não tiver entradas e cobrir os casos em `test/core/investments/investment_report_service_test.dart`
- [x] 5.8 Remover o dropdown de seleção de mês de `InvestmentsReportPage` e garantir que a visão mensal seja acessível somente pela seleção da barra correspondente no gráfico; cobrir a ausência do dropdown e a seleção pelo gráfico em `test/app/investments_report/investments_report_page_test.dart`
- [x] 5.9 Atualizar o rendimento mensal do relatório para subtrair o patrimônio total bruto de referência do mês calendário anterior do valor considerado do mês atual, mantendo os proventos do mês; cobrir aportes, retiradas e proventos em `test/core/investments/investment_report_service_test.dart`
- [x] 5.10 Atualizar os totais de patrimônio exibidos: barras, visão mensal e resumo do período pelo patrimônio bruto do mês correspondente, usando no resumo o último mês do período selecionado sem carregar valores de meses anteriores; manter valores brutos sem ajustes de aporte/retirada e cobrir os cenários em `test/core/investments/investment_report_service_test.dart`
- [x] 5.11 Adicionar às tabelas de categoria as colunas valor adicionado, valor removido e data da atualização; agregar valores no período ou mês exibido e mostrar a entrada mais recente que define o valor atual; cobrir agregações em testes do serviço e presença das colunas em `test/app/investments_report/`
- [x] 5.12 Atualizar a relação percentual mensal para comparar o valor considerado do mês atual com o patrimônio total bruto do mês calendário anterior; manter a relação de crescimento consolidada do período baseada nos valores considerados do primeiro e último mês; cobrir mês anterior indisponível e patrimônio bruto anterior zero em `test/core/investments/investment_report_service_test.dart`
- [x] 5.13 Formatar os percentuais de crescimento mensal, consolidado do período e por investimento no relatório com pelo menos duas casas decimais, respeitando a localidade e preservando o sinal; cobrir valores positivos, negativos e zeros finais em testes de widget em `test/app/investments_report/`
- [x] 5.14 Adicionar aos cards do período a média percentual das relações mensais disponíveis imediatamente após a relação de crescimento; meses sem entradas contribuem com zero, mas só meses com entradas e relação disponível entram no divisor; cobrir o exemplo de 1,5% e ausência de relações em `test/core/investments/investment_report_service_test.dart` e `test/app/investments_report/`
- [x] 5.15 Consolidar em um único gráfico de linhas por categoria as séries mensais de todos os ativos, exibindo o rendimento percentual mensal como rendimento monetário dividido pelo valor considerado de referência; omitir pontos sem entrada ou referência válida e cobrir fórmula e visualização combinada em testes do serviço e de widget em `test/core/investments/investment_report_service_test.dart` e `test/app/investments_report/`
- [x] 5.16 Adicionar tooltip interativo temático ao gráfico combinado para identificar o ativo e exibir o rendimento percentual mensal do ponto, sem repetir o mês mostrado no eixo e com sinal e pelo menos duas casas decimais; cobrir interação e conteúdo em testes em `test/app/investments_report/`
- [x] 5.17 Expor no relatório mensal por categoria o rendimento percentual mensal pela mesma fórmula e critérios de referência do gráfico por período; manter o donut com as proporções dos valores do mês e um gráfico de linhas combinado por categoria, exibindo um ponto por ativo com taxa disponível mesmo quando há apenas um mês selecionado; preservar a indicação de indisponibilidade sem inventar pontos e cobrir serviço, visualização e tooltip em `test/core/investments/investment_report_service_test.dart` e `test/app/investments_report/`
- [x] 5.18 Ampliar o gráfico de linhas da visão mensal para exibir o mês calendário imediatamente anterior e o mês selecionado, incluindo o mês anterior mesmo fora do período filtrado; disponibilizar as taxas de cada mês pela fórmula e critérios de referência existentes, manter donut e tabela limitados ao mês selecionado e omitir pontos sem taxa válida; cobrir eixo, pontos, tooltip e indisponibilidade em `test/app/investments_report/`
- [ ] 5.19 Atualizar as relações percentuais mensais e por ativo para dividir o crescimento monetário pela base de capital (patrimônio bruto anterior mais valores adicionados menos valores removidos no mês); compor as relações consolidadas do período e dos ativos a partir das taxas mensais disponíveis e manter a média baseada nas relações ajustadas; cobrir o exemplo de patrimônio anterior 9, aporte 1 e valor final 11 (10%), retiradas, bases não positivas e composição de 10% com 5% (15,5%) em `test/core/investments/investment_report_service_test.dart` e `test/app/investments_report/`

## 6. Integração e verificação

- [x] 6.1 Rodar `flutter analyze` com zero problemas, corrigindo qualquer aviso introduzido pela mudança
- [x] 6.2 Rodar `flutter test` completo com a suíte verde, confirmando que nenhuma mudança regrediu o comportamento existente

## 7. Navegação lateral

- [x] 7.1 Reorganizar a barra lateral na ordem especificada, adicionar os rótulos não navegáveis Contabilidade e Investimentos e a divisão visual entre as seções; verificar com `flutter test test/app/app_layout/sidebar/sidebar_test.dart`

## 8. Revisão dos cards de controle

- [x] 8.1 Atualizar o resumo e o serviço de métricas dos ativos para expor o valor da entrada mais recente e calcular os rendimentos do mês anterior e dos últimos 3 e 12 meses pela diferença entre valores de referência e final, somando os proventos do intervalo; exigir uma entrada no mês calendário imediatamente anterior para o rendimento do mês anterior e indicar indisponível quando não houver, sem recorrer a meses mais antigos; manter indisponível quando faltar referência para os outros períodos e cobrir datas, lacunas mensais, aportes, retiradas e proventos com testes em `test/core/investments/investment_report_service_test.dart`
- [x] 8.2 Atualizar os cards para destacar o valor atual, posicionar a etiqueta de estado no canto superior direito e colocar o botão "Editar" imediatamente à esquerda do botão "Ver entradas"; verificar os posicionamentos e comportamentos em `test/app/investments_control/investments_control_page_test.dart`

## Workflow follow-up

- Arquivar a mudança após concluir todas as tarefas e revisar os artefatos.
