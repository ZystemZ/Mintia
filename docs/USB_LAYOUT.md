# Layout físico do pendrive Mintia

A ISO sozinha não cria partições adicionais. Depois de gravar a ISO no pendrive, o layout recomendado é:

- `IA_DATA`: 8 GiB, exFAT, acessível pelo Windows; contém configurações e ambientes persistentes.
- `MODELS_OFFLINE`: 8 GiB, exFAT, acessível pelo Windows; recebe os modelos GGUF/safetensors copiados manualmente.
- `MINTIA_OUTPUTS`: todo o espaço restante, exFAT; contém imagens, vídeos e projetos gerados.

Assim, um pendrive de 32 GiB, 64 GiB ou maior usa automaticamente todo o espaço excedente na partição de saídas. As reservas padrão são 8 GiB para `IA_DATA` e 8 GiB para `MODELS_OFFLINE`; o restante vai para `MINTIA_OUTPUTS`.

## Procedimento recomendado

1. No Windows, grave a ISO no pendrive com Rufus ou instale o Ventoy.
2. Inicialize o Mintia pelo pendrive.
3. Abra **Mintia → Preparar partições do pendrive** ou execute `sudo /opt/ia/prepare-pendrive.sh`.
4. Escolha o disco inteiro do pendrive, confira o modelo/tamanho e digite `APAGAR`.
5. O script cria os rótulos `IA_DATA`, `MODELS_OFFLINE` e `MINTIA_OUTPUTS` em exFAT, preservando o boot existente.
6. Reinicie ou desconecte/reconecte o pendrive para o Windows montar as três áreas.

O preparador é destrutivo e recusa o disco que contém o sistema em execução. Mesmo assim, confira o dispositivo antes de confirmar. Não execute em um SSD/HD com arquivos.

## NVIDIA e AMD

Na primeira instalação, o Mintia detecta a RTX 3060 e usa `ubuntu-drivers` para instalar o driver proprietário recomendado pela distribuição. Após reiniciar, tenta ativar o modo persistente da NVIDIA e valida com `nvidia-smi`. Mesa/Vulkan e firmware AMD permanecem instalados para o Radeon integrado do Ryzen 5 5600GT e como fallback caso a NVIDIA esteja ausente ou indisponível.

Drivers proprietários dependem do kernel em uso, Secure Boot e do hardware presente. Portanto, a instalação ocorre na máquina do usuário, não como um driver universal embutido na ISO.
