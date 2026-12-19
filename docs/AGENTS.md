# Mintia Agents

O Mintia inclui um menu central para abrir OpenManus, Hermes Agent e DeerFlow. O menu está disponível em:

- `Mintia Workstation → Abrir Mintia Agents`;
- o menu gráfico do Cinnamon, pelos atalhos individuais;
- o terminal, com `bash /opt/ia/agents/manager.sh`.

Os projetos e ambientes ficam fora da ISO, em `IA_DATA/agents` quando a partição de dados for detectada, ou em `~/Mintia/agents` como fallback. Assim, a ISO permanece inicializável e os agentes podem ser atualizados sem remasterizar o sistema.

Os pesos dos modelos podem ser copiados diretamente pelo Windows para `IA_DATA/MODELS_OFFLINE`. Ao iniciar qualquer ferramenta do Mintia, essa pasta é sincronizada incrementalmente para `IA_DATA/models` (ou `~/Mintia/models`). A estrutura de subpastas é preservada, por exemplo `MODELS_OFFLINE/code/modelo.gguf` vira `models/code/modelo.gguf`.

## Primeira execução

1. Abra **Mintia Agents**.
2. Escolha **Instalar/atualizar agentes**.
3. Escolha OpenManus, Hermes Agent ou DeerFlow.
4. O menu aponta por padrão para o endpoint local do Mintia em `http://127.0.0.1:8080/v1`, usando o modelo configurado em `MINTIA_LLM_MODEL`.
5. Para usar outro endpoint compatível com OpenAI, escolha **Configurar endpoint/modelo local** ou defina `MINTIA_LLM_BASE_URL` e `MINTIA_LLM_MODEL`.

A instalação baixa os repositórios oficiais e cria ambientes persistentes. As dependências específicas continuam sendo instaladas sob demanda; nenhum código de terceiros ou peso de modelo é embutido no Git ou no `filesystem.squashfs`.

## Entradas oficiais

- OpenManus: `https://github.com/FoundationAgents/OpenManus`
- Hermes Agent: `https://github.com/NousResearch/hermes-agent`
- DeerFlow: `https://github.com/bytedance/deer-flow`

OpenManus e Hermes Agent têm interface de terminal. DeerFlow oferece a interface local em `http://localhost:2026` quando iniciado pelo Docker conforme a documentação oficial.

## Segurança e limites

Os agentes podem ler/escrever arquivos e executar comandos conforme as permissões dos projetos upstream. O diretório de trabalho padrão é a partição de dados do Mintia. Antes de usar automações, navegador, Docker ou mensageria, revise as permissões e as chaves de API do agente escolhido.
