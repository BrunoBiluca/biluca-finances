# investments-ledger Specification

## Purpose

Permite gerenciar ativos de investimento e suas entradas manuais, classificando-os por categorias e estado, registrando valores, aportes e proventos.

## Requirements

### Requirement: Acessar a página de controle de investimentos pelo menu lateral

A aplicação SHALL oferecer a página "Controle de Investimentos" no menu lateral, com rota própria, mantendo a navegação compartilhada e destacando o item correspondente à rota ativa.

#### Scenario: Abrir a página pelo menu

- **WHEN** a pessoa seleciona o item "Controle de Investimentos" no menu lateral
- **THEN** a aplicação abre a página de controle de investimentos e marca esse item como selecionado

#### Scenario: Manter a navegação compartilhada

- **WHEN** a página de controle de investimentos está aberta
- **THEN** o menu lateral e a estrutura de layout do aplicativo continuam disponíveis, como nas demais páginas

### Requirement: Criar um novo ativo

A página SHALL oferecer um botão de criação de ativo no canto superior direito e SHALL abrir um formulário com nome, categoria, vencimento, estado e a indicação de que o ativo possui proventos.

#### Scenario: Criar ativo com dados válidos

- **WHEN** a pessoa preenche os dados do ativo e confirma a criação
- **THEN** o ativo é persistido e passa a aparecer na listagem com as informações informadas

#### Scenario: Indicar ativo com proventos

- **WHEN** a pessoa cria um ativo marcando que ele possui proventos
- **THEN** o ativo passa a aceitar o preenchimento de provento nas suas entradas

#### Scenario: Indicar ativo sem proventos

- **WHEN** a pessoa cria um ativo sem marcar que ele possui proventos
- **THEN** o campo de provento das suas entradas permanece indisponível

### Requirement: Classificar ativos por categorias gerenciadas pela pessoa usuária

A categoria do ativo SHALL ser escolhida entre as categorias existentes e a pessoa SHALL poder registrar uma nova categoria durante a criação ou edição do ativo, sem limite fixo de categorias.

#### Scenario: Escolher uma categoria existente

- **WHEN** a pessoa cria ou edita um ativo e seleciona uma categoria já registrada
- **THEN** o ativo é associado a essa categoria

#### Scenario: Registrar uma nova categoria

- **WHEN** a pessoa cria ou edita um ativo e registra uma categoria ainda não existente
- **THEN** a nova categoria é persistida e o ativo é associado a ela

### Requirement: Criar entradas em lote para os ativos ativos

A página SHALL oferecer o botão "Criar novas entradas" que abre uma modal com uma tabela de entradas, uma linha por ativo ativo, com as colunas nome do investimento, valor adicionado, valor removido, valor atual e provento.

#### Scenario: Abrir a modal de criação em lote

- **WHEN** a pessoa aciona o botão "Criar novas entradas"
- **THEN** a modal lista todos os ativos ativos, cada um com o nome preenchido automaticamente e os demais campos vazios

#### Scenario: Ativos descontinuados fora do lote

- **WHEN** a pessoa abre a modal de criação em lote
- **THEN** os ativos descontinuados não aparecem na tabela de novas entradas

### Requirement: Exigir os valores obrigatórios antes de salvar o lote

A modal de criação em lote SHALL permitir salvar todas as entradas somente quando o valor atual de todos os ativos estiver preenchido.

#### Scenario: Salvar com valores obrigatórios preenchidos

- **WHEN** a pessoa preenche o valor atual de todos os ativos listados
- **THEN** o botão de salvar fica habilitado e, ao ser acionado, persiste todas as entradas informadas

#### Scenario: Impedir o salvamento com valor ausente

- **WHEN** pelo menos um ativo da lista está sem valor atual
- **THEN** o botão de salvar permanece indisponível

### Requirement: Habilitar provento apenas para ativos com proventos

Na modal de criação em lote, o campo de provento SHALL estar disponível somente para os ativos que possuem proventos.

#### Scenario: Ativo com proventos

- **WHEN** a modal lista um ativo que possui proventos
- **THEN** a pessoa pode informar o valor de provento na linha desse ativo

#### Scenario: Ativo sem proventos

