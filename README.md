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
O chat usa um modelo remoto via backend Python, sem colocar a chave do provedor dentro do APK.
O backend aceita a variável secreta `GEMINI_API_KEY` e, opcionalmente, `GEMINI_MODEL` (padrão `gemini-2.5-flash`).

### Publicação no Render
- Runtime: Python
- Root Directory: `backend`
- Build Command: `pip install -r requirements.txt`
- Start Command: `python main.py`
- Health Check Path: `/health`
- Environment secret: `GEMINI_API_KEY`
- Model variable: `GEMINI_MODEL=gemini-2.5-flash`

O serviço escuta em `0.0.0.0` na porta fornecida por `PORT`.
Depois que o serviço estiver publicado, defina a variável de repositório `JRA_API_BASE_URL` no GitHub com a URL HTTPS pública do serviço (sem barra final). O workflow injeta esse endereço no APK por `--dart-define`.
