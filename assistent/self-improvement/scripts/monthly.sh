#!/bin/bash
# Месячная сводка самообучения (pre-run задачи планировщика, 1-го числа): коммиты в каталоге скилов
# git-репозитория профиля за прошлый календарный месяц. Вывод уходит в промпт задачи.
# Запуск: monthly.sh <репозиторий профиля> [каталог скилов внутри него, по умолчанию skills]. Нужен GNU date.
set -u
P=$(cd "${1:?репозиторий профиля}" && pwd); S=${2:-skills}
cd "$P" || exit 1
since=$(date -d "$(date +%Y-%m-01) -1 month" +%Y-%m-01)
until=$(date +%Y-%m-01)
echo "Профиль: $(basename "$P"). Период: с $since по $(date -d "$until -1 day" +%Y-%m-%d)."
if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "Git-репозитория профиля нет — сводку сделать не из чего."
  exit 0
fi
# Корневой коммит — исходное состояние при заведении репозитория, не «выученное за месяц».
rng="$(git rev-list --max-parents=0 HEAD 2>/dev/null | head -1)..HEAD"; [ "$rng" = "..HEAD" ] && rng=HEAD
n=$(git log $rng --since="$since 00:00" --until="$until 00:00" --format=%h -- "$S" | wc -l)
echo "Коммитов с изменениями в $S/: $n."
[ "$n" -eq 0 ] && exit 0
echo
echo "## Изменённые файлы"
git log $rng --since="$since 00:00" --until="$until 00:00" --format= --name-status -- "$S" | sort -u -k2
echo
echo "## Диф за месяц (добавленные и удалённые строки)"
# shortcut: обрезка по 120 000 символов, сводка неполная при очень большом месяце; тогда делить на недели
git log $rng --since="$since 00:00" --until="$until 00:00" --reverse -p --format='%n=== %h %ad %s' --date=short -- "$S" \
  | head -c 120000
