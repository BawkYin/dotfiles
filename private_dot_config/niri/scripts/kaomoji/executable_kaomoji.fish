#!/usr/bin/env fish
# 这是用来选择颜文字的脚本
# 使用 jq,fzf

set --global json_path "$HOME/.config/niri/scripts/kaomoji/kaomoji.json"

set --global categories (jq -r 'keys[]' $json_path)

set --global key (echo $categories | string split " " | fzf)

set --global kaomoji (jq -r ".[\"$key\"][]" $json_path | fzf )

echo -n $kaomoji | wl-copy
