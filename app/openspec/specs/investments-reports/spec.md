# investments-reports Specification

## Purpose

Apresenta o patrimônio investido com gráficos, comparativos e tabelas por período e por categoria, permitindo acompanhar a evolução de cada ativo.

## Requirements

### Requirement: Acessar a página de relatório de investimentos pelo menu lateral

A aplicação SHALL oferecer a página "Relatório de Investimentos" no menu lateral, com rota própria, mantendo a navegação compartilhada e destacando o item correspondente à rota ativa.

#### Scenario: Abrir a página pelo menu

- **WHEN** a pessoa seleciona o item "Relatório de Investimentos" no menu lateral
- **THEN** a aplicação abre a página de relatório de investimentos e marca esse item como selecionado

#### Scenario: Manter a navegação compartilhada

- **WHEN** a página de relatório de investimentos está aberta
- **THEN** o menu lateral e a estrutura de layout do aplicativo continuam disponíveis, como nas demais páginas

### Requirement: Filtrar por período de tempo

A página SHALL oferecer um filtro de período com as opções últimos 12 meses, cada ano separado, últimos 5 anos e tempo máximo, abrindo com a opção últimos 12 meses selecionada.

#### Scenario: Abrir com últimos 12 meses

- **WHEN** a pessoa abre a página de relatório de investimentos
- **THEN** a opção últimos 12 meses está selecionada e as visualizações consideram esse período

Para o período últimos 12 meses, a série SHALL terminar no mês calendário atual e incluir no máximo os 12 meses calendário mais recentes. Quando houver entradas nessa janela, a série SHALL começar no primeiro mês da janela que contenha ao menos uma entrada, omitindo os meses vazios anteriores e mantendo os meses seguintes até o atual, mesmo que não tenham entradas. Quando não houver entradas na janela, o tratamento existente de período sem dados SHALL ser preservado.

#### Scenario: Omitir meses iniciais sem entradas nos últimos 12 meses

- **WHEN** há meses sem entradas no início da janela de últimos 12 meses e há entradas em um mês posterior dessa janela
- **THEN** a série e os consolidados do período começam no primeiro mês com entrada e incluem os meses seguintes até o mês atual

#### Scenario: Janela dos últimos 12 meses sem entradas

- **WHEN** não há entradas em nenhum mês da janela de últimos 12 meses
- **THEN** a página mantém o tratamento existente de período sem dados

#### Scenario: Selecionar um ano

- **WHEN** a pessoa seleciona um ano específico no filtro
- **THEN** as visualizações passam a considerar somente os meses daquele ano

#### Scenario: Selecionar últimos 5 anos

- **WHEN** a pessoa seleciona a opção últimos 5 anos
- **THEN** as visualizações passam a considerar os meses dos últimos cinco anos

#### Scenario: Selecionar tempo máximo

- **WHEN** a pessoa seleciona a opção tempo máximo
- **THEN** as visualizações passam a considerar todos os meses com dados registrados

### Requirement: Calcular o patrimônio mensal pela entrada mais tardia

Para cada investimento com pelo menos uma entrada no mês, SHALL ser usada a entrada mais tardia daquele mês. O patrimônio total bruto mensal SHALL ser a soma dos valores dessas entradas, sem ajustes de aporte ou retirada. O valor considerado SHALL ser a soma de valor menos adicionado mais removido.

#### Scenario: Investimento com uma única entrada no mês

- **WHEN** um investimento possui uma única entrada em um mês
- **THEN** essa entrada é usada no patrimônio daquele mês

#### Scenario: Investimento com várias entradas no mês

- **WHEN** um investimento possui mais de uma entrada em um mês
- **THEN** apenas a entrada de data mais tardia do mês é usada no patrimônio daquele mês

#### Scenario: Investimento sem entrada no mês

- **WHEN** um investimento não possui nenhuma entrada em um mês
- **THEN** o investimento não contribui para o patrimônio daquele mês

#### Scenario: Total considerado com adicionado e removido

- **WHEN** uma entrada possui valor, valor adicionado e valor removido
- **THEN** a contribuição daquela entrada para o total considerado é valor menos adicionado mais removido

