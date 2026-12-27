import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/config/jra_config.dart';
import '../../core/audio/jra_sound_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext context, Widget page) {
    JRASoundService.instance.navigation();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        title: const Text(
          'IA JRA',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 18),
            child: Icon(Icons.memory, color: AppTheme.accent),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // JRA_RETURN_BANNER_V1
          Padding(
            padding: const EdgeInsets.only(bottom: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) =>
                      const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFFFFF),
                      Color(0xFFBFC2CC),
                      Color(0xFFF4F1E9),
                      Color(0xFF858995),
                      Color(0xFFE4E5EB),
                    ],
                    stops: [0.0, 0.24, 0.48, 0.73, 1.0],
                  ).createShader(bounds),
                  child: const Text(
                    'O projeto voltará',
                    maxLines: 2,
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      height: 1.2,
                      shadows: [
                        Shadow(
                          color: Color(0x806D6685),
                          blurRadius: 12,
                          offset: Offset(0, 3),
                        ),
                        Shadow(
                          color: Color(0x40FFFFFF),
                          blurRadius: 2,
                          offset: Offset(0, -1),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Jefferson Rhuan de Andrade',
                  style: TextStyle(
                    color: Color(0xFFAAA7B8),
                    fontFamily: 'serif',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.7,
                  ),
                ),
              ],
            ),
          ),

            const SizedBox(height: 25),
            const Text(
              'PROJECT 1.1',
              style: TextStyle(
                color: AppTheme.accent,
                letterSpacing: 4,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'O futuro começa aqui.',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              'Seu ambiente pessoal de inteligência e tecnologia.',
              style: TextStyle(color: Colors.grey.shade500),
            ),
            const SizedBox(height: 35),
            _panel(
              context,
              icon: Icons.auto_awesome,
              title: 'JRA ASSISTANT',
              subtitle: 'Acesse seu ambiente de inteligência.',
              page: const AssistantPage(),
            ),
            const SizedBox(height: 15),
            _panel(
              context,
              icon: Icons.extension,
              title: 'SYSTEM MODULES',
              subtitle: 'Explore os módulos do sistema.',
              page: const ModulesPage(),
            ),
            const SizedBox(height: 15),
            _panel(
              context,
              icon: Icons.settings_outlined,
              title: 'SYSTEM SETTINGS',
              subtitle: 'Informações e configurações.',
              page: const SettingsPage(),
            ),
            const Spacer(),
            Center(
              child: Text(
                'IA JRA PROJECT 1.1',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _panel(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => _open(context, page),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.accent, size: 27),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white38,
                size: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _ChatMessage {
  final String text;
  final bool isUser;

  const _ChatMessage({required this.text, required this.isUser});
}

class _AssistantPageState extends State<AssistantPage> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  final List<_ChatMessage> messages = [];
  final List<Map<String, String>> conversationHistory = [];
  bool isLoading = false;
  bool serverOnline = false;
  bool aiReady = false;
  bool checkingServer = false;

  String get _baseUrl => jraApiBaseUrl.replaceAll(RegExp(r'/+ {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = controller.text.trim();
    if (text.isEmpty || isLoading) return;
    if (jraApiBaseUrl.trim().isEmpty) {
      setState(() => messages.add(const _ChatMessage(
        text: 'O servidor online da JRA ainda não foi vinculado ao aplicativo.',
        isUser: false,
      )));
      return;
    }

    setState(() {
      messages.add(_ChatMessage(text: text, isUser: true));
      conversationHistory.add({'role': 'user', 'content': text});
      isLoading = true;
    });
    controller.clear();

    final client = HttpClient();
    try {
      final request = await client.postUrl(
        _chatUri,
      ).timeout(const Duration(seconds: 15));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'messages': conversationHistory}));

      final response = await request.close().timeout(
        const Duration(seconds: 100),
      );
      final body = await utf8.decoder.bind(response).join();
      final data = jsonDecode(body);

      if (response.statusCode != 200) {
        throw Exception(data['error'] ?? 'Erro no serviço de IA');
      }

      final reply = (data['reply'] ?? '').toString().trim();
      if (reply.isEmpty) throw Exception('Resposta vazia');

      if (!mounted) return;
      JRASoundService.instance.notification();
      setState(() {
        conversationHistory.add({'role': 'assistant', 'content': reply});
        messages.add(_ChatMessage(text: reply, isUser: false));
      });
    } catch (e) {
      if (!mounted) return;
      JRASoundService.instance.alert();
      setState(() {
        messages.add(_ChatMessage(
          text: 'Falha na conexão: $e',
          isUser: false,
        ));
      });
    } finally {
      client.close(force: true);
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget _messageBubble(_ChatMessage message) {
    return Align(
      alignment: message.isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: message.isUser
              ? AppTheme.accent.withOpacity(0.22)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: message.isUser
                ? AppTheme.accent.withOpacity(0.35)
                : Colors.white12,
          ),
        ),
        child: Text(
          message.text,
          style: const TextStyle(
            color: Colors.white,
            height: 1.45,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JRA ASSISTANT'),
        actions: [
          IconButton(
            tooltip: 'Limpar conversa',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              JRASoundService.instance.click();
              setState(() {
                messages.clear();
                conversationHistory.clear();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            color: AppTheme.surface,
            child: Row(
              children: [
                Icon(
                  Icons.circle,
                  color: aiReady ? Colors.greenAccent : (serverOnline ? Colors.orangeAccent : Colors.redAccent),
                  size: 9,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    checkingServer
                        ? 'VERIFICANDO SERVIDOR JRA...'
                        : aiReady
                            ? 'ONLINE  •  IA GEMINI ATIVA'
                            : serverOnline
                                ? 'SERVIDOR ONLINE  •  API PENDENTE'
                                : jraApiBaseUrl.trim().isEmpty
                                    ? 'AGUARDANDO CONFIGURAÇÃO DO SERVIDOR'
                                    : 'SERVIDOR INDISPONÍVEL',
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 10,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Verificar conexão',
                  visualDensity: VisualDensity.compact,
                  onPressed: checkingServer ? null : _checkServer,
                  icon: const Icon(Icons.refresh, size: 16, color: Colors.white54),
                ),
              ],
            ),
          ),
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: AppTheme.accent,
                            size: 48,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'JRA Assistant',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Seu ambiente de inteligência pessoal.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Envie uma mensagem para iniciar uma conversa.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(18),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return _messageBubble(messages[index]);
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
            decoration: const BoxDecoration(
              color: AppTheme.background,
              border: Border(
                top: BorderSide(color: Colors.white12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Digite uma mensagem...',
                      filled: true,
                      fillColor: AppTheme.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () { JRASoundService.instance.click(); _sendMessage(); },
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ModulesPage extends StatelessWidget {
  const ModulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SYSTEM MODULES')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: const [
          _ModuleTile(
            icon: Icons.auto_awesome,
            title: 'JRA Assistant',
            subtitle: 'Interface do assistente',
          ),
          _ModuleTile(
            icon: Icons.code,
            title: 'Development',
            subtitle: 'Espaço para ferramentas de desenvolvimento',
          ),
          _ModuleTile(
            icon: Icons.memory,
            title: 'System Core',
            subtitle: 'Área de expansão do núcleo do sistema',
          ),
          _ModuleTile(
            icon: Icons.security,
            title: 'Security',
            subtitle: 'Área reservada para ferramentas de segurança',
          ),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ModuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accent, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 5),
                Text(subtitle, style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SYSTEM SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(
            Icons.settings,
            color: AppTheme.accent,
            size: 45,
          ),
          const SizedBox(height: 20),
          const Text(
            'Configurações do sistema',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),
          const ListTile(
            leading: Icon(Icons.palette, color: AppTheme.accent),
            title: Text('Interface'),
            subtitle: Text('Tema Dark / Roxo'),
          ),
          const Divider(color: Colors.white12),
          const ListTile(
            leading: Icon(Icons.info_outline, color: AppTheme.accent),
            title: Text('Versão'),
            subtitle: Text('IA JRA PROJECT 1.1'),
          ),
          const Divider(color: Colors.white12),
          const ListTile(
            leading: Icon(Icons.phone_android, color: AppTheme.accent),
            title: Text('Plataforma'),
            subtitle: Text('Android'),
          ),
        ],
      ),
    );
  }
}
), '');
  Uri get _chatUri => Uri.parse('$_baseUrl/chat');
  Uri get _healthUri => Uri.parse('$_baseUrl/health');

  @override
  void initState() {
    super.initState();
    _checkServer();
  }

  Future<void> _checkServer() async {
    if (jraApiBaseUrl.trim().isEmpty) {
      if (mounted) setState(() { serverOnline = false; aiReady = false; checkingServer = false; });
      return;
    }
    setState(() => checkingServer = true);
    final client = HttpClient();
    try {
      final request = await client.getUrl(_healthUri).timeout(const Duration(seconds: 12));
      final response = await request.close().timeout(const Duration(seconds: 12));
      final body = await utf8.decoder.bind(response).join();
      final data = jsonDecode(body);
      if (mounted) {
        setState(() {
          serverOnline = response.statusCode == 200 && data['status'] == 'online';
          aiReady = serverOnline && data['ai_ready'] == true;
        });
      }
    } catch (_) {
      if (mounted) setState(() { serverOnline = false; aiReady = false; });
    } finally {
      client.close(force: true);
      if (mounted) setState(() => checkingServer = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = controller.text.trim();
    if (text.isEmpty || isLoading) return;

    setState(() {
      messages.add(_ChatMessage(text: text, isUser: true));
      conversationHistory.add({'role': 'user', 'content': text});
      isLoading = true;
    });
    controller.clear();

    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse('http://127.0.0.1:8000/chat'),
      ).timeout(const Duration(seconds: 15));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'messages': conversationHistory}));

      final response = await request.close().timeout(
        const Duration(seconds: 100),
      );
      final body = await utf8.decoder.bind(response).join();
      final data = jsonDecode(body);

      if (response.statusCode != 200) {
        throw Exception(data['error'] ?? 'Erro Qronos');
      }

      final reply = (data['reply'] ?? '').toString().trim();
      if (reply.isEmpty) throw Exception('Resposta vazia');

      if (!mounted) return;
      JRASoundService.instance.notification();
      setState(() {
        conversationHistory.add({'role': 'assistant', 'content': reply});
        messages.add(_ChatMessage(text: reply, isUser: false));
      });
    } catch (e) {
      if (!mounted) return;
      JRASoundService.instance.alert();
      setState(() {
        messages.add(_ChatMessage(
          text: 'Falha na conexão: $e',
          isUser: false,
        ));
      });
    } finally {
      client.close(force: true);
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget _messageBubble(_ChatMessage message) {
    return Align(
      alignment: message.isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: message.isUser
              ? AppTheme.accent.withOpacity(0.22)
              : AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: message.isUser
                ? AppTheme.accent.withOpacity(0.35)
                : Colors.white12,
          ),
        ),
        child: Text(
          message.text,
          style: const TextStyle(
            color: Colors.white,
            height: 1.45,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JRA ASSISTANT'),
        actions: [
          IconButton(
            tooltip: 'Limpar conversa',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              JRASoundService.instance.click();
              setState(() {
                messages.clear();
                conversationHistory.clear();
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            color: AppTheme.surface,
            child: const Row(
              children: [
                Icon(
                  Icons.circle,
                  color: Colors.orange,
                  size: 9,
                ),
                SizedBox(width: 9),
                Text(
                  'OFFLINE  •  API NÃO CONFIGURADA',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 10,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: AppTheme.accent,
                            size: 48,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'JRA Assistant',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Seu ambiente de inteligência pessoal.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Envie uma mensagem para iniciar uma conversa.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(18),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return _messageBubble(messages[index]);
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
            decoration: const BoxDecoration(
              color: AppTheme.background,
              border: Border(
                top: BorderSide(color: Colors.white12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Digite uma mensagem...',
                      filled: true,
                      fillColor: AppTheme.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.accent,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () { JRASoundService.instance.click(); _sendMessage(); },
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ModulesPage extends StatelessWidget {
  const ModulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SYSTEM MODULES')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: const [
          _ModuleTile(
            icon: Icons.auto_awesome,
            title: 'JRA Assistant',
            subtitle: 'Interface do assistente',
          ),
          _ModuleTile(
            icon: Icons.code,
            title: 'Development',
            subtitle: 'Espaço para ferramentas de desenvolvimento',
          ),
          _ModuleTile(
            icon: Icons.memory,
            title: 'System Core',
            subtitle: 'Área de expansão do núcleo do sistema',
          ),
          _ModuleTile(
            icon: Icons.security,
            title: 'Security',
            subtitle: 'Área reservada para ferramentas de segurança',
          ),
        ],
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ModuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accent, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 5),
                Text(subtitle, style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SYSTEM SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(
            Icons.settings,
            color: AppTheme.accent,
            size: 45,
          ),
          const SizedBox(height: 20),
          const Text(
            'Configurações do sistema',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),
          const ListTile(
            leading: Icon(Icons.palette, color: AppTheme.accent),
            title: Text('Interface'),
            subtitle: Text('Tema Dark / Roxo'),
          ),
          const Divider(color: Colors.white12),
          const ListTile(
            leading: Icon(Icons.info_outline, color: AppTheme.accent),
            title: Text('Versão'),
            subtitle: Text('IA JRA PROJECT 1.1'),
          ),
          const Divider(color: Colors.white12),
          const ListTile(
            leading: Icon(Icons.phone_android, color: AppTheme.accent),
            title: Text('Plataforma'),
            subtitle: Text('Android'),
          ),
        ],
      ),
    );
  }
}
