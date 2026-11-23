#!/usr/bin/env bash
# Copia os arquivos desta atividade para um projeto gerado com `mix phx.new hello`.
# Uso: ./aplicar.sh ../hello
set -o errexit

DEST="${1:?uso: ./aplicar.sh caminho/do/projeto/hello}"
SRC="$(cd "$(dirname "$0")" && pwd)"

if [ ! -f "$DEST/mix.exs" ] || [ ! -d "$DEST/lib/hello_web" ]; then
  echo "erro: $DEST não parece um projeto Phoenix chamado hello (mix phx.new hello)" >&2
  exit 1
fi

# Router, controller, HTML module e templates
cp -r "$SRC/lib/." "$DEST/lib/"

# Testes
mkdir -p "$DEST/test/hello_web/controllers"
cp "$SRC/test/hello_web/controllers/hello_controller_test.exs" "$DEST/test/hello_web/controllers/"

# Script de build do Render
cp "$SRC/build.sh" "$DEST/build.sh"
chmod +x "$DEST/build.sh"

# CSS e JS: acrescenta ao final dos arquivos gerados (só uma vez)
grep -q "INF321" "$DEST/assets/css/app.css" || cat "$SRC/assets/css/hello.css" >> "$DEST/assets/css/app.css"
grep -q "INF321" "$DEST/assets/js/app.js" || cat "$SRC/assets/js/hello.js" >> "$DEST/assets/js/app.js"

# Título por página (slide 53): o sufixo passa a vir do assign page_title_suffix
ROOT="$DEST/lib/hello_web/components/layouts/root.html.heex"
sed -i 's#suffix=" · Phoenix Framework"#suffix={assigns[:page_title_suffix] || " · Phoenix Framework"}#' "$ROOT"
grep -q "page_title_suffix" "$ROOT" || echo "aviso: troque à mão o suffix do <.live_title> em $ROOT (veja o slide 53)" >&2

echo "Pronto. Agora rode: cd $DEST && mix test && mix phx.server"
