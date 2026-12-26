#!/usr/bin/env bash
# Lança uma versão: exporta, marca no git e publica no GitHub, onde o atualizador do jogo procura.
# Uso: tools/release.sh 1.0.1 "o que mudou". Rode os testes e registre as mudanças antes.
set -e
cd "$(dirname "$0")/.."
v="$1"; notes="$2"
[[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && -n "$notes" ]] || { echo 'Uso: tools/release.sh 1.0.1 "o que mudou"'; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "Há mudanças sem registrar."; exit 1; }
sed -i "s|^config/version=.*|config/version=\"$v\"|" project.godot
sed -i "s|^application/\(file\|product\)_version=.*|application/\1_version=\"$v.0\"|" export_presets.cfg
rm -f build/BuracoSemFundo.exe
godot --path . --export-release Windows
[ -s build/BuracoSemFundo.exe ] || { echo "A exportação falhou."; exit 1; }
git diff --quiet || git commit -qam "Versão $v"
git tag "v$v"
git push origin main "v$v"
gh release create "v$v" build/BuracoSemFundo.exe --verify-tag --title "Buraco Sem Fundo $v" --notes "$notes"
