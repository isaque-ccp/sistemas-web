# INF321 — Unidade 4.1: Introdução ao Phoenix Framework

Exercícios da aula "Arquitetura & Primeiros Passos com Phoenix" (Cap. 2 do *Programming Phoenix 1.4*).

Esta pasta guarda só os arquivos que os exercícios criam ou alteram. O resto do projeto é o que o `mix phx.new hello` gera.

## O que foi feito

| Exercício | Slides | Onde |
|---|---|---|
| Desafio prático: `/hello` com rota, controller, HTML module e template | 17–26 | `router.ex`, `hello_controller.ex`, `hello_html.ex`, `hello_html/world.html.heex` |
| Rota dinâmica `/hello/:name` com pattern matching no controller | 27–33 | `router.ex`, `HelloController.world/2` |
| Helper de apresentação `format_name/1` no HTML module | 48–49 | `hello_html.ex` |
| CSS externo | 51 | `assets/css/hello.css` |
| JavaScript alterando `#mensagem` | 52 | `assets/js/hello.js` |
| Título por página (`page_title` + `page_title_suffix`) | 53 | controller + `root.html.heex` (via `aplicar.sh`) |
| **Atividade integradora:** `/saudacao/:lang/:name` com `saudacao/2` e cláusulas para `"pt"` e `"en"` | 75–76 | `router.ex`, `HelloController.saudacao/2`, `hello_html/saudacao.html.heex` |
| Script de build para o Render | 63 | `build.sh` |
| Testes das rotas | — | `test/hello_web/controllers/hello_controller_test.exs` |

Além do que foi pedido:
- Uma terceira cláusula de `saudacao/2` trata idiomas desconhecidos (ex.: `/saudacao/es/lucas`) com uma página 404. Sem ela, o Phoenix lançaria `Phoenix.ActionClauseError`.
- O `format_name/1` capitaliza cada palavra: `/saudacao/pt/joao%20silva` mostra "Olá, Joao Silva!".
- O card da saudação tem botões para trocar entre Português e English.

## Como rodar

Pré-requisitos: Elixir, Erlang, PostgreSQL e o instalador do Phoenix (`mix archive.install hex phx_new`).

```bash
mix phx.new hello
cd hello
mix ecto.create
cd ..
./sistemas-web/atividade3-phoenix/aplicar.sh hello
cd hello
mix test
mix phx.server
```

O `aplicar.sh` copia `lib/`, o teste e o `build.sh` para o projeto, acrescenta o CSS e o JS ao final de `app.css`/`app.js` e ajusta o `<.live_title>` do `root.html.heex`.

URLs para testar:
- http://localhost:4000/hello
- http://localhost:4000/hello/seu_nome
- http://localhost:4000/saudacao/pt/seu_nome
- http://localhost:4000/saudacao/en/seu_nome

## Deploy no Render (requisito suplementar)

1. Suba o projeto `hello` **completo** (depois do `aplicar.sh`) num repositório próprio no GitHub.
2. No Render, crie um PostgreSQL e copie a *Internal Database URL*.
3. Crie um Web Service apontando para o repositório:
   - Runtime: Elixir
   - Build Command: `./build.sh`
   - Start Command: `_build/prod/rel/hello/bin/server`
   - Variáveis: `SECRET_KEY_BASE` (gerada com `mix phx.gen.secret`), `DATABASE_URL` e `PHX_HOST` (o domínio `.onrender.com`).

## Respostas das perguntas da aula

**Como o modelo de atores da BEAM ajuda um servidor recebendo milhares de acessos? (slide 2)**
Cada requisição roda num processo leve e isolado da BEAM. Os processos não compartilham memória e se comunicam por mensagens, então milhares de conexões rodam em paralelo sem locks. Se um processo falha, só aquela requisição cai e o supervisor segue atendendo as outras.

**Se a ação mudar de `:world` para `:index` no roteador, quais arquivos mudam? (slide 26)**
- `hello_controller.ex`: a função `world/2` passa a se chamar `index/2` e chama `render(conn, :index)`.
- `hello_html/world.html.heex` é renomeado para `hello_html/index.html.heex`.
- `hello_html.ex` não muda, porque o `embed_templates "hello_html/*"` pega qualquer template da pasta.

**1. Qual é o papel do pipe (`|>`)?**
Ele passa o resultado de uma função como primeiro argumento da próxima. No Phoenix a requisição inteira é `conn |> endpoint |> router |> pipeline |> controller`, e cada etapa recebe e devolve uma `conn`. O pipe deixa esse fluxo de transformações explícito e fácil de ler.

**2. O que é `%Plug.Conn{}` e por que é imutável?**
É a struct com tudo sobre a requisição (caminho, params, headers) e a resposta (status, corpo). Cada plug devolve uma nova versão dela em vez de alterar a anterior. Assim nenhum plug muda o estado "escondido" de outro, e o fluxo fica previsível e fácil de testar.

**3. Por que os params chegam com chaves String (`%{"name" => name}`) e não Atom?**
Átomos não passam pelo garbage collector da BEAM e a tabela de átomos tem limite. Se o Phoenix convertesse entrada externa em átomos, um atacante poderia mandar milhares de chaves aleatórias até estourar a memória (DoS). Por isso só o código da aplicação converte strings conhecidas em átomos. É o code smell *Dynamic Atom Creation*.

**4. Diferença entre as pipelines `:browser` e `:api`?**
A `:browser` aceita HTML e carrega sessão, flash, layout raiz, proteção CSRF e headers de segurança. A `:api` só aceita JSON e não tem estado: sem sessão, sem cookies, sem CSRF.