#### Scenario: Somar o patrimônio total bruto de referência

- **WHEN** o patrimônio total bruto de referência é calculado para um mês
- **THEN** são somados os valores das entradas mais tardias de cada investimento naquele mês, sem descontar valores adicionados ou removidos

### Requirement: Exibir o total de patrimônio para o período

Na visão de período, o total de patrimônio SHALL ser igual ao patrimônio total bruto do último mês incluído no período selecionado. Ele SHALL somar somente os valores das entradas mais recentes de cada investimento registradas naquele mês, sem carregar valores de meses anteriores nem ajustar por aportes ou retiradas.

#### Scenario: Exibir o patrimônio do último mês do período

- **WHEN** a visão de período exibe o total de patrimônio e há entradas no último mês selecionado
- **THEN** o total corresponde à soma dos valores brutos das entradas mais recentes de cada investimento registradas nesse último mês

#### Scenario: Último mês do período sem entradas

- **WHEN** o último mês selecionado não possui entradas de investimento
- **THEN** o total de patrimônio do período é zero, sem reutilizar valores de meses anteriores

### Requirement: Exibir a evolução patrimonial mensal em barras

A página SHALL exibir um gráfico de barras com o patrimônio total bruto de cada mês do período, somando os valores das entradas mais tardias de cada investimento naquele mês, e SHALL apresentar, para cada barra, o patrimônio total bruto, a relação com o mês anterior em porcentagem e o rendimento do mês.

#### Scenario: Exibir uma barra por mês

- **WHEN** a página exibe o gráfico de evolução patrimonial
- **THEN** cada mês do período possui uma barra correspondente ao total de patrimônio daquele mês

#### Scenario: Apresentar detalhes de um mês

- **WHEN** a pessoa consulta os detalhes de uma barra
- **THEN** são apresentados o patrimônio total bruto, a relação com o mês anterior em porcentagem e o rendimento do mês

### Requirement: Calcular a relação com o mês anterior

A relação mensal SHALL ser `(valor considerado atual - patrimônio bruto anterior) / base de capital`. A base SHALL ser o patrimônio bruto anterior mais os valores adicionados e menos os valores removidos no mês atual. Uma base zero ou negativa SHALL tornar a relação indisponível.

#### Scenario: Mês com mês anterior disponível

- **WHEN** o mês possui o mês calendário anterior disponível
- **THEN** a relação é a diferença entre o valor considerado do mês atual e o patrimônio total bruto do mês anterior, dividida pelo patrimônio total bruto do mês anterior mais os valores adicionados no mês atual menos os valores removidos no mês, em porcentagem

#### Scenario: Excluir aportes do crescimento percentual

- **WHEN** o patrimônio bruto anterior é 9, o ativo recebe um aporte de 1 e seu valor bruto atual é 11, sem retiradas
- **THEN** o crescimento monetário é 1 e a relação percentual é 10%, pois a base de capital é 9 mais 1 de aporte

#### Scenario: Mês inicial sem mês anterior

- **WHEN** o mês é o primeiro do período e não possui mês anterior disponível
- **THEN** a relação com o mês anterior não é exibida

#### Scenario: Mês anterior sem patrimônio bruto

- **WHEN** o patrimônio total bruto do mês calendário anterior é zero
- **THEN** a relação com o mês anterior não é exibida

### Requirement: Calcular o rendimento de um mês

O rendimento de um mês SHALL ser o valor considerado do mês acrescido dos proventos do mês e subtraído do patrimônio total bruto de referência do mês calendário anterior. O valor considerado e o patrimônio total bruto de referência SHALL usar a entrada mais tardia de cada investimento no respectivo mês. O patrimônio total bruto de referência SHALL ser a soma dos valores brutos dessas entradas; o valor considerado SHALL ser a soma de valor menos adicionado mais removido.

#### Scenario: Mês com mês calendário anterior disponível no período

- **WHEN** o mês possui o mês calendário anterior dentro do período
- **THEN** o rendimento é o valor considerado do mês mais os proventos do mês menos o patrimônio total bruto de referência do mês anterior

