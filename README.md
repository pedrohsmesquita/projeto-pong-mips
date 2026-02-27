# Pong

Projeto feito em assembly para a disciplina de Organização e Arquitetura de Computadores. O projeto foi realizado pelos discentes Daiane, Igor, Paulo e Pedro.

## A programação

- O Assembly MIPS foi utilizado para realizar o processamento do jogo. Toda lógica do jogo foi feita em assembly.
- O C serviu como interface para garantir interatividade devido a limitações do MARS. Utilizando a Raylib, foi possível desenhar o jogo na tela e obter as entradas do usuário sem bloquear.

## Como Executar

### Linux
Basta o rodar o script `compilar_para_linux.sh`. O script verificará as dependências para compilar o projeto C com a Raylib. Caso haja dependência, será apresentado opções de instalação para algumas distribuições. O executável gerado será chamado `game`.

### Windows
A maneira mais fácil de executar é utilizando o Code::Blocks 20.03, utilizando a versão do GCC que vem junto a essa instalação do Code::Blocks. O projeto .cbp já está configurado para poder compilar corretamente pela IDE.