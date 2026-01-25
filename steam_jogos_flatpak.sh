#!/bin/bash

texto='
# Cria a pasta de atalhos locais, caso não exista.
pasta_atalhos="$HOME/.local/share/applications/jogos_steam"
[ -d "$pasta_atalhos" ] || mkdir -p "$pasta_atalhos"


pasta_jogos_steam="$HOME/.var/app/com.valvesoftware.Steam/"
pasta_jogos_steam+=".local/share/applications"


# Copia os atalhos da steam para a pasta local.
if [ -d "$pasta_jogos_steam" ]; then
    for i in "$pasta_jogos_steam"/*; do
        nome_jogo=$(basename "$i")
        if [ ! -f "${pasta_atalhos}/${nome_jogo}" ]; then
            cp "$i" "$pasta_atalhos"
            echo "$nome_jogo Copiado!"
            sed -i "s|Exec=steam|Exec=flatpak run com.valvesoftware.Steam|" \
                "${pasta_atalhos}/$nome_jogo"
        fi

    done
else
    echo -e "Pasta : $pasta_jogos_steam\nNão existe! user: $(whoami)"
    exit 1
fi

# Limpa os jogos que não existem mais.
for a in "$pasta_atalhos"/*; do
    existe=0
    nome_jogo_normal=$(basename "$a")
    for b in "$pasta_jogos_steam"/*; do
        nome_jogo_flatpak=$(basename "$b")
        if [ "$nome_jogo_normal" = "$nome_jogo_flatpak" ]; then
            existe=1
            break
        fi
    done
    if [ $existe -eq 0 ]; then
        rm "$a"
    fi
done


# Atualiza os icones.
pasta_icones="$HOME/.local/share/icons/"
[ -d "$pasta_icones" ] || mkdir "$pasta_icones"

if [ ! -L "$HOME/.local/share/icons/hicolor" ]; then
    ln -s \
    $HOME/.var/app/com.valvesoftware.Steam/.local/share/icons/hicolor/ \
    $HOME/.local/share/icons/
fi


# Atualiza os atalhos.
update-desktop-database $HOME/.local/share/applications
'


function instalar(){
    [ -d "$HOME/.local/bin" ] || mkdir -p "$HOME/.local/bin"
    local script="$HOME/.local/bin/steam_jogos_flatpak.sh"

    echo '#!/bin/bash' | tee "$script" 1> /dev/null
    echo "$texto" | tee -a "$script" 1> /dev/null

    chmod +x "$script"

    servico="[Unit]
Description=Executa assim que uma pasta for alterada.

[Service]
Type=oneshot
ExecStart=$script"

local pasta_steam="$HOME/.var/app/com.valvesoftware.Steam/"
local pasta_steam+=".local/share/applications"


    path="[Unit]
Description=Monitora mudanças na pasta.


[Path]
PathModified=$pasta_steam
# alternativas:
# PathChanged=
# PathExists=
# PathExistsGlob=


Unit=steam_jogos_flatpak.service


[Install]
WantedBy=multi-user.target"

    [ -d $HOME/.config/systemd/user ] || mkdir -p $HOME/.config/systemd/user

    echo "$servico" | \
    tee "$HOME/.config/systemd/user/steam_jogos_flatpak.service" 1> /dev/null
    echo "$path"    | \
    tee "$HOME/.config/systemd/user/steam_jogos_flatpak.path" 1> /dev/null

    systemctl --user daemon-reload
    systemctl --user enable --now steam_jogos_flatpak.path

    function ativador(){
        touch "$pasta_steam/ativado.txt" ; sleep 1
        rm "$pasta_steam/ativado.txt"
    }

    ativador
}

function remover(){
    local comando1=$(systemctl --user is-active steam_jogos_flatpak.path)
    if [ "$comando1" != "inactive" ]; then
        systemctl --user disable steam_jogos_flatpak.path
        systemctl --user stop steam_jogos_flatpak.path
    fi

    local path="$HOME/.config/systemd/user/steam_jogos_flatpak.path"
    local servico="$HOME/.config/systemd/user/steam_jogos_flatpak.service"
    local script="$HOME/.local/bin/steam_jogos_flatpak.sh"

    [ -f "$path" ]    && rm "$path"
    [ -f "$servico" ] && rm "$servico"
    [ -f "$script" ]  && rm "$script"

    systemctl --user daemon-reload
    
    rm $HOME/.local/share/applications/jogos_steam/*
    update-desktop-database $HOME/.local/share/applications
    
}


echo -e "#=== Automatizador de atalhos da steam em flatpak. ===#\n"
echo "Escolha uma opção:"
echo "1. Executa uma vez."
echo "2. Instalar no systemd --user."
echo -e "3. Remover do systemd --user.\n"
read -p "Digite uma escolha : " escolha

steam="$HOME/.var/app/com.valvesoftware.Steam/"
steam+=".local/share/applications"

if [ -d "$steam" ]; then
    case "$escolha" in
        1) eval "$texto" ;;
        2) instalar ;;
        3) remover ;;
        *) echo "Opção \"$escolha\" inválida!" ;;
    esac
else
    echo "Verifique se o steam está instalado via flatpak."
    exit 2
fi