#### Scenario: Mês inicial sem mês anterior

- **WHEN** o mês é o primeiro do período e não possui mês calendário anterior disponível
- **THEN** o rendimento do mês não é exibido

### Requirement: Exibir os cards consolidados do período

Para o período selecionado, a página SHALL exibir cards com total de patrimônio, total de rendimento, relação de crescimento, média percentual de rendimento mensal, total investido, total retirado, total de aporte e total de proventos. O card de média percentual SHALL aparecer imediatamente após o card de relação de crescimento.

#### Scenario: Apresentar os oito consolidados

- **WHEN** a página exibe a visão de período
- **THEN** são apresentados os cards de total de patrimônio, total de rendimento, relação de crescimento, média percentual de rendimento mensal, total investido, total retirado, total de aporte e total de proventos, nessa ordem

### Requirement: Calcular os consolidados do período

O total de rendimento SHALL somar os rendimentos mensais. O crescimento SHALL compor, em ordem cronológica, as relações disponíveis após o primeiro mês: o produto de `(1 + relação)` menos 1. O primeiro mês SHALL ser a base; sem relações disponíveis, o crescimento SHALL ser indisponível. Os totais investido, retirado e de proventos SHALL somar valores adicionados, removidos e proventos; o total de aporte SHALL ser investido menos retirado.

#### Scenario: Consolidar valores e relações do período

- **WHEN** a página calcula os consolidados de um período
- **THEN** os cards exibem a soma dos rendimentos mensais, a composição das relações mensais disponíveis, as somas de valores adicionados, removidos e proventos e a diferença entre investido e retirado

#### Scenario: Compor as relações mensais do período

- **WHEN** dois meses consecutivos possuem relações mensais disponíveis de 10% e 5%
- **THEN** a relação de crescimento consolidada é 15,5%, calculada pela composição dos fatores mensais

### Requirement: Calcular a média percentual de rendimento do período

A média percentual SHALL ser a média aritmética das relações mensais disponíveis, calculadas sobre a base de capital ajustada pelos valores adicionados e removidos no mês, nos meses do período que possuem entradas. Meses sem entradas contribuem com zero para a soma, mas não entram no divisor. O divisor é a quantidade de meses com entradas e relação disponível. Se não houver nenhum mês nessas condições, a média SHALL ser indisponível.

#### Scenario: Calcular a média das relações percentuais disponíveis

- **WHEN** janeiro apresenta uma relação mensal de 2%, dezembro apresenta 1% e os outros meses do período não têm entradas
- **THEN** a média percentual do período é 1,5%, usando somente os dois meses com relação disponível no divisor

#### Scenario: Período sem relações mensais disponíveis

- **WHEN** nenhum mês do período possui uma relação mensal disponível
- **THEN** a média percentual de rendimento mensal é indisponível

#### Scenario: Período com um único mês

- **WHEN** o período selecionado contém apenas um mês
- **THEN** o total de rendimento considera somente aquele mês e a relação de crescimento não é exibida

### Requirement: Formatar percentuais do relatório

A página SHALL formatar com pelo menos duas casas decimais a relação mensal no tooltip, o crescimento do período nos cards, o crescimento dos ativos nas tabelas e o rendimento percentual mensal no gráfico por categoria. A formatação SHALL respeitar a localidade e preservar o sinal.

#### Scenario: Exibir percentuais do relatório com duas casas decimais

- **WHEN** a página exibe um percentual de crescimento ou rendimento mensal
- **THEN** o percentual apresenta pelo menos duas casas decimais, incluindo zeros finais quando necessário, sem alterar o valor calculado

### Requirement: Exibir a visão por categoria

Para cada categoria com investimentos no período, a página SHALL exibir um gráfico de donut da proporção atual e um único gráfico de linhas combinado, com uma série de rendimento percentual mensal por ativo e legenda que identifique cada série. A categoria SHALL continuar exibindo a tabela de resumo dos investimentos.

#### Scenario: Apresentar uma categoria

