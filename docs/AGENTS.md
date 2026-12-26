# Mintia Agents

O Mintia inclui um menu central para abrir OpenManus, Hermes Agent e DeerFlow. O menu está disponível em:

- `Mintia Workstation → Abrir Mintia Agents`;
- o menu gráfico do Cinnamon, pelos atalhos individuais;
- o terminal, com `bash /opt/ia/agents/manager.sh`.

Na primeira execução, use o ícone **Mintia — Instalar/Atualizar**. Ele instala as dependências nativas, garante Python 3.13 (via pacote do sistema ou `uv`) e recria ambientes que estejam usando uma versão incompatível. Depois da instalação, use **Mintia — Executar Workspaces**; esse atalho apenas executa os sistemas já preparados.

Os projetos, fontes e runtimes dos três agentes já vêm embutidos na ISO em `/opt/ia`. O preparador do pendrive cria a partição exFAT `IA_DATA` para configurações, runtimes persistentes e modelos, além da partição exFAT `MINTIA_OUTPUTS`, que recebe todo o espaço restante para saídas e projetos. Sem essas partições, o Mintia usa `~/Mintia` como fallback.

Os pesos dos modelos podem ser copiados diretamente pelo Windows para `IA_DATA/MODELS_OFFLINE`. Essa pasta é criada pelo preparador do pendrive. Ao iniciar qualquer ferramenta do Mintia, ela é sincronizada incrementalmente para `IA_DATA/models` (ou `~/Mintia/models`). A estrutura de subpastas é preservada, por exemplo `MODELS_OFFLINE/code/modelo.gguf` vira `models/code/modelo.gguf`.

## Primeira execução

1. Abra **Mintia Agents**.
2. Escolha OpenManus, Hermes Agent ou DeerFlow.
3. O menu aponta por padrão para o endpoint local do Mintia em `http://127.0.0.1:8080/v1`, usando o modelo configurado em `MINTIA_LLM_MODEL`.
4. Para usar outro endpoint compatível com OpenAI, escolha **Configurar endpoint/modelo local** ou defina `MINTIA_LLM_BASE_URL` e `MINTIA_LLM_MODEL`.

No menu de agentes, a opção **Alternar início automático** cria ou remove o autostart do usuário. Quando ativado, o DeerFlow é iniciado junto com a sessão gráfica e a interface local é aberta automaticamente.

Os runtimes offline ficam em `/opt/ia/agents-venv`; somente os pesos dos modelos ficam fora da ISO. O fallback **Instalar/atualizar agentes** permanece disponível para atualizar fontes quando houver Internet.

## Entradas oficiais

- OpenManus: `https://github.com/FoundationAgents/OpenManus`
- Hermes Agent: `https://github.com/NousResearch/hermes-agent`
- DeerFlow: `https://github.com/bytedance/deer-flow`

OpenManus e Hermes Agent têm interface de terminal. DeerFlow pode ser iniciado sem Docker com `bash /opt/ia/agents/deerflow.sh --local`; o gateway fica em `http://127.0.0.1:8001` e a interface Next.js em `http://127.0.0.1:3000`.

## Recompor no Windows

Na release, mantenha todos os arquivos na mesma pasta: `Mintia.iso.rar`, `Mintia.iso.r00` e `Mintia.iso.r01`. No WinRAR, abra `Mintia.iso.rar` e extraia a ISO. No 7-Zip, clique com o botão direito em `Mintia.iso.rar` e escolha **7-Zip → Extrair aqui**; ele usará automaticamente os arquivos `.r00` e `.r01`. Não renomeie as extensões nem use arquivos `.part*.rar`.

## Segurança e limites

Os agentes podem ler/escrever arquivos e executar comandos conforme as permissões dos projetos upstream. O diretório de trabalho padrão é a partição de dados do Mintia. Antes de usar automações, navegador, Docker ou mensageria, revise as permissões e as chaves de API do agente escolhido.