- **WHEN** a modal lista um ativo que não possui proventos
- **THEN** o campo de provento da linha desse ativo fica desabilitado

### Requirement: Dividir a listagem em abas por estado

A página SHALL dividir a listagem em três abas — Todos os investimentos, Investimentos ativos e Investimentos descontinuados —, abrindo na aba de investimentos ativos.

#### Scenario: Abrir na aba de investimentos ativos

- **WHEN** a pessoa abre a página de controle de investimentos
- **THEN** a aba Investimentos ativos está selecionada e a lista apresenta somente os ativos ativos

#### Scenario: Listar todos os investimentos

- **WHEN** a pessoa seleciona a aba Todos os investimentos
- **THEN** a lista apresenta os ativos ativos e os descontinuados

#### Scenario: Listar investimentos descontinuados

- **WHEN** a pessoa seleciona a aba Investimentos descontinuados
- **THEN** a lista apresenta somente os ativos descontinuados

### Requirement: Listar os ativos em cards com resumo

A lista de investimentos SHALL apresentar cada ativo em um card com nome, categoria, vencimento, etiqueta de estado no canto superior direito, valor atual em destaque, data da última entrada e rendimentos do mês anterior e dos últimos 3 e 12 meses.

#### Scenario: Exibir o resumo de um ativo

- **WHEN** a página lista um ativo
- **THEN** o card apresenta nome, categoria, vencimento e a data da última entrada, com a etiqueta de estado no canto superior direito e o valor da entrada mais recente em destaque

### Requirement: Calcular o rendimento do mês anterior nos cards

Para cada ativo, o rendimento do mês anterior SHALL comparar a entrada mais recente com a entrada mais recente registrada no mês calendário imediatamente anterior ao mês da entrada final. O rendimento é a diferença entre os valores considerados, acrescida dos proventos após a referência até a data final; o valor considerado é valor menos adicionado mais removido. Sem entrada no mês de referência, o rendimento SHALL ser indicado como indisponível, sem recorrer a meses mais antigos.

#### Scenario: Exibir o rendimento com referência no mês anterior

- **WHEN** há uma entrada do ativo no mês calendário imediatamente anterior ao mês da entrada final
- **THEN** o card calcula o rendimento pela diferença entre os valores considerados da entrada final e da referência, acrescida dos proventos no intervalo

#### Scenario: Ativo sem entradas

- **WHEN** a página lista um ativo que ainda não possui nenhuma entrada
- **THEN** o card indica que não há última entrada registrada e não apresenta rendimento

#### Scenario: Mês anterior sem entrada no mês de referência

- **WHEN** a entrada final está em um mês e não há entrada do mesmo ativo no mês calendário imediatamente anterior
- **THEN** o rendimento do mês anterior é indicado como indisponível, sem usar uma entrada de um mês mais antigo

### Requirement: Calcular os rendimentos de 3 e 12 meses nos cards

Para cada período de 3 ou 12 meses, a referência SHALL ser a entrada mais recente registrada até a data de corte correspondente à entrada final mais recente. O rendimento é a diferença entre os valores considerados da entrada final e da referência, acrescida dos proventos após a referência até a data final. Sem referência válida, o rendimento SHALL ser indicado como indisponível.

#### Scenario: Exibir rendimento de 3 ou 12 meses com referência

- **WHEN** há uma entrada registrada até a data de corte de um dos períodos
- **THEN** o card calcula o rendimento pela diferença entre os valores considerados da entrada final e da referência, acrescida dos proventos no intervalo

#### Scenario: Período de 3 ou 12 meses sem valor de referência

- **WHEN** não existe uma entrada registrada até a data de corte de um dos períodos de rendimento
- **THEN** o rendimento daquele período é indicado como indisponível, sem afetar os períodos que possuem valor de referência

### Requirement: Consultar e adicionar entradas de um ativo

A página SHALL oferecer em cada card um botão explícito "Editar" imediatamente à esquerda de "Ver entradas". Esse botão abre o formulário do ativo. "Ver entradas" abre uma modal com o histórico do ativo, e o card em si SHALL não ser clicável para abrir a modal.

#### Scenario: Abrir as entradas pelo botão do card

