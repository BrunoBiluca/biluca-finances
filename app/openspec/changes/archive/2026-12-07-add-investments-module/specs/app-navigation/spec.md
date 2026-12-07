# Spec Delta

## MODIFIED Requirements

### Requirement: Rotular o agrupamento de navegação

A barra lateral SHALL expor o agrupamento de páginas como área de navegação rotulada, sem depender de texto abreviado ou decorativo no lugar do rótulo. Quando aberta, SHALL organizar as páginas nesta ordem: Home; seção Contabilidade com Relatório do mês, Relatório anual, Prestação de contas e Identificações; seção Investimentos com Relatório de Investimentos e Controle de Investimentos; Configurações. Os nomes Contabilidade e Investimentos SHALL ser rótulos não navegáveis, com uma divisão visual entre as seções.

#### Scenario: Barra aberta mostra a ordem e as seções

- **WHEN** a barra lateral está aberta
- **THEN** os itens aparecem na ordem Home, rótulo Contabilidade, Relatório do mês, Relatório anual, Prestação de contas, Identificações, rótulo Investimentos, Relatório de Investimentos, Controle de Investimentos e Configurações, com uma divisão visual entre as seções Contabilidade e Investimentos

#### Scenario: Rótulos das seções não navegam

- **WHEN** a pessoa seleciona ou percorre o rótulo Contabilidade ou Investimentos
- **THEN** o rótulo não funciona como item de navegação nem altera a rota atual

#### Scenario: Barra recolhida mantém o rótulo do agrupamento

- **WHEN** a barra lateral está recolhida
- **THEN** o agrupamento de páginas continua expondo o rótulo "Navegação" para tecnologias assistivas, sem exibir uma letra abreviada no lugar do rótulo

#### Scenario: Barra aberta mostra o rótulo da seção

- **WHEN** a barra lateral está aberta
- **THEN** o rótulo "Navegação" permanece visível acima dos itens
