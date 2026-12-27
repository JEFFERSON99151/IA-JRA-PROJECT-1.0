import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/config/jra_config.dart';
import '../../core/platform/jra_device_telemetry.dart';
import '../../core/theme/app_theme.dart';

class JRAOpsPage extends StatefulWidget {
  const JRAOpsPage({super.key});

  @override
  State<JRAOpsPage> createState() => _JRAOpsPageState();
}

class _JRAOpsPageState extends State<JRAOpsPage> {
  bool _checking = false;
  bool? _online;
  bool? _aiReady;
  int? _latencyMs;
  double? _uptimeSeconds;
  String? _error;
  DateTime? _checkedAt;
  Map<String, Object?>? _deviceMetrics;

  Uri? get _pingUri {
    final configured = jraApiBaseUrl.trim();
    if (configured.isEmpty) return null;
    final normalized = configured.endsWith('/')
        ? configured.substring(0, configured.length - 1)
        : configured;
    final uri = Uri.tryParse('$normalized/ping');
    if (uri == null || !uri.hasScheme || !uri.hasAuthority ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }
    return uri;
  }

  @override
  void initState() {
    super.initState();
    _runCheck();
    _refreshDeviceMetrics();
  }

  Future<void> _refreshDeviceMetrics() async {
    try {
      final metrics = await JRADeviceTelemetry.instance.read();
      if (mounted) setState(() => _deviceMetrics = metrics);
    } catch (_) {
      // Native telemetry is Android-only; the network health panel remains usable.
    }
  }

  Future<void> _runCheck() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    final uri = _pingUri;
    if (uri == null) {
      setState(() {
        _online = false;
        _aiReady = false;
        _uptimeSeconds = null;
        _error = 'URL do backend ausente ou inválida na configuração do aplicativo.';
        _checkedAt = DateTime.now();
        _checking = false;
      });
      return;
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final stopwatch = Stopwatch()..start();
    try {
      final request = await client.getUrl(uri).timeout(const Duration(seconds: 10));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(const Duration(seconds: 10));
      final body = await utf8.decoder.bind(response).join().timeout(const Duration(seconds: 5));
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Resposta de diagnóstico inválida.');
      }
      stopwatch.stop();
      if (!mounted) return;
      setState(() {
        _online = response.statusCode == HttpStatus.ok && decoded['status'] == 'online';
        _aiReady = _online == true && decoded['ai_ready'] == true;
        _latencyMs = stopwatch.elapsedMilliseconds;
        _uptimeSeconds = decoded['uptime_seconds'] is num
            ? (decoded['uptime_seconds'] as num).toDouble()
            : null;
        _checkedAt = DateTime.now();
        if (response.statusCode != HttpStatus.ok) {
          _error = 'O servidor respondeu com HTTP ${response.statusCode}.';
        }
      });
    } on SocketException {
      _setFailure('Não foi possível alcançar o servidor. Verifique a conexão e o endereço configurado.');
    } on FormatException {
      _setFailure('O servidor respondeu, mas o formato do diagnóstico não é válido.');
    } on HttpException {
      _setFailure('Falha durante a comunicação HTTP com o servidor.');
    } catch (_) {
      _setFailure('A verificação falhou ou excedeu o tempo limite.');
    } finally {
      client.close(force: true);
      if (mounted) setState(() => _checking = false);
    }
  }

  void _setFailure(String message) {
    if (!mounted) return;
    setState(() {
      _online = false;
      _aiReady = false;
      _uptimeSeconds = null;
      _error = message;
      _checkedAt = DateTime.now();
      _latencyMs = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _online == null
        ? Colors.white54
        : _online! ? Colors.greenAccent : Colors.redAccent;
    return Scaffold(
      appBar: AppBar(title: const Text('JRA OPS CENTER')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.accent.withOpacity(.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.monitor_heart_outlined, color: AppTheme.accent, size: 25),
                  SizedBox(width: 10),
                  Text('SAÚDE DO SISTEMA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ]),
                const SizedBox(height: 22),
                Row(children: [
                  Icon(Icons.circle, color: _checking ? Colors.orangeAccent : statusColor, size: 11),
                  const SizedBox(width: 9),
                  Expanded(child: Text(
                    _checking ? 'VERIFICANDO SERVIDOR...' :
                    _online == null ? 'AGUARDANDO DIAGNÓSTICO' :
                    _online! ? 'BACKEND ONLINE' : 'BACKEND INDISPONÍVEL',
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, letterSpacing: .8),
                  )),
                ]),
                const SizedBox(height: 12),
                _metric('Motor de IA', _aiReady == null ? 'Não verificado' : _aiReady! ? 'Configurado' : 'Pendente'),
                _metric('Latência', _latencyMs == null ? '—' : '$_latencyMs ms'),
                _metric('Uptime do servidor', _uptimeSeconds == null ? '—' : _formatUptime(_uptimeSeconds!)),
                const Divider(color: Colors.white12, height: 22),
                _metric('CPU do aparelho', _formatPercent(_deviceMetrics?['cpu_usage_percent'])),
                _metric('RAM disponível', _formatMemory(_deviceMetrics)),
                _metric('Bateria', _formatBattery(_deviceMetrics?['battery_percent'])),
                _metric('Última verificação', _checkedAt == null ? '—' : TimeOfDay.fromDateTime(_checkedAt!).format(context)),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Colors.orangeAccent, height: 1.4)),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _checking ? null : () async {
                      await _runCheck();
                      await _refreshDeviceMetrics();
                    },
                    icon: const Icon(Icons.refresh),
                    label: Text(_checking ? 'Verificando...' : 'Executar diagnóstico'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.security_outlined, color: AppTheme.accent),
            title: Text('Diagnóstico seguro'),
            subtitle: Text('Consulta somente a rota pública /ping. Não envia mensagens, não lê variáveis secretas e não exibe chaves de API.', style: TextStyle(color: Colors.white54, height: 1.4)),
          ),
          const Divider(color: Colors.white12),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.hub_outlined, color: AppTheme.accent),
            title: Text('Arquitetura'),
            subtitle: Text('O aplicativo conversa com o backend JRA; o backend faz a chamada ao provedor de IA. Credenciais permanecem no servidor.', style: TextStyle(color: Colors.white54, height: 1.4)),
          ),
        ],
      ),
    );
  }

  String _formatPercent(Object? value) {
    if (value is! num) return '—';
    return '${value.toStringAsFixed(1)}%';
  }

  String _formatBattery(Object? value) {
    if (value is! num) return '—';
    return '${value.round()}%';
  }

  String _formatMemory(Map<String, Object?>? metrics) {
    final total = metrics?['ram_total_bytes'];
    final available = metrics?['ram_available_bytes'];
    if (total is! num || available is! num || total <= 0) return '—';
    final freeGb = available / (1024 * 1024 * 1024);
    final totalGb = total / (1024 * 1024 * 1024);
    return '${freeGb.toStringAsFixed(1)} / ${totalGb.toStringAsFixed(1)} GB';
  }

  String _formatUptime(double seconds) {
    final total = seconds.floor();
    final hours = total ~/ 3600;
    final minutes = (total % 3600) ~/ 60;
    final secs = total % 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m ${secs}s';
    return '${secs}s';
  }

  Widget _metric(String label, String value) => Padding(
    padding: const EdgeInsets.only(top: 9),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(color: Colors.white54))),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
    ]),
  );
}
