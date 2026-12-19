# Fontes oficiais e pesos

## Código e sistema

- [llamafile.git](https://github.com/mozilla-ai/llamafile.git): empacotamento e execução local de LLMs.
- [stable-diffusion.cpp.git](https://github.com/leejet/stable-diffusion.cpp.git): inferência C/C++ para imagem e vídeo.
- [Linux Mint](https://www.linuxmint.com/download.php): ISO oficial baixada no workflow.
- [Linux Mint GitHub](https://github.com/linuxmint): organização oficial.
- [Cinnamon](https://github.com/linuxmint/cinnamon.git): desktop Cinnamon.
- [Live Installer](https://github.com/linuxmint/live-installer.git): instalador Live da edição Debian.

## Pesos baixados por `ia/baixar_modelos.sh`

- Código: [Qwen2.5-Coder-7B-Instruct-GGUF](https://huggingface.co/Qwen/Qwen2.5-Coder-7B-Instruct-GGUF/resolve/main/qwen2.5-coder-7b-instruct-q4_k_m.gguf).
- Imagem: [SD-Turbo](https://huggingface.co/stabilityai/sd-turbo/resolve/main/sd_turbo.safetensors).
- Vídeo: [Wan2.1-T2V-1.3B-GGUF](https://huggingface.co/samuelchristlie/Wan2.1-T2V-1.3B-GGUF/tree/main), arquivo `Wan2.1-T2V-1.3B-Q4_K_M.gguf`.
- Vídeo companion: [Video-Companions-GGUF](https://huggingface.co/off-grid-ai/Video-Companions-GGUF/tree/main), arquivos `umt5-xxl-encoder-Q4_K_M.gguf` e `wan_2.1_vae.safetensors`.

Os pesos permanecem fora do Git por tamanho e licenciamento. O download é retomável com `curl --continue-at -`.
