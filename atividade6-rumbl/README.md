# Atividade 6 · Rumbl: autenticação e proteção de perfil

INF321, unidade 4.4. Esta versão é independente das pastas anteriores. Ela mantém a separação entre contexto de contas, controllers, rotas e templates HEEx.

## Executar

Requisitos: Elixir 1.17 ou superior, Erlang/OTP compatível e PostgreSQL em execução. Por padrão, a aplicação usa PostgreSQL em `localhost:5432` com usuário e senha `postgres`; é possível ajustar `PGHOST`, `PGPORT`, `PGUSER` e `PGPASSWORD`.

```sh
cd atividade6-rumbl
mix local.hex --force
mix local.rebar --force
mix setup
mix phx.server
```

Acesse <http://localhost:4000/>. O cadastro cria uma sessão. O menu mostra **My profile** só para usuários autenticados; o login e o logout são tratados por `SessionController`. A senha fica em um campo virtual no formulário, e somente o hash PBKDF2 é persistido.

## Atividade prática (slides 56–57)

- `GET /users/:id/edit` abre o formulário e `PUT /users/:id` salva alterações.
- Nas ações de edição, o controller exige autenticação e depois chama `authorize_user/2`. O plug compara o ID da rota com o ID da sessão e, em caso de divergência, redireciona com **You cannot edit other users** e encerra a requisição com `halt/1`.
- O formulário altera apenas nome e nome de usuário. A ação de atualização usa o usuário autenticado carregado pelo servidor, nunca um ID enviado dentro do formulário.
- `mix test` verifica edição própria, rejeição de acesso a outro perfil, preservação dos dados quando o acesso é negado, cadastro, login e logout.

A aplicação é um exercício local, não um sistema pronto para produção.
