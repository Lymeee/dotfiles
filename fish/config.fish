# ~/.config/fish/config.fish

if status is-interactive
    set -g fish_greeting ""
end

# ---------- Aliases ----------
alias ll="ls -lah"
alias la="ls -A"
alias v="nvim"
alias g="git"
alias cat="bat"

# ---------- Functions ----------

function rpw --description 'Restart PipeWire and WirePlumber'
    systemctl --user restart pipewire.service pipewire-pulse.service wireplumber.service
end

function upd --description 'Update system (Arch)'
    sudo pacman -Syu
end

function cls --description 'Clear screen'
    clear
end

function server
    TERM=xterm-256color ssh lymee@192.168.1.116
end

function jplay --description 'Browse and play One Pace in Haruna'
    set api_key "8856b3ed705649319971e2e9d302cf24"
    set base_url "https://media.sakuramiku.dev"
    set series_id "60634915a2b2a39d26c8f4525687d231"

    # Step 1: pick an arc (season)
    echo "Fetching arcs..."
    set season_items (curl -s "$base_url/Shows/$series_id/Seasons?api_key=$api_key&Fields=Id,Name,IndexNumber" | python3 -c "
import sys, json
data = json.load(sys.stdin)
for item in sorted(data['Items'], key=lambda x: x.get('IndexNumber', 0)):
    print(item['Id'] + '|' + item['Name'])
")

    set selected_season (printf '%s\n' $season_items | fzf --delimiter='|' --with-nth=2 --prompt='Arc> ' --query="$argv")
    if test -z "$selected_season"; return; end

    set season_id (echo $selected_season | cut -d'|' -f1)

    # Step 2: pick an episode
    echo "Fetching episodes..."
    set episode_items (curl -s "$base_url/Shows/$series_id/Episodes?api_key=$api_key&SeasonId=$season_id&Fields=Id,Name,IndexNumber" | python3 -c "
import sys, json
data = json.load(sys.stdin)
for item in data['Items']:
    label = 'E{:02d} - {}'.format(item.get('IndexNumber', 0), item.get('Name', ''))
    print(item['Id'] + '|' + label)
")

    set selected_ep (printf '%s\n' $episode_items | fzf --delimiter='|' --with-nth=2 --prompt='Episode> ')
    if test -z "$selected_ep"; return; end

    set ep_id (echo $selected_ep | cut -d'|' -f1)
    set stream_url "$base_url/Videos/$ep_id/stream?api_key=$api_key&static=true"

    echo "Opening in Haruna..."
    haruna $stream_url &
end
