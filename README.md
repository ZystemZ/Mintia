# Mintia

Mintia é uma workstation Linux Mint Live para executar IA local de texto, programação, imagem e vídeo a partir de um único pendrive USB 3.0.

O projeto foi pensado para funcionar sem GPU dedicada, com desempenho melhor em GPUs NVIDIA compatíveis. O perfil de referência é Ryzen 5 5600G/GT, 16 GB de RAM e RTX 3060 de 12 GB.

## O que a primeira versão entrega

- Linux Mint Live com Cinnamon.
- Launcher gráfico simples para abrir as ferramentas.
- Menu Mintia Agents com OpenManus, Hermes Agent e DeerFlow, disponível no desktop e no modo texto, com fontes e runtimes embutidos offline.
- Ícones separados para **Instalar/Atualizar** e **Executar Workspaces**, com verificação automática das dependências do sistema e Python 3.13.
- Qwen2.5-Coder 7B em GGUF para texto e programação.
- SD-Turbo via `stable-diffusion.cpp` para imagens 512×512.
- Wan2.1 T2V 1.3B para vídeos curtos em 480p.
- Detecção de CPU, RAM e GPU para mostrar avisos de desempenho.
- Downloads retomáveis dos modelos.
- Persistência separada dos modelos e das saídas.
- Workflow de GitHub Actions para remasterizar a ISO.

## Arquitetura do pendrive

A experiência é um único USB inicializável, mas a ISO não embute os pesos dos modelos dentro do `filesystem.squashfs`. O pendrive contém:

```text
Mintia-USB/
├── Mintia.iso                 # sistema Live customizado
├── persistence.dat            # ext4, cerca de 8 GiB, somente configurações
├── models/                    # modelos baixados pelo usuário
├── outputs/                   # imagens, vídeos e projetos
└── ventoy/                    # configuração de persistência, se usado
```

Essa separação reduz o tempo de boot, evita uma ISO de dezenas de gigabytes e preserva espaço para saídas. Uma ISO com todos os modelos pode ultrapassar limites de publicação do GitHub e é menos confiável em pendrive.

## Requisitos recomendados

| Perfil | Texto/programação | Imagem | Vídeo |
|---|---:|---:|---:|
| CPU, 16 GB RAM, sem GPU | funciona, lento | funciona em CPU, lento | experimental, muito lento |
| RTX 3060 12 GB, 16 GB RAM | funciona | funciona | funciona em 480p, dependendo do backend |
| GPU NVIDIA mais forte | funciona | mais rápido | melhor tempo e resolução |

No Linux Mint, o driver NVIDIA deve estar instalado no sistema usado para executar a ferramenta. A ISO inclui os scripts e binários quando disponíveis, mas não instala automaticamente um driver proprietário para todos os computadores.

## Uso rápido

1. Baixe os volumes RAR4 publicados em uma Release (`Mintia.iso.rar`, `Mintia.iso.r00`, `Mintia.iso.r01`) e extraia a ISO no Windows com WinRAR ou 7-Zip, mantendo todos na mesma pasta.
2. Grave a ISO em um USB com Ventoy.
3. Crie a persistência ext4 conforme a documentação de Ventoy e mantenha cerca de 8 GiB para configurações.
4. Inicie pelo USB e abra `Mintia Workstation` no menu.
5. Na primeira vez, abra **Mintia — Instalar/Atualizar**. O instalador verifica pacotes nativos, instala Python 3.13 quando disponível ou baixa um runtime isolado via `uv`, e recria automaticamente venvs que estejam em Python incompatível.
6. Depois, use **Mintia — Executar Workspaces**. Esse ícone não reinstala dependências; ele inicia os serviços locais e abre a interface disponível.
7. No menu **Mintia Agents**, use a opção de autostart para iniciar os workspaces automaticamente no login.
8. Execute `Mintia Workstation → Baixar modelos` antes do primeiro uso. Os modelos ficam em `~/Mintia/models` ou na partição de dados detectada.
9. Pelo Windows, copie os pesos para `IA_DATA/MODELS_OFFLINE`; ao iniciar o Mintia eles serão copiados automaticamente para a área principal `models`.

Também é possível executar os scripts diretamente:

```bash
bash /opt/ia/baixar_modelos.sh
bash /opt/ia/codigo.sh
bash /opt/ia/imagem.sh "um laboratório futurista, iluminação cinematográfica"
bash /opt/ia/video.sh "uma paisagem montanhosa ao amanhecer"
bash /opt/ia/agents/manager.sh
```

## Build local

O build da ISO precisa ser executado em Ubuntu/Debian com privilégios de montagem e ferramentas `xorriso`, `squashfs-tools`, `rsync`, `curl`, `unsquashfs` e `mksquashfs`.

```bash
sudo apt-get update
sudo apt-get install -y xorriso squashfs-tools rsync curl ca-certificates
MINT_ISO_URL="URL_DA_ISO_OFICIAL_DO_LINUX_MINT" sudo -E bash scripts/build_iso_local.sh
```

O workflow `build-iso.yml` recebe a URL da ISO e um SHA256 opcional por `workflow_dispatch`. Isso evita fixar uma versão de Mint que envelheça sem atualização.

Durante o workflow, `scripts/prepare_binaries.sh` baixa releases pré-compiladas de `stable-diffusion.cpp` e `llamafile` para evitar picos de memória. Os executáveis entram em `/opt/ia/bin` na ISO. A compilação a partir do código-fonte continua disponível com `MINTIA_PREBUILT=0`.

## Licenças e modelos

O código deste repositório é distribuído sob MIT. Linux Mint, llamafile, stable-diffusion.cpp e os modelos têm licenças próprias. Leia os termos de cada modelo antes de uso comercial. Os pesos não são commitados.

Fontes principais: [Linux Mint](https://www.linuxmint.com/download.php), [organização Linux Mint](https://github.com/linuxmint), [Cinnamon](https://github.com/linuxmint/cinnamon.git), [Live Installer](https://github.com/linuxmint/live-installer.git), [llamafile.git](https://github.com/mozilla-ai/llamafile.git), [stable-diffusion.cpp.git](https://github.com/leejet/stable-diffusion.cpp.git), [Qwen2.5-Coder GGUF](https://huggingface.co/Qwen/Qwen2.5-Coder-7B-Instruct-GGUF/resolve/main/qwen2.5-coder-7b-instruct-q4_k_m.gguf), [SD-Turbo](https://huggingface.co/stabilityai/sd-turbo/resolve/main/sd_turbo.safetensors), [Wan2.1 GGUF](https://huggingface.co/samuelchristlie/Wan2.1-T2V-1.3B-GGUF/tree/main) e [Video Companions](https://huggingface.co/off-grid-ai/Video-Companions-GGUF/tree/main).
