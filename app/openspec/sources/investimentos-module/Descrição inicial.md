Objetivo: módulo de gerenciamento de patrimônio investido. Todas as entradas são feitas de forma manual pelo usuário, adicionando o valor de mercado de cada ativo em uma data.

Os dados de patrimônio serão persistidos no SQLite.

## Páginas criadas para o módulo

### Relatório de investimentos

Apresenta os dados registrados de cada ativo e apresentar com gráficos, comparativos, tabelas a fim de permitir ao usuário entender bem como vai o andamento de cada ativo.

#### Elementos gerais

- A página deve disponibilizar um filtro de período de tempo, com as seguintes opções: últimos 12 meses, cada ano separado, últimos 5 anos, tempo máximo. Utilizar como selecionado inicialmente a opção: últimos 12 meses.
- Gráfico de barras exibindo o total de patrimônio de cada mês
    - O total de patrimônio é a soma do valor de todos os investimentos com pelo menos uma entrada naquele mês
    - O total considerado é a soma de todos as entradas relacionadas a um investimento naquele mês levando a seguinte fórmula em consideração: Valor − Adicionado + Removido
    - Cada barra deve apresentar em um tooltip o valor considerado e a relação com o mês anterior em porcentagem e também o rendimento do mês

#### Visualização por período de tempo

Quando um período de tempo está selecionado são exibidos abaixo dos elementos gerais:

- Cards consolidados com resumos do período selecionado
    - Total de patrimônio: levar em consideração o mês mais recente
    - Total de rendimento: soma dos rendimentos de cada mês do período
    - Relação de crescimento: aumento ou decréscimo do primeiro mês do valor do patrimônio do primeiro mês em relação ao último mês do período
    - Total investido
    - Total retirado
    - Total de Aporte
    - Total de proventos

- Para cada categoria de investimentos
    - Linha com duas colunas. Proporção das colunas é 1:3
    - Primeira coluna um gráfico de donut demonstrando a proporção do investimento atualmente em relação a carteria
    - Segunda coluna: Gráficos de linha para cada categoria de investimento seguindo o rendimento mês a mês
    - Abaixo da linha uma tabela para os investimentos da categoria com as seguintes colunas: Nome do investimento, valor atual, proporção do investimento em relação a categoria, rendimento no período, relação de crescimento em porcentagem, total de proventos, relação provento e valor atual

#### Visualização por mês

O usuário também tem a opção de selecionar um mês específico para visualizar informações do mês em específico.

- Cards consolidados com resumos do período selecionado
    - Total de patrimônio
    - Rendimento: total de patrimônio considerado + yield - total de património do mês passado
    - Relação com o mês anterior: valor relativo em relação ao total do mês passado em relação ao valor considerado desse mês
    - Total investido
    - Total retirado
    - Total de Aporte
    - Total de proventos

- Para cada categoria de investimentos
    - Tabela para os investimentos da categoria com as seguintes colunas: Nome do investimento, valor atual, rendimento no mês atual, relação de crescimento em porcentagem com o mês anterior, proventos, relação provento e valor atual

### Controle de investimentos

Página que permite ao usuário gerenciar as informações dos ativos.

Composição da página

- Canto superior direito
    - Botão de criação de um novo ativo
    - Botão de criação de entradas para todos os investimentos ativos. Ela abre a modal do processo de criação de entradas. Nome do botão: “Criar novas entradas”
- Modal de criação de entradas: É exibida uma tabela que representa as novas entradas para cada um dos investimentos ativos.
    - Colunas da tabela: nome do investimento, valor adicionado, valor removido, valor atual, provento.
        - Campos automáticos: nome do investimento, provido pelo nome do ativo relacionado
        - Campos obrigatórios: valor atual
        - Campos opcionais: valor adicionado, valor removido
        - Campos condicionais:
            - Provento: só será preenchido se o investimento tem proventos recolhidos
    - O usuário deve prover os valores e o provento.
    - Quando todos os valores obrigatórios de todas as entradas estão preenchidos o usuário pode clicar em um botão para salvar todos, persistindo assim essas informações.
- Seleção de tabs: Todos os investimentos, apenas investimentos ativos, investimentos descontinuados. Padrão: investimentos ativos
- Lista de investimentos (exibição no formato de cards)
    - Informações exibidas: nome, categoria, vencimento, estado (ativo/não ativo), última entrada registrada (valor e data), rendimento dos últimos 3 meses, rendimento nos últimos 12 meses
    - Quando clicado em um investimentos deve-se abrir uma modal mostrando todas as entradas daquele investimento
        - Nesse modal também deve estar contido um botão para adicionar uma nova entrada ao investimento

## Modelagem

### Ativo

Representa um ativo de patrimônio do usuário. Por exemplo, LCA, Índice de bolsa, Tesouro Direto.

Propriedades:

- **Nome**
- **Criado em**
- **Categoria** — categoria selecionada: renda fixa, FII, LCA ou LCI. Essas categorias servem apenas como uma tag para classificar os investimentos. Mais categorias podem aparecer com o tempo, então isso é gerenciado pelo próprio usuário.
- **Vencimento**
- **Ativo** - ativos de investimentos que não estão ativos, eles não recebem mais entradas
- **Possui proventos** - Se proventos podem ser recolhidos

Propriedades calculadas:

- Aporte: total adicionado - total retirado

Regras:

- Se um investimento tiver mais de uma entrada naquele mês, utilizar sempre a entrada mais tardia no mês para definir seu valor. Exemplo, se um LCA tem uma entrada dia 10 de outubro e uma outra dia 15 de outubro, utilizar a do dia 15 para as métricas relacionadas ao mês

### Entrada

Representa a foto de um ativo, capturando a informação em um data específica, sua valorização e dividendos gerados. Por exemplo, no dia 13/09/2026 o ativo LCA Banco Agrolend está cotado com valor R$ 1000,00.

Propriedades:

- **Valor** — valor registrado para o investimento nessa entrada.
- **Adicionado** — valor acrescentado desde a atualização anterior.
- **Removido** — valor retirado desde a atualização anterior.
- **Provento** — valor de rendimento informado.
- **Data da atualização** — data obtida da prestação de contas relacionada.