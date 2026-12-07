# Design

## Context

O projeto é um aplicativo Flutter desktop que persiste dados em SQLite via `sqflite_common_ffi`. A organização segue camadas: `app/` (apresentação), `core/` (regras de negócio, interfaces e estado), `integrations/` (implementações externas, incluindo SQLite) e `common/` (código compartilhado). As dependências são registradas em `di_container.dart` com `GetIt`; o estado de tela usa `flutter_bloc`; a navegação usa `go_router` com rotas declaradas em `lib/app/routes.dart` e itens no menu em `lib/app/app_layout/sidebar/sidebar.dart`. O tema é definido por `ThemeManager` e por `AppColors`, um `ThemeExtension` que centraliza cores semânticas; gráficos usam `fl_chart`. Ver `proposal.md` — Why.

## Goals / Non-Goals

**Goals:**

- Nascer um domínio de investimentos totalmente isolado do domínio de contabilidade, sem importações entre eles.
- Reaproveitar o design system existente (`common/ui`, `AppColors`, temas claro/escuro) e os protótipos HTML como referência visual.
- Centralizar toda cor, tipografia e espaçamento usados pelo módulo no sistema de temas, para viabilizar trocas futuras de tema.
- Centralizar as fórmulas de patrimônio, rendimento, relação de crescimento, aporte e proventos em serviços puros testáveis.
- Persistir ativos, categorias e entradas em SQLite com migrações aditivas e salvamento em lote transacional.

**Non-Goals:**

- Não criar uma página separada de gestão de categorias de investimento; a categoria é criada no formulário do ativo.
- Não importar, editar ou excluir dados de contabilidade a partir do módulo de investimentos.
- Não alterar o schema existente de `accountability` nem o contrato de publicação.
- Não migrar os dados antigos de patrimônio eventualmente presentes em `myDb - old.db`/`myDb2.db`.

## Decisions

### Isolamento do domínio de investimentos

- Criar um domínio próprio em `lib/core/investments/` com modelos (`asset.dart`, `entry.dart`, `investment_category.dart`), repositório (`investments_repo.dart`), blocs e serviços de métricas (`investment_report_service.dart`), e a apresentação em `lib/app/investments_control/` e `lib/app/investments_report/`. As implementações SQLite ficam em `lib/integrations/sqlite/sqlite_investments_repo.dart` e `sqlite_investment_report_service.dart`.
- Nenhum arquivo do domínio de investimentos importa `lib/core/accountability` nem `lib/app/accountability_*`; a única integração com o restante do app é via rotas, menu lateral e `di_container.dart`.
- Justificativa: atende o requisito de isolamento e evita que o novo domínio acople regras de contabilidade; espelha o padrão já usado por `accountability`.
- Alternativa considerada: estender o domínio `accountability` com modelos de investimento — rejeitada, pois misturaria dois domínios com regras e ciclo de vida distintos.

### Modelo de dados e persistência

- Tabelas novas e aditivas em `DBProvider.migrationsSQL`:
  - `investment_assets` (`id TEXT PK`, `name TEXT`, `category_id TEXT`, `maturity TEXT`, `is_active INTEGER`, `has_yield INTEGER`, `created_at TEXT`);
  - `investment_categories` (`id TEXT PK`, `name TEXT UNIQUE`);
  - `investment_entries` (`id TEXT PK`, `asset_id TEXT FK`, `value REAL`, `added REAL`, `removed REAL`, `yield REAL`, `recorded_at TEXT`).
- `maturity` (vencimento) pode ser vazia para ativos sem vencimento ("Indeterminado").
- A data da entrada é informada manualmente pela pessoa (campo obrigatório), alinhada ao objetivo da descrição; a menção a "data obtida da prestação de contas" é tratada como resquício de rascunho e descartada para preservar o isolamento.
- Justificativa: o SQLite é o mecanismo padrão do projeto; migrações são versionadas pelo tamanho da lista em `DBProvider`.
- Alternativa considerada: armazenar entradas serializadas em JSON numa única coluna — rejeitada, pois inviabiliza consultas e agregações mensais por ativo.

### Tokens de tema para o módulo

