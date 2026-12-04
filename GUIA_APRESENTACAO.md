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

### 1. Victor Barcelos: visão geral e catálogo

**Arquivos principais:** `frontend/index.html`, `frontend/app.js` e `frontend/style.css`.

**Fala sugerida:** “A SOFTCAR é uma concessionária digital. O catálogo apresenta veículos e suas informações; a interface é feita em HTML e CSS, e o JavaScript carrega os dados do backend. A partir de cada veículo, o cliente pode iniciar uma negociação.”

**Demonstração:** mostrar a página inicial, um veículo e a estimativa de parcelas. Reforçar que a estimativa é demonstrativa, sem juros e sem cobrança.

**Transição:** “Agora vamos acompanhar o caminho do cliente depois que ele escolhe um carro.”

### 2. Gabriel Henrique: experiência do cliente

**Arquivos principais:** `frontend/cadastro.html`, `frontend/login.html`, `frontend/pagamento.html`, `frontend/perfil.html` e os fluxos correspondentes em `frontend/app.js`.

**Fala sugerida:** “O cliente cria uma conta, escolhe um veículo e envia seus dados de contato, interesse e região. No perfil, acompanha o status da negociação e compara lojas por distância aproximada da região informada.”

**Demonstração:** entrar com a conta de cliente, abrir uma negociação de teste e mostrar o perfil. Apontar o aviso de atendimento no DF e entorno e o link de mapa das lojas.

**Transição:** “Essas ações passam por uma API, que valida a sessão e os dados antes de gravar.”

### 3. Lucas Werneck: API e segurança

**Arquivos principais:** `backend/includes/api.php`, `backend/api/auth.php`, `backend/api/negotiations.php` e `backend/api/profile.php`.

**Fala sugerida:** “O backend é uma API em PHP. Ele verifica sessão, perfil de acesso, token CSRF e os campos recebidos; as consultas ao banco usam PDO e parâmetros preparados. Assim, a proteção não depende apenas dos controles visuais do navegador.”

**Demonstração:** apontar no código a validação de cliente em `negotiations.php` e a exigência de administrador na API de gestão, sem percorrer cada função.

**Transição:** “Por fim, vamos ver onde os dados ficam e como a equipe administra o atendimento.”

### 4. Victor Silva: banco e administração

**Arquivos principais:** `backend/config/database.sql`, `backend/config/migrar_pagamentos_para_negociacoes.sql`, `backend/api/vehicles.php`, `backend/api/admin/users.php`, `backend/api/admin/negotiations.php` e `frontend/admin.html`.

**Fala sugerida:** “O banco relaciona usuários, veículos, negociações e lojas. No painel, o ADM gerencia veículos e contas e atualiza o andamento de cada negociação; essa mudança volta a aparecer no perfil do cliente.”

**Demonstração:** abrir a fila no painel, alterar um status de teste e mostrar o resultado no perfil do cliente. Encerrar reforçando que a distância das lojas é aproximada e que não há pagamento real.

## Fluxo resumido

```text
Catálogo -> Cliente envia negociação -> API valida e grava -> ADM atualiza status -> Cliente acompanha no perfil
```

## Perguntas que podem surgir

- **O pagamento é processado?** Não. O projeto registra negociações e apresenta somente uma estimativa demonstrativa de parcelas.
- **A distância da loja é exata?** Não. É uma estimativa em linha reta baseada na região escolhida, com link para abrir o endereço no mapa.
- **Por que existe um arquivo de migração?** Para converter a tabela `pagamentos` de bancos antigos para `negociacoes`, preservando registros existentes.
- **O que ainda não está no sistema?** A operação de concessionária é demonstrativa; não há gateway de pagamento nem gestão completa de estoque, manutenção ou serviços.
