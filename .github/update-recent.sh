#!/usr/bin/env bash
# 공개 저장소 중 마지막 커밋이 최근인 5개로 README의 RECENT 구간을 갱신한다.
# pushed_at 은 강제 푸시·설정 변경에도 바뀌므로 커밋 날짜를 쓴다.
set -euo pipefail
owner="$1"
rows=$(gh api "users/$owner/repos?per_page=100&type=owner" --jq '
  .[] | select(.fork | not) | select(.name as $n | ["Kevin-innovation","jupyter-lecture"] | index($n) | not)
  | [.name, .html_url, (.homepage // "")] | @tsv' |
while IFS=$'\t' read -r name url home; do
  date=$(gh api "repos/$owner/$name/commits?per_page=1" --jq '.[0].commit.committer.date[:10]' 2>/dev/null || true)
  [ -n "$date" ] && printf '%s\t%s\t%s\t%s\n' "$date" "$name" "$url" "$home"
done | sort -r | head -5)
list=$(while IFS=$'\t' read -r date name url home; do
  line="- [$name]($url)"; [ -n "$home" ] && line="$line · [데모]($home)"
  echo "$line <sub>$date</sub>"
done <<< "$rows")
LIST="$list" perl -0pi -e 's/(<!-- RECENT:START -->\n).*?(<!-- RECENT:END -->)/$1$ENV{LIST}\n$2/s' README.md