- Estender `AppColors` com os tokens semânticos necessários às novas telas (ex.: paleta de séries para donut/linhas, cor da barra do patrimônio e gradientes de destaque), preenchendo-os em `ObsidianWealthDarkTheme`, `ObsidianWealthLightTheme` e `BilucaLegacyDarkTheme`, com `fallback` em `AppColors.fallback`.
- Criar um `ThemeExtension` de métricas (`AppSpacing`) com os espaçamentos e raios usados pelo módulo (gutter, card-pad, table-row-h, margin-screen e raios), registrado nos três temas, seguindo o mesmo padrão de `AppColors`; a tipografia reutiliza os estilos de `TextTheme` já existentes (Geist para títulos, Inter para corpo, JetBrains Mono para rótulos), criando novos estilos somente onde não houver equivalente.
- Os widgets do módulo obtêm cores e métricas via `Theme.of(context)` e nunca usam valores fixos.
- Justificativa: cumpre o requisito de troca futura de tema e segue a decisão C04 do projeto de eliminar cores fixas em widgets.
- Alternativa considerada: usar constantes locais nos widgets — rejeitada, pois quebra a troca de tema e contraria o padrão já consolidado.

### Estado e repositório

- `InvestmentsRepo` (interface em `core`) com CRUD de ativos, categorias e entradas, incluindo `addAll` transacional para o lote; implementação `SQLiteInvestmentsRepo` em `integrations/sqlite`.
- `InvestmentsControlBloc` gerencia as abas, a lista de ativos em cards e as ações de criar ativo, criar lote e adicionar entrada; `InvestmentsReportBloc` (ou `FutureHandler` reutilizado) carrega o relatório conforme o período selecionado.
- Registrar tudo em `di_container.dart`, com `Database` injetado nas implementações SQLite.
- Justificativa: mantém o padrão de interface no `core` e implementação no `integrations`, permitindo fakes nos testes.
- Alternativa considerada: usar `provider`/`ChangeNotifier` — rejeitada, pois o projeto adota `flutter_bloc` e manter o padrão facilita revisão e testes.

### Edição e remoção de entradas individuais

- A modal de histórico oferece as ações "Editar" e "Remover" para cada entrada. Editar abre o formulário preenchido com os dados existentes e salvar atualiza a mesma entrada, preservando sua identidade e ativo associado.
- Remover solicita confirmação antes de excluir a entrada persistida; cancelar não altera os dados. Após salvar ou remover, a modal e os resumos dependentes são atualizados a partir dos dados persistidos.
- As ações de edição e remoção permanecem disponíveis para entradas de ativos ativos e descontinuados; a restrição de ativos descontinuados continua valendo apenas para a criação de novas entradas.
- Justificativa: permite corrigir dados históricos e evita exclusões acidentais.

### Métricas em serviço puro

