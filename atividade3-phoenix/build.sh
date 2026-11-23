#!/usr/bin/env bash
# Script de build usado pelo Render (slide 63)
set -o errexit

mix deps.get --only prod
MIX_ENV=prod mix compile
MIX_ENV=prod mix assets.deploy
MIX_ENV=prod mix ecto.migrate
MIX_ENV=prod mix phx.gen.release
MIX_ENV=prod mix release --overwrite
