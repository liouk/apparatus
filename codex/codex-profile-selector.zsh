function codex () {
  emulate -L zsh
  if (( $# )) || [[ ! -o interactive || ! -t 0 || ! -t 2 ]]; then
    command codex "$@"
    return $?
  fi

  local codex_config_dir="${CODEX_HOME:-$HOME/.codex}"
  local profile file choices shortcut index=0
  local -a profiles base_config bindings
  local -a menu_keys=(j k q /)

  profiles=("$codex_config_dir"/*.config.toml(N-.))
  if (( ${#profiles} == 0 )); then
    command codex
    return $?
  fi

  [[ -f "$codex_config_dir/config.toml" ]] && base_config=("$codex_config_dir/config.toml")
  choices=$(
    for file in "${profiles[@]}"; do
      (( ++index ))
      shortcut=' '
      (( index <= 9 )) && shortcut=$index
      printf '%s\t%s\t' "$shortcut" "${${file:t}%.config.toml}"
      awk '
        BEGIN { provider = "openai"; model = "Codex default" }
        FNR == 1 { in_table = 0 }
        /^[ \t]*\[/ { in_table = 1 }
        !in_table && /^[ \t]*model(_provider)?[ \t]*=/ {
          key = $1
          sub(/=.*/, "", key)
          sub(/^[^=]*=[ \t]*/, "")
          if (match($0, /^"[^"]*"|^\047[^\047]*\047/)) {
            value = substr($0, 2, RLENGTH - 2)
            if (key == "model") model = value
            else provider = value
          }
        }
        END { printf "%s\t%s\n", provider, model }
      ' "${base_config[@]}" "$file" || exit $?
    done
  ) || return $?

  for ((index = 1; index <= ${#profiles} && index <= 9; index++)); do
    menu_keys+=("$index")
    bindings+=(--bind "$index:pos($index)+accept")
  done

  profile=$(FZF_DEFAULT_OPTS= FZF_DEFAULT_OPTS_FILE= command fzf \
    --sync --no-input --layout=reverse --height=13 --prompt='Profile> ' \
    --header='Select profile (/ to search)' \
    --bind 'j:down,k:up,q:abort' "${bindings[@]}" \
    --bind "/:show-input+hide-header+unbind(${(j:,:)menu_keys})" \
    --bind "esc:transform:
      if [ \"\$FZF_INPUT_STATE\" = enabled ]; then
        printf '%s\n' 'clear-query+hide-input+show-header+rebind(${(j:,:)menu_keys})'
      else
        printf '%s\n' abort
      fi" \
    --delimiter=$'\t' --tabstop=3 --with-nth=1,2 --nth=2 --accept-nth=2 \
    --preview-window='down:5:wrap' --with-shell='sh -c' \
    --preview 'printf "Provider: %s\nModel: %s\n" {3} {4}' \
    <<< "$choices") || return $?

  command codex --profile="$profile"
}
