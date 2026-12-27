import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class JRAVpnPage extends StatelessWidget {
  const JRAVpnPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('JRA VPN')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.accent.withOpacity(.35)),
            ),
            child: const Column(
              children: [
                Icon(Icons.shield_outlined, size: 58, color: AppTheme.accent),
                SizedBox(height: 16),
                Text('CAMADA DE PRIVACIDADE', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold)),
                SizedBox(height: 12),
                Text('Preparado para receber um túnel VPN real.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const ListTile(
            leading: Icon(Icons.info_outline, color: AppTheme.accent),
            title: Text('Estado da conexão'),
            subtitle: Text('Não conectado — nenhum túnel VPN está ativo.'),
          ),
          const Divider(color: Colors.white12),
          const ListTile(
            leading: Icon(Icons.lock_outline, color: AppTheme.accent),
            title: Text('Privacidade'),
            subtitle: Text('Esta tela ainda não altera sua rota de rede nem mascara seu endereço IP.'),
          ),
          const Divider(color: Colors.white12),
          const ListTile(
            leading: Icon(Icons.settings_ethernet, color: AppTheme.accent),
            title: Text('Próxima etapa técnica'),
            subtitle: Text('Integrar um cliente WireGuard licenciado e o serviço Android VpnService, com consentimento do sistema.'),
          ),
          const SizedBox(height: 12),
          const Text('Importante: a interface não afirma proteger o tráfego enquanto o mecanismo VPN nativo não estiver integrado e validado.', style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.5)),
        ],
      ),
    );
  }
}
