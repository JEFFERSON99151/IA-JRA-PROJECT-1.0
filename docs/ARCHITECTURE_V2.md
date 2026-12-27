# IA JRA PROJECT — arquitetura híbrida V2

## Regra de preservação

A V2 é aditiva. A navegação Flutter, Material Design, SharedPreferences,
AudioPlayers, Video Player, backend Python atual, Render e GitHub Actions
permanecem como base. Nenhuma tela ou módulo original é removido.

## Camadas adicionadas nesta branch

### Flutter / Android
- `sqflite`: histórico de mensagens, cartuchos de prompt, logs do Ops Center e
  documentos extraídos para busca local.
- `flutter_secure_storage`: segredos locais criptografados com suporte
  Android Keystore. A API de cofre exige autenticação local antes de operações
  de leitura/escrita/remoção.
- `local_auth`: autenticação biométrica ou credencial de desbloqueio do aparelho.
- Tela JRA Security Vault integrada às configurações para salvar, ler e remover credenciais após autenticação local.
- `MethodChannel("jra/native")`: telemetria somente leitura de CPU, RAM,
  bateria e identificação do dispositivo. Nenhuma execução arbitrária de shell.
- `FlutterFragmentActivity`: host Android exigido pelo fluxo de autenticação.
- Shader GLSL `shaders/jra_neon_glow.frag` e widget reutilizável
  `JRAGlassGlow`, com backdrop blur e overlay GPU. O shader é uma camada
  opcional; o Material continua responsável por layout e acessibilidade.

### Persistência
- SharedPreferences continua reservado a preferências pequenas.
- As notas antigas do JRA Intelligence são importadas de forma idempotente para SQLite; a chave antiga permanece intacta como cópia de segurança.
- O JRA Assistant salva mensagens localmente e restaura a conversa mais recente; limpar a tela inicia uma nova conversa sem apagar o histórico anterior.
- SQLite usa schema versionado e tabelas independentes para conversas,
  prompts, telemetria e documentos.
- A busca RAG desta etapa é lexical local (LIKE com parâmetros). Ainda não é
  busca vetorial/embeddings, nem extrai PDF por conta própria.

### Backend assíncrono
- `backend/main.py` permanece como entrypoint compatível com o serviço Render
  atual.
- `backend/asgi.py` adiciona uma API FastAPI opcional, com rotas:
  - `GET /v2/health`
  - `POST /v2/chat`
  - `POST /v2/chat/stream` (Server-Sent Events)
- Provedores OpenAI-compatible configuráveis no servidor: Groq, OpenRouter e
  Gemini. O modelo e as chaves são definidos por variáveis de ambiente; nunca
  pelo APK.
- A branch não muda automaticamente o comando de inicialização do Render.
  Primeiro valide os testes e depois faça o cutover explícito para ASGI.

## Configuração de provedores para o runtime ASGI

Defina no ambiente privado do serviço Render, conforme o provedor usado:

- `JRA_DEFAULT_PROVIDER=groq` (ou `openrouter` / `gemini`)
- `GROQ_API_KEY` e `GROQ_MODEL`
- `OPENROUTER_API_KEY` e `OPENROUTER_MODEL`
- `GEMINI_API_KEY` e `GEMINI_MODEL`

Configure somente as credenciais do provedor que pretende usar. Não coloque
chaves no Dart, no repositório, em logs ou em mensagens de diagnóstico.

Depois de validar a branch, o comando ASGI será:

```bash
cd backend
uvicorn asgi:app --host 0.0.0.0 --port "$PORT"
```

A migração do Render deve ser uma alteração deliberada de start command, não
uma substituição automática do serviço estável.

## Build Android / CI

O workflow executa:
1. Instalação das dependências do backend e testes Python.
2. Geração do projeto Android Flutter.
3. Execução de `tool/configure_android_native.py` para criar a ponte Kotlin,
   habilitar permissão biométrica e configurar minSdk 23.
4. Build release e upload do APK como artefato.

Comando local depois de gerar o projeto Android:

```bash
flutter pub get
flutter build apk --release --dart-define=JRA_API_BASE_URL=https://ia-jra-api.onrender.com
```

## Itens ainda não ativados

- Supabase Flutter v3: cliente de sincronização opcional preparado por `JRA_SUPABASE_URL` e `JRA_SUPABASE_PUBLISHABLE_KEY`. Sem essas definições, o app segue offline. O bootstrap SQL aplica RLS e restringe cada backup ao próprio `auth.uid()`. A sincronização exige sessão autenticada; ainda não há tela de login nem projeto Supabase vinculado.
- Rust/C++ FFI: não há biblioteca nativa compilada nesta etapa. A ponte Kotlin
  cobre apenas telemetria nativa segura.
- PDF: o banco armazena texto extraído, mas a extração de PDF e seleção de
  arquivos ainda precisam de uma camada dedicada.
- Streaming Flutter: o endpoint SSE está preparado; a tela Assistant ainda
  precisa consumir eventos de streaming.
- SoLoud: AudioPlayers foi preservado; não foi introduzido um segundo motor de
  áudio antes de medir latência no aparelho.
- 120 fps: não é garantido; depende da tela, GPU, taxa de atualização e
  orçamento de frame do dispositivo.

## Ferramentas de engenharia

Context7 foi consultado para as APIs de Flutter MethodChannel, sqflite,
flutter_secure_storage e local_auth. O check Graphify do repositório pode
continuar analisando o grafo de dependências e os impactos dos arquivos novos.