- **WHEN** a página exibe uma categoria com investimentos
- **THEN** a categoria apresenta um donut, um único gráfico com uma linha por ativo e uma tabela com nome, valor atual, valores adicionados e removidos, data da atualização, proporção, rendimento no período, relação de crescimento, proventos e relação entre provento e valor atual

#### Scenario: Consultar o rendimento de um ponto do gráfico

- **WHEN** a pessoa interage com um ponto de uma série no gráfico de linhas da categoria
- **THEN** o tooltip identifica o ativo e exibe o rendimento percentual mensal daquele ponto, com sinal e pelo menos duas casas decimais, usando as cores de superfície e texto do tema e sem repetir o mês

#### Scenario: Categoria sem investimentos no período

- **WHEN** uma categoria não possui investimentos no período selecionado
- **THEN** a categoria não é exibida na visão por categoria

### Requirement: Calcular o rendimento percentual mensal por ativo para o gráfico

Para cada ativo, o percentual mensal SHALL ser o rendimento monetário do mês dividido pela base de capital: valor bruto de referência anterior mais valores adicionados menos valores removidos no mês. O rendimento é o valor considerado atual mais os proventos, menos a referência anterior. Sem entrada, referência ou base positiva, o ponto SHALL ficar indisponível; valores monetários não mudam.

#### Scenario: Calcular o percentual mensal com referência válida

- **WHEN** um ativo tem entrada no mês e valor considerado de referência diferente de zero
- **THEN** a série do ativo exibe o rendimento monetário mensal dividido pelo valor bruto de referência anterior ajustado pelas movimentações do mês, em porcentagem

#### Scenario: Omitir percentual sem entrada ou referência válida

- **WHEN** um ativo não tem entrada no mês, não tem referência disponível ou sua base de capital é zero ou negativa
- **THEN** o gráfico não apresenta um ponto percentual para esse mês e ativo

### Requirement: Calcular o crescimento do investimento no período

O crescimento de cada ativo na tabela do período SHALL compor suas relações mensais disponíveis após o primeiro mês, multiplicando os fatores `(1 + relação)` em ordem cronológica e subtraindo 1. Cada relação mensal SHALL usar a base ajustada pelos valores adicionados e removidos. Sem relações mensais disponíveis, o crescimento SHALL ser indisponível.

#### Scenario: Compor crescimento mensal do ativo

- **WHEN** um ativo possui relações mensais disponíveis de 10% e 5% no período
- **THEN** a relação de crescimento do ativo é 15,5%

#### Scenario: Ativo sem relações mensais disponíveis

- **WHEN** um ativo não possui relações mensais disponíveis no período
- **THEN** a relação de crescimento do ativo é indisponível

### Requirement: Visualizar um mês específico

A página SHALL permitir selecionar um mês específico somente pela barra correspondente no gráfico de evolução patrimonial mensal, para exibir os consolidados e as tabelas por categoria daquele mês. A página SHALL NOT exibir dropdown ou outro controle alternativo para selecionar o mês.

#### Scenario: Selecionar um mês pelo gráfico

- **WHEN** a pessoa seleciona a barra de um mês no gráfico de evolução patrimonial
- **THEN** a página exibe a visão do mês com os consolidados e as tabelas por categoria daquele mês

#### Scenario: Não oferecer seletor alternativo de mês

- **WHEN** a pessoa consulta a página de relatório de investimentos
- **THEN** não é exibido dropdown nem outro controle separado para selecionar um mês

#### Scenario: Fechar a seleção do mês

- **WHEN** a pessoa fecha a seleção do mês específico
- **THEN** a página retorna à visão consolidada do período

### Requirement: Exibir os cards consolidados do mês

Para o mês selecionado, a página SHALL exibir cards com total de patrimônio bruto, rendimento, relação com o mês anterior, total investido, total retirado, total de aporte e total de proventos. O total de patrimônio bruto SHALL ser a soma dos valores brutos das entradas mais recentes de cada investimento registradas no mês selecionado, sem descontar valores adicionados ou removidos.

#### Scenario: Apresentar os consolidados do mês

