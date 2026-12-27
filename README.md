# IA JRA PROJECT 1.0

Aplicativo Android desenvolvido com Flutter.

## Arquitetura
- app: inicialização do aplicativo
- core: componentes e identidade visual
- modules: módulos independentes
- services: serviços e futura integração de IA
- assets: recursos visuais

## Estado
Versão inicial: estrutura e interface visual.

## Fundos animados por tema

O JRA gera e empacota doze loops MP4 próprios durante o build Android. Cada tema seleciona seu arquivo de vídeo dedicado; os loops são renderizados em 540×960, 12 fps, sem áudio, e ficam disponíveis offline depois da instalação. Os estilos incluem chuva de caracteres Matrix, HUD futurista, grade neon, holograma claro, circuitos, hexágonos, gelo, metal, glitch e variações cromáticas independentes.

## IA online (backend)
O chat usa um modelo remoto por meio de um backend Python, sem colocar credenciais no APK. O backend é compatível com APIs de chat no formato OpenAI e recebe suas configurações somente por variáveis de ambiente:
- `JRA_AI_BASE_URL`: URL base HTTPS do provedor compatível.
- `JRA_AI_API_KEY`: chave secreta do provedor.
- `JRA_AI_MODEL`: identificador do modelo.

### Publicação no Render
- Runtime: Python
- Root Directory: `backend`
- Build Command: `pip install -r requirements.txt`
- Start Command: `python main.py`
- Health Check Path: `/health`
- Environment variables: `JRA_AI_BASE_URL`, `JRA_AI_API_KEY`, `JRA_AI_MODEL`

O serviço escuta em `0.0.0.0` na porta fornecida por `PORT`.
Depois de publicar o serviço e escolher um provedor cujos termos permitam o uso pretendido, defina a variável de repositório `JRA_API_BASE_URL` no GitHub com a URL HTTPS pública do serviço (sem barra final). O workflow injeta esse endereço no APK por `--dart-define`.

## Ecossistema integrado (branch de desenvolvimento)

A branch `feat/jra-integrated-modules` adiciona quatro módulos ao System Modules:

- **JRA VPN:** interface de estado e documentação de integração. Não cria túnel nem altera a rede; o cliente WireGuard/Android VpnService ainda precisa ser integrado e testado antes de anunciar proteção VPN.
- **JRA Development:** editor simples de rascunhos com persistência local. Não executa nem compila código.
- **JRA Intelligence:** caderno local de conhecimento com criação e remoção de notas.
- **JRA Ops Center:** diagnóstico da rota pública `/health`, disponibilidade do backend, estado de configuração do motor de IA e latência. Não envia prompts nem acessa segredos.

Os rascunhos do JRA Development e as notas do JRA Intelligence ficam no armazenamento privado do aplicativo via SharedPreferences. O JRA Ops Center consulta somente o endpoint público de saúde do backend. A integração preserva o chat existente e mantém credenciais exclusivamente no backend.

Esta branch dispara o workflow Android para validar a compilação. Não foi mesclada em `main`; aguarda build e revisão antes de qualquer publicação.
