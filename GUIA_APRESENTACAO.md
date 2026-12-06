# Guia de apresentação SOFTCAR

## Objetivo

Apresentar a SOFTCAR como um catálogo de veículos com cadastro de clientes, início de negociação, acompanhamento pelo perfil e gestão pelo administrador. O sistema não processa pagamentos reais.

## Preparação da demonstração

- Iniciar Apache e MySQL no XAMPP. A configuração atual usa MySQL na porta `3307`; conferir `backend/config/db.php` caso o ambiente local use outra porta.
- Abrir o sistema por `http://localhost/softcar/`, não por `file://`.
- Deixar uma conta cliente e uma conta ADM já preparadas em sessões separadas do navegador.
- Confirmar que há pelo menos um veículo disponível e que o banco já está configurado.
- Não executar a migração de pagamentos durante a apresentação. Ela é necessária somente para bancos antigos e deve ser aplicada uma única vez.

## Divisão em quatro falas

Esta divisão organiza quem apresenta cada parte; não representa necessariamente a autoria de cada funcionalidade.

### 1. Victor Barcelos: abertura e catálogo

**Arquivos principais:** `frontend/index.html`, `frontend/app.js` e `frontend/style.css`.

**Fala sugerida:** “A SOFTCAR é uma concessionária digital. O catálogo apresenta veículos e suas informações, e o cliente pode iniciar uma negociação a partir de cada veículo.”

**Demonstração:** fazer uma apresentação breve da página inicial e mostrar um veículo. A estimativa de parcelas será explicada no fluxo do cliente.

**Transição:** “Agora vamos ver como o planejamento das telas se relaciona com a experiência de quem usa o sistema.”


### 2. Gabriel Henrique: documentação e requisitos

**Arquivos principais:** documentação do projeto, incluindo `README.md` e `frontend/documentos.html`, e telas de cadastro, login, negociação e perfil.

**Fala sugerida:** “A documentação reúne os objetivos e requisitos do projeto. Entre eles estão consultar o catálogo, criar uma conta, iniciar uma negociação e acompanhar seu andamento; para a administração, gerenciar veículos, usuários e negociações.”

**Demonstração:** apresentar a documentação e relacionar os requisitos com as telas e etapas correspondentes no sistema. Mostrar brevemente como o cliente envia uma negociação e acompanha seu status.

**Transição:** “Agora o Werneck vai mostrar como o backend atende esses requisitos e como a equipe administra as negociações.”

### 3. Victor Silva: wireframes e experiência de uso

**Arquivos principais:** `backend/config/database.sql`, `backend/config/migrar_pagamentos_para_negociacoes.sql`, `backend/api/vehicles.php`, `backend/api/admin/users.php`, `backend/api/admin/negotiations.php` e `frontend/admin.html`.

**Fala sugerida:** “O backend é uma API em PHP que valida sessão, perfil de acesso, token CSRF e dados recebidos; as consultas usam PDO e parâmetros preparados. O banco relaciona usuários, veículos, negociações e lojas. No painel, o ADM gerencia veículos e contas e atualiza negociações, e essa mudança aparece no perfil do cliente.”

**Demonstração:** apontar brevemente a validação de acesso na API e, em seguida, abrir a fila no painel, alterar um status de teste e mostrar o resultado no perfil do cliente. Encerrar reforçando que a distância das lojas é aproximada e que não há pagamento real.


### 4. Lucas Werneck: backend, dados e administração

**Arquivos principais:** `frontend/documentos.html` (wireframes) e telas correspondentes em `frontend/index.html`, `frontend/cadastro.html`, `frontend/login.html` e `frontend/perfil.html`.

**Fala sugerida:** “Os wireframes ajudaram a planejar a organização e a navegação das telas. A partir deles, podemos acompanhar o caminho do usuário: conhecer os veículos, acessar ou criar uma conta e consultar as informações da negociação no perfil.”

**Demonstração:** apresentar os wireframes e relacionar suas telas com a versão implementada. Navegar pelo cadastro ou login até o perfil e mostrar a estimativa demonstrativa de parcelas. Descrever os wireframes como trabalho executado por Victor Silva com direcionamento de outro integrante, sem atribuir a ele decisões ou implementação que foram conduzidas por outros.

**Transição:** “Essa experiência atende a requisitos que foram registrados e organizados na documentação do projeto.”


## Fluxo resumido

```text
Catálogo -> Cliente envia negociação -> API valida e grava -> ADM atualiza status -> Cliente acompanha no perfil
```

## Perguntas que podem surgir

- **O pagamento é processado?** Não. O projeto registra negociações e apresenta somente uma estimativa demonstrativa de parcelas.
- **A distância da loja é exata?** Não. É uma estimativa em linha reta baseada na região escolhida, com link para abrir o endereço no mapa.
- **Por que existe um arquivo de migração?** Para converter a tabela `pagamentos` de bancos antigos para `negociacoes`, preservando registros existentes.
- **O que ainda não está no sistema?** A operação de concessionária é demonstrativa; não há gateway de pagamento nem gestão completa de estoque, manutenção ou serviços.