- **WHEN** a página exibe a visão de um mês específico
- **THEN** são apresentados os cards de total de patrimônio, rendimento, relação com o mês anterior, total investido, total retirado, total de aporte e total de proventos daquele mês

#### Scenario: Somar o patrimônio bruto do mês selecionado

- **WHEN** a visão de mês específico exibe o total de patrimônio
- **THEN** são somados os valores brutos das entradas mais recentes de cada investimento no mês selecionado, sem ajustes de aporte ou retirada

### Requirement: Exibir a tabela por categoria no mês

Na visão de um mês específico, a página SHALL exibir, para cada categoria, uma tabela com nome, valor atual, valor adicionado, valor removido, data da atualização, rendimento no mês, relação de crescimento com o mês anterior, proventos e relação entre provento e valor atual de cada investimento.

#### Scenario: Apresentar a tabela do mês

- **WHEN** a página exibe uma categoria na visão de mês específico
- **THEN** a tabela lista cada investimento da categoria com as colunas do resumo do mês

### Requirement: Manter gráficos de categoria na visão mensal

Na visão mensal, a categoria SHALL manter o donut e a tabela do mês selecionado, além do gráfico combinado com o mês calendário anterior e o selecionado. O gráfico SHALL mostrar no máximo um ponto por ativo em cada mês com taxa disponível. A seleção de um mês SHALL NOT ocultar essas visualizações; taxas indisponíveis SHALL ser omitidas, sem pontos artificiais.

#### Scenario: Exibir os dois meses no gráfico da visão mensal

- **WHEN** a pessoa seleciona um mês e uma categoria possui valores positivos e ao menos um ativo com rendimento percentual mensal disponível
- **THEN** o donut apresenta as proporções calculadas com os valores dos ativos do mês selecionado e o gráfico combinado exibe, nessa ordem, o mês calendário anterior e o mês selecionado, com no máximo um ponto por ativo em cada mês com taxa disponível; o tooltip identifica o ativo e o percentual, sem repetir o mês do eixo

#### Scenario: Incluir o mês anterior fora do período filtrado

- **WHEN** a pessoa seleciona o primeiro mês do período filtrado e há dados para calcular rendimento percentual no mês calendário anterior
- **THEN** o gráfico inclui esse mês anterior mesmo que ele não faça parte do período filtrado

#### Scenario: Omitir taxa indisponível em apenas um dos meses

- **WHEN** um ativo tem rendimento percentual disponível em apenas um dos dois meses exibidos
- **THEN** o gráfico apresenta somente o ponto disponível para esse ativo, sem inventar ponto para o outro mês

#### Scenario: Categoria sem taxas percentuais nos dois meses

- **WHEN** a categoria possui investimentos no mês selecionado, mas nenhum ativo possui taxa percentual disponível no mês selecionado ou no mês calendário anterior
- **THEN** o donut e a tabela da categoria permanecem visíveis e a área do gráfico de linhas indica a indisponibilidade sem inventar pontos

### Requirement: Exibir movimentações e data de atualização nas tabelas por categoria

As tabelas por categoria SHALL exibir o total adicionado e removido no escopo correspondente e a data da entrada mais recente usada para determinar o valor atual.

#### Scenario: Exibir movimentações no período

- **WHEN** a tabela apresenta um investimento na visão de período
- **THEN** os valores adicionado e removido somam as entradas do período selecionado, e a data da atualização corresponde à entrada mais recente até o fim do período, mesmo que seja anterior ao início dele

#### Scenario: Exibir movimentações no mês

- **WHEN** a tabela apresenta um investimento na visão de mês específico
- **THEN** os valores adicionado e removido somam as entradas do mês selecionado, e a data da atualização corresponde à entrada mais recente daquele mês

### Requirement: Calcular o rendimento de um investimento no período

O rendimento de um investimento em um período SHALL ser a soma dos rendimentos mensais do investimento nos meses do período.

#### Scenario: Somar os rendimentos mensais do investimento

- **WHEN** a página calcula o rendimento de um investimento em um período
- **THEN** o valor apresentado é a soma dos rendimentos mensais do investimento naquele período
