#!/bin/bash

: "
Criador : LUCIANO PEREIRA DE SOUZA
Revisor : LUCIANO PEREIRA DE SOUZA
Finalidade : Automatizar instalação de aplicativos flatpaks.
Atualização 1.0 : Primeira edicão
OBS_01 : Verifique a função 'instala_programas' para saber os sistemas compatíveis.
OBS_02 : Siga o padrão da função 'lista_flatpaks' e coloque mais flatpaks na lista.
"
versao="1.0"

# Versionamento
if [ $# -eq 1 ] && [ $1 = "--version" -o $1 = "-V" ]; then
    echo "Versão : $versao"
    exit 1
fi


function verifica_root(){
	if [ ! $(whoami) = root ] ; then
		local mensagem="Usuário não é root!"
		local dica="Tente usar \"sudo ./$0\", antes de executar."
		local dica2="Ou \"sudo bash ./$0\""
		echo -e "\033[31;1m${mensagem}\n\t${dica}\n\t${dica2}\033[0m"
        exit 2
	fi
}


function verifica_systemd(){
	if [ ! -d /run/systemd ]; then
		local mensagem="Seu sistema não tem o \"systemd\" instalado."
		echo -e "\033[31;1m${mensagem}\033[0m"
		exit 1
	fi
}


function verifica_sistema_operacional(){
	# Retorna a primeira letra do sistema operacional.
	local sistema=$(hostnamectl status | \
		      grep "Operating System" | \
		      cut -d: -f2 | sed -E "s|^ *||;s| *$||" | \
		      tr -s " " | cut -d" " -f1
	)
	echo $sistema
}


function instala_programas(){
	# Instala os programas necessários.
	local sistema=$1
	local arch_linux=("Arch" "Manjaro" "BigLinux")
	local debian_linux=("Debian" "Ubuntu" "Linux" "Pop!_OS" "Kali" "Zorin" "elementary")
	local red_hat=("Fedora" "Rocky" "AlmaLinux" "Red")

    
    for x in $arch_linux; do
        if [ "$sistema" = $x ]; then
            dialog_teste=$(command -v dialog | grep -o dialog)
            flatpak_teste=$(command -v flatpak | grep -o flatpak)
            if [ "$dialog_teste" != "dialog" ]; then
                sudo pacman -S dialog --noconfirm
            fi
            if [ "$flatpak_teste" != "flatpak" ]; then
                sudo pacman -S flatpak --noconfirm
            fi

        fi
    done
    for y in $debian_linux; do
        if [ "$sistema" = $y ]; then
            dialog_teste=$(command -v dialog | grep -o dialog)
            flatpak_teste=$(command -v flatpak | grep -o flatpak)
            if [ "$dialog_teste" != "dialog" ]; then
                sudo apt install dialog -y
            fi
            if [ "$flatpak_teste" != "flatpak" ]; then
                sudo apt install flatpak -y
            fi
        fi
    done
        for z in $red_hat; do
        if [ "$sistema" = $z ]; then
            dialog_teste=$(command -v dialog | grep -o dialog)
            flatpak_teste=$(command -v flatpak | grep -o flatpak)
            if [ "$dialog_teste" != "dialog" ]; then
                sudo dnf install dialog -y
            fi
            if [ "$flatpak_teste" != "flatpak" ]; then
                sudo dnf install flatpak -y
            fi
        fi
        
        local mensagem="Programas dialog e flatpak instalados."
        oldTERM=$TERM
        TERM="linux"
        dialog --title "Instalação" --msgbox "$mensagem" 5 $[${#mensagem} + 10]
        TERM=$oldTERM

    done
}

function lista_flatpaks(){
    local flatpaks=$(dialog --stdout \
    --checklist "Escolha os programas para instalar : " 20 80 5 \
    "org.videolan.VLC" "VLC media player" on \
    "io.github.celluloid_player.Celluloid" "Celluloid media player" off \
    "org.gnome.Totem" "Videos media player" off \
    "tv.kodi.Kodi" "Central multimídia Kodi" off \
    "com.mattjakeman.ExtensionManager" "GNOME Extensions" off \
    "com.obsproject.Studio" "OBS Studio" off \
    "com.valvesoftware.Steam" "Plataforma de Jogos Steam" off \
    "net.lutris.Lutris" "Gerenciamento de jogos" off \
    "org.libretro.RetroArch" "Emulador multi-plataforma de jogos" off \
    "com.discordapp.Discord" "Discord" off \
    "org.mozilla.Thunderbird" "Gerencidor de E-mail Thunderbird" off \
    "org.gnome.gedit" "Editor de textos simples" off \
    "com.visualstudio.code" "Editor de Códigos" off \
    "com.jgraph.drawio.desktop" "Criador de Diagramas" off \
    "org.kde.falkon" "Navegador web Falkon" off \
    "org.mozilla.firefox" "Navegador web Firefox" off \
    "com.google.Chrome" "Navegador web Google Chrome" off \
    "com.brave.Browser" "Navegador web Brave" off \
    "com.spotify.Client" "Streaming de músicas Spotify" off \
    "org.gnome.baobab" "Analizador de uso do disco" off \
    "org.audacityteam.Audacity" "Editor de áudio Popular" off \
    "org.kde.kdenlive" "Editor de vídeos KDE" off \
    "org.kde.kate" "Editor de texto simples KDE" off \
    "com.anydesk.Anydesk" "Acesso remoto AnyDesk" off \
    "com.rustdesk.RustDesk" "Acesso remoto RustDesk" off \
    "org.libreoffice.LibreOffice" "Suite de Escritório LibreOffice" off \
    "org.gimp.GIMP" "Manipulador de imagens GIMP" off \
    "org.inkscape.Inkscape" "Editor de vetores Inkscape" off \
    "com.rtosta.zapzap" "Whatapp Aplicativo" off \
    "org.gnome.Evince" "Visualizador de PDF do Gnome" off \
    "org.gnome.Boxes" "Virtualizador de Sistemas" off \
	"com.github.unrud.VideoDownloader" "Download web videos" off \

    )
    echo $flatpaks
}

function instalador_flatpaks(){
    local flatpaks=$@
    echo -e "Flatpaks Instalados!\n" > /tmp/instalador_flatpaks.txt
    
    for f in ${flatpaks[@]}; do
        local conferido=$(flatpak list | flatpak list | grep $f | head -n1 | cut -f2)
        if [ "$conferido" != "$f" ]; then
            sudo flatpak install flathub $f -y
            echo -e "$f foi instalado!" >> /tmp/instalador_flatpaks.txt
        else
            echo -e "Programa \"$f\" já estava instalado." >> \
            /tmp/instalador_flatpaks.txt
        fi
    done

    echo -e "\n\t\tTecle \"ENTER\" para sair" >> /tmp/instalador_flatpaks.txt

    oldTERM=$TERM
    TERM="linux"
    local arquivo=/tmp/instalador_flatpaks.txt
    dialog --title "Visão Geral" --textbox "$arquivo" 20 80
    TERM=$oldTERM
}

function limpa_tela(){
    local mensagem="Limpar a tela do terminal."
    dialog --title "Escolha :" --yesno "$mensagem" 5 $[${#mensagem} + 10]
    if [ $? -eq 0 ]; then
        clear
    fi
}


# Chamada de funções.
verifica_root
verifica_systemd
instala_programas $(verifica_sistema_operacional)
instalador_flatpaks $(lista_flatpaks)
limpa_tela