- As fórmulas da spec (patrimônio mensal pela entrada mais tardia, relação com o mês anterior, rendimento do mês, consolidados do período e do mês, rendimento do investimento no período) ficam em classes puras de `core/investments/services/`, sem dependência de Flutter nem de SQL, recebendo listas de ativos e entradas e retornando modelos de relatório. No relatório, cada barra mensal, o total da visão de mês específico e o total de patrimônio da visão de período exibem o patrimônio total bruto do mês correspondente; para o período, é o último mês incluído na seleção, sem carregar valores de meses anteriores. O valor considerado mensal continua sendo a soma de `valor - adicionado + removido`; o rendimento mensal é `valor considerado atual + proventos atuais - patrimônio total bruto de referência do mês calendário anterior`. A relação percentual mensal usa `(valor considerado do mês atual - patrimônio total bruto do mês calendário anterior) / (patrimônio total bruto do mês calendário anterior + valores adicionados no mês - valores removidos no mês)`. A base deve ser positiva; se o mês anterior estiver indisponível ou a base for zero ou negativa, a relação não é exibida. Assim, aportes e retiradas ajustam a base de capital, mas não são contabilizados como crescimento. A relação consolidada do período e a relação de crescimento por ativo são compostas pelas relações mensais disponíveis na seleção, multiplicando seus fatores `(1 + relação)` e subtraindo 1; o primeiro mês da seleção permanece como base, sem uma taxa de crescimento própria. Os consolidados monetários continuam somando os rendimentos mensais. Essa fórmula do relatório é distinta dos rendimentos por intervalo dos cards de controle.
- As implementações SQLite apenas carregam as entradas no intervalo e delegam o cálculo ao serviço puro.
- A média percentual de rendimento do período é a média aritmética das relações mensais disponíveis, usando a regra já definida para calcular cada relação. Meses sem entradas contribuem com zero, mas não entram no divisor; o divisor considera apenas meses com entradas e relação disponível. Sem relações disponíveis, a métrica fica indisponível.
- Para cada ativo, o percentual mensal exibido no gráfico por categoria é o rendimento monetário mensal dividido pela base de capital do mês: valor bruto de referência anterior mais valores adicionados no mês menos valores removidos no mês. O rendimento inclui o valor considerado atual e os proventos do mês, menos a referência anterior. Sem entrada no mês, referência indisponível ou base de capital não positiva, o ponto fica indisponível; os consolidados e tabelas monetários não mudam. Na visão mensal, o serviço deve disponibilizar as taxas do mês selecionado e do mês calendário imediatamente anterior, aplicando a mesma fórmula e critérios de referência a cada mês, mesmo quando o mês anterior estiver fora do período filtrado.
- As tabelas por categoria exibem valores adicionados e removidos somados no escopo selecionado. A data da atualização é a data da entrada usada para o valor atual: no período, a entrada mais recente até seu fim; no mês específico, a entrada mais recente daquele mês.
- Justificativa: o projeto exige teste unitário para toda regra de negócio; serviços puros são testáveis sem banco.
- Alternativa considerada: calcular em SQL — rejeitada, pois a regra da entrada mais tardia por mês/ativo é mais clara e testável em Dart.

### Cards de ativos e rendimento por intervalo

- O card apresenta em destaque o valor bruto (`value`) da entrada mais recente e mantém a etiqueta de estado no canto superior direito. O card não recebe ação de toque; na linha de ações, o botão de edição fica imediatamente à esquerda do botão explícito "Ver entradas", que abre a modal de histórico.
- Os rendimentos do mês anterior e dos últimos 3 e 12 meses são valores monetários assinados, calculados entre duas entradas datadas. A data final é a da entrada mais recente. Para o rendimento do mês anterior, a referência é a entrada mais recente registrada no mês calendário imediatamente anterior ao mês da entrada final; se não houver entrada nesse mês, o rendimento fica indisponível e não usa uma entrada mais antiga. Para os intervalos de 3 e 12 meses, a referência é a entrada mais recente registrada até a data de corte correspondente. Quando existe referência válida, o rendimento é `consideredValue(final) - consideredValue(referência) + proventos` registrados depois da referência e até a data final, sendo `consideredValue = value - added + removed`.
- Se não houver entrada de referência para um intervalo, o card mostra o rendimento desse intervalo como indisponível, em vez de tratar a ausência de comparação como rendimento zero. Essa regra é específica dos cards de controle e não altera as fórmulas consolidadas da página de relatório.
- Justificativa: a comparação entre valores nas datas inicial e final evita que o rendimento dependa da soma de variações intermediárias e impede que aportes/retiradas sejam contabilizados como valorização.
- Alternativa considerada: somar os rendimentos mensais já calculados — rejeitada para os cards, pois a solicitação exige comparar valores de referência e final.

### UI e gráficos