- **WHEN** a pessoa aciona o botão "Ver entradas" do card
- **THEN** a modal apresenta todas as entradas registradas daquele ativo

#### Scenario: Editar um ativo pelo card

- **WHEN** a pessoa aciona o botão "Editar" do card
- **THEN** o formulário de edição abre com os dados atuais daquele ativo

#### Scenario: Clicar no card não abre as entradas

- **WHEN** a pessoa clica em uma área do card diferente dos botões de ação
- **THEN** a modal de entradas não é aberta

#### Scenario: Adicionar uma nova entrada pelo card

- **WHEN** a pessoa aciona o botão de adicionar nova entrada dentro da modal e confirma os dados
- **THEN** a nova entrada é persistida e passa a compor a lista de entradas do ativo

#### Scenario: Atualizar a última entrada exibida

- **WHEN** uma nova entrada é adicionada a um ativo
- **THEN** o card do ativo passa a exibir essa entrada como última entrada registrada

### Requirement: Editar e remover entradas de um ativo

Cada entrada no histórico SHALL oferecer ações para editar e remover. A edição abre o formulário preenchido e atualiza a mesma entrada ao salvar. A remoção exige confirmação; cancelá-la mantém os dados. As ações estão disponíveis para ativos ativos e descontinuados, que continuam sem aceitar novas entradas.

#### Scenario: Abrir uma entrada para edição

- **WHEN** a pessoa aciona "Editar" em uma entrada do histórico
- **THEN** o formulário abre preenchido com o valor, aporte, retirada, provento e data daquela entrada

#### Scenario: Salvar a edição de uma entrada

- **WHEN** a pessoa altera os dados da entrada e salva
- **THEN** a entrada existente é atualizada, sem criar outra, e o histórico, os cards e os relatórios passam a refletir os valores atualizados

#### Scenario: Solicitar a remoção de uma entrada

- **WHEN** a pessoa aciona "Remover" em uma entrada
- **THEN** a aplicação solicita confirmação antes de excluir a entrada

#### Scenario: Confirmar a remoção de uma entrada

- **WHEN** a pessoa confirma a remoção
- **THEN** a entrada é excluída da persistência e o histórico, os cards e os relatórios passam a refletir sua ausência

#### Scenario: Cancelar a remoção de uma entrada

- **WHEN** a pessoa cancela a confirmação de remoção
- **THEN** a entrada permanece persistida e inalterada

### Requirement: Calcular o aporte do ativo

O aporte de um ativo SHALL ser a diferença entre o total adicionado e o total retirado nas suas entradas.

#### Scenario: Aporte positivo

- **WHEN** um ativo possui mais valor adicionado do que retirado nas suas entradas
- **THEN** o aporte do ativo corresponde ao total adicionado menos o total retirado

#### Scenario: Aporte com retiradas maiores

- **WHEN** um ativo possui mais valor retirado do que adicionado nas suas entradas
- **THEN** o aporte do ativo é negativo, correspondendo ao total adicionado menos o total retirado

### Requirement: Impedir novas entradas para ativos descontinuados

Ativos descontinuados SHALL não receber novas entradas, seja pela modal de lote ou pela modal de entradas do ativo.

#### Scenario: Ativo descontinuado não recebe entrada em lote

- **WHEN** a pessoa abre a modal de criação em lote
- **THEN** nenhum ativo descontinuado é listado para receber uma nova entrada

#### Scenario: Ativo descontinuado não recebe entrada individual

- **WHEN** a pessoa abre a modal de um ativo descontinuado
- **THEN** a modal não oferece a opção de adicionar uma nova entrada

### Requirement: Persistir ativos e entradas entre sessões

Os ativos, as categorias e as entradas SHALL ser persistidos em SQLite e permanecer disponíveis após fechar e reabrir o aplicativo.

#### Scenario: Reabrir o aplicativo mantém os dados

- **WHEN** a pessoa fecha e reabre o aplicativo após cadastrar ativos e entradas
- **THEN** os ativos, as categorias e as entradas continuam disponíveis nas páginas de controle e de relatório

#### Scenario: Entradas persistem após nova entrada

- **WHEN** a pessoa salva uma nova entrada
- **THEN** a entrada permanece registrada após reabrir o aplicativo
