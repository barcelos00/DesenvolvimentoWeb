# SOFTCAR

Sistema acadêmico para concessionária de veículos, com **HTML, CSS, JavaScript, PHP 8 e MySQL**.

Para a apresentação do grupo, consulte o [guia com a divisão das quatro falas](GUIA_APRESENTACAO.md).

## Executar no XAMPP

1. Coloque a pasta `softcar` em `C:\xampp\htdocs\`.
2. No painel do XAMPP, inicie **Apache** e **MySQL**. A configuração atual usa `127.0.0.1:3307`; confira `backend/config/db.php` se o MySQL local estiver em outra porta.
3. Para um banco novo, importe `backend/config/database.sql` no phpMyAdmin. Ele cria `softcar`, as tabelas, as lojas demonstrativas e dados iniciais.
4. Para um banco antigo, faça um backup e execute uma única vez `backend/config/migrar_pagamentos_para_negociacoes.sql`. Essa migração preserva os registros antigos. Não reimporte `database.sql` antes de migrar.
5. O banco padrão é `softcar`, usuário `root` e senha vazia. Para alterar a conexão, configure `SOFTCAR_DB_*` ou crie `backend/config/database.config.php`, ignorado pelo Git.
6. Acesse `http://localhost/softcar/`; a página inicial abre o catálogo público. A navegação separa **Cliente: entrar** e **Administrador**.

O front-end deve ser acessado pelo Apache, não abrindo os HTML via `file://`, para que cookies de sessão e chamadas à API funcionem.

### Usar banco de hospedagem

Para usar outra base MySQL, altere host, porta, nome, usuário e senha em `backend/config/database.config.php`. Em hospedagem compartilhada, use o nome completo informado pelo provedor e envie o arquivo de configuração ao servidor por um meio seguro.

Em hospedagens compartilhadas, o MySQL pode aceitar conexões somente do próprio servidor de hospedagem. Para usar essa base, publique o backend no mesmo provedor. O XAMPP local usa os valores configurados no arquivo `database.config.php`. Se preferir, as variáveis `SOFTCAR_DB_HOST`, `SOFTCAR_DB_PORT`, `SOFTCAR_DB_NAME`, `SOFTCAR_DB_USER` e `SOFTCAR_DB_PASSWORD` substituem as opções do arquivo.

### Contas de clientes e administradores

O cadastro público (`frontend/cadastro.html`) cria somente contas de cliente/comprador; não há campo público para escolher privilégios. Na configuração inicial, abra `frontend/admin-login.html` e use **Criar meu acesso de administrador** para cadastrar seu próprio nome, e-mail e senha. Essa opção só funciona neste computador e enquanto não houver administrador configurado (ou se restar somente a antiga conta demonstrativa `admin@softcar.local`). Depois, use **Administração > Contas de clientes e administradores** para criar clientes ou outros administradores.

O painel também permite criar, editar e excluir veículos; imagens podem ser enviadas como JPG, PNG ou WEBP de até 5 MB, ou vinculadas por uma URL HTTPS no campo da imagem. Os uploads ficam em `frontend/imagens/uploads/`, e a API grava o caminho/URL em `veiculos.imagem`. Garanta permissão de gravação para o Apache. As antigas fotos estáticas dos veículos foram removidas; os dados iniciais agora usam URLs externas. Mantenha `frontend/imagens/sem-imagem.svg` como imagem substituta e não apague a pasta de uploads. Logo, patrocinadores e wireframes são imagens estáticas separadas, ainda localizadas em `imagens/` na raiz. Ao substituir ou remover uma imagem enviada pelo painel, o arquivo antigo é removido automaticamente.

O acesso administrativo tem tela de login própria (`frontend/admin-login.html`) e só aceita contas com perfil de administrador. O login de cliente não aceita contas administrativas; clientes podem se cadastrar e iniciar uma negociação diretamente pelo catálogo. O painel permite criar, editar e excluir contas e atualizar o status das negociações; não é possível excluir a própria conta nem contas com negociações vinculadas.

## Organização

```text
softcar/
├── frontend/                 # HTML, CSS, JavaScript e imagens
│   ├── *.html
│   ├── app.js
│   ├── style.css
│   └── imagens/
├── backend/                  # PHP, API JSON, PDO e SQL
│   ├── api/
│   │   ├── auth.php
│   │   ├── profile.php
│   │   ├── negotiations.php
│   │   ├── vehicles.php                 # consulta e CRUD REST
│   │   └── admin/                       # gestão de contas e negociações
│   ├── config/
│   │   ├── db.php
│   │   ├── database.sql
│   │   ├── migrar_pagamentos_para_negociacoes.sql
│   │   ├── inserts.sql                  # veículos de exemplo com imagens externas
│   │   └── database.config.php          # configuração local opcional, ignorada pelo Git
│   └── includes/api.php
├── index.html                # redireciona à entrada do front-end
└── README.md
```

### Endpoints principais

- `auth.php`: `GET` retorna sessão/token CSRF; `POST` com `action=login`, `register` ou `logout`.
- `admin/users.php`: `GET` lista, `POST` cria, `PUT` edita e `DELETE` remove contas; exige sessão de administrador.
- `profile.php`: `GET` consulta perfil, negociações e lojas; `PUT` atualiza nome, e-mail, região e senha.
- `vehicles.php`: `GET` lista/consulta; `POST` cria; `PUT` edita; `DELETE` remove. Escritas exigem perfil administrador.
- `negotiations.php`: `POST` registra o interesse do cliente em um veículo.
- `admin/negotiations.php`: `GET` lista negociações; `PUT` atualiza o status; exige sessão de administrador.

O backend aplica autenticação/autorização, validação CSRF e validação dos dados. A proteção não depende apenas de esconder telas no navegador.

## Funcionalidades

- Cadastro, login e logout com sessão PHP; senhas armazenadas com `password_hash`.
- Cadastro público sempre cria clientes; somente administradores podem criar contas de cliente ou administrador no painel.
- Perfil para editar nome, e-mail, região e senha, acompanhar negociações e comparar lojas próximas.
- Catálogo, galeria e tabela técnica alimentados pelos mesmos dados do banco.
- Os 14 artigos usam fotos do Unsplash armazenadas em `frontend/imagens/artigos/`; a tela de negociação mostra o veículo escolhido.
- Acesso administrativo separado, com gerenciamento de contas e veículos.
- CRUD de veículos por perfil administrativo, com upload validado de imagens.
- Formulário de negociação com nome, interesse, telefone, e-mail e região; o administrador acompanha a fila e atualiza o status.
- Lojas demonstrativas no DF e entorno, com distância aproximada baseada na região do cliente e link para o mapa.

**Negociação demonstrativa:** não há integração financeira. A solicitação registra os dados de contato e o veículo para acompanhamento pelo administrador.

## Observações para a entrega

- Revisar os wireframes para incluir login/cadastro, perfil, administração e negociação.
- O site tem foco atual em catálogo de veículos. Peças, acessórios, manutenção e revisão aparecem no briefing institucional, mas ainda não possuem telas ou cadastro funcional.