- Reutilizar `common/ui/reports` (cards, gráficos, legendas) e `fl_chart` para barras (evolução mensal), donut (`PieChart`) e um único `LineChart` combinado por categoria, com uma série percentual mensal por ativo e legenda identificadora; o tooltip de cada ponto usa as cores de superfície e texto do tema, espaçamento horizontal do `AppSpacing`, identifica o ativo e exibe o percentual de rendimento com sinal e duas casas decimais, sem repetir o mês já mostrado no eixo. Na visão mensal, manter o donut e a tabela limitados aos valores do mês selecionado; o gráfico combinado deve mostrar no eixo, nessa ordem, o mês calendário imediatamente anterior e o mês selecionado, com até um ponto por ativo em cada mês com taxa disponível. Incluir o mês anterior mesmo quando estiver fora do período filtrado. Selecionar apenas um mês não deve ocultar essas visualizações; taxas indisponíveis são omitidas e, se nenhuma estiver disponível nos dois meses, a área da linha indica indisponibilidade sem gerar pontos artificiais. Usar cores de série do tema e o modal padrão do Material com a decoração já adotada no projeto.
- Os períodos seguem os pills do protótipo (12m, ano, 5y, máx) e o mês específico é acionado exclusivamente pelo clique na barra correspondente, com pill de fechamento; não há dropdown ou outro controle alternativo de seleção de mês.
- Nos cards consolidados do período, o card de média percentual de rendimento mensal aparece imediatamente após o card de relação de crescimento; essa métrica não é adicionada aos cards do mês específico.
- Os percentuais de crescimento exibidos no tooltip, nos cards consolidados e nas tabelas por categoria (relação mensal, crescimento do período e crescimento por investimento) usam formatação sensível à localidade com pelo menos duas casas decimais. A apresentação preserva o sinal e o valor calculado; outros percentuais, como proporção na categoria, não são afetados.
- No período "Últimos 12 meses", a série termina no mês atual e considera no máximo os 12 meses calendário mais recentes. Havendo entradas nessa janela, omitir os meses vazios anteriores à primeira entrada e manter os meses subsequentes até o atual, inclusive os sem entradas; se a janela inteira não tiver entradas, preservar o tratamento existente de período sem dados.
- Justificativa: reaproveita componentes testados e mantém o visual existente.
- Alternativa considerada: criar componentes de gráfico próprios — rejeitada, pois `fl_chart` e `common/ui/reports` já cobrem os formatos necessários.

### Navegação

- Adicionar rotas `/investments-report` e `/investments-control` em `lib/app/routes.dart` e organizar os itens do menu lateral na seguinte ordem: Home; rótulo Contabilidade, seguido por Relatório do mês, Relatório anual, Prestação de contas e Identificações; rótulo Investimentos, seguido por Relatório de Investimentos e Controle de Investimentos; Configurações.
- Contabilidade e Investimentos são rótulos, não itens navegáveis; exibir uma divisão visual entre as duas seções. Preservar o contrato de `app-navigation` para títulos, dica no estado recolhido, seleção da rota ativa e rótulo acessível do agrupamento.
- Justificativa: torna clara a separação entre contabilidade e investimentos sem alterar a navegação compartilhada nem o comportamento das rotas.
- Alternativa considerada: agrupar as duas páginas em um único item — rejeitada, pois o protótipo as apresenta como itens distintos.

## Risks / Trade-offs

- Adicionar migrações pode dessincronizar bancos restaurados de backup se a versão registrada ficar atrás do schema real → o `DBProvider.execute` já ignora `ALTER/CREATE` já aplicados; manter as novas migrações aditivas.
- O cálculo da "relação de crescimento" e do "rendimento" tem fórmulas ambíguas na descrição → as fórmulas adotadas estão registradas nas specs e centralizadas no serviço puro, facilitando ajuste pontual sem tocar a UI; rendimentos de cards sem valor de referência devem permanecer indisponíveis.
- As séries do donut/linha precisam de uma paleta estável por categoria → definir a paleta nos temas, com cores de fallback, e validar contraste no tema claro.
- O lote com muitos ativos pode gerar uma modal longa → usar tabela rolável com altura máxima, como no protótipo, sem alterar a regra de salvar apenas com todos os valores obrigatórios.
- Duplicar padrões de `accountability` pode sugerir refatoração compartilhada → rejeitada por enquanto; compartilhar só o que já vive em `common`, preservando o isolamento dos domínios.

## Migration Plan

- As migrações novas são aditivas (`CREATE TABLE`), sem `ALTER` em tabelas existentes; a versão do banco avança automaticamente pelo tamanho de `migrationsSQL`.
- Em banco restaurado de backup, as migrações já aplicadas são ignoradas pela proteção existente em `DBProvider.execute`.
- Reversão: reverter o commit; nenhum dado de contabilidade é afetado e as tabelas novas permanecem inócuas caso fiquem órfãs.

## Open Questions

Nenhuma pendência que altere o escopo, as specs ou a divisão de tarefas.
