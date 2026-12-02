import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/store_service.dart';
import '../widgets/ui_kit.dart';

/// Pestaña de pagos del administrador: todo lo que han pagado los jugadores.
/// Los pagos con PayPal se separan de las compras de práctica de antes.
class AdminPaymentsTab extends StatefulWidget {
  const AdminPaymentsTab({super.key});

  @override
  State<AdminPaymentsTab> createState() => _AdminPaymentsTabState();
}

class _AdminPaymentsTabState extends State<AdminPaymentsTab> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final resp = await _api.get('/api/admin/pagos', auth: true);
      if (!mounted) return;
      if (resp.ok && resp.data is Map) {
        setState(() {
          _data = Map<String, dynamic>.from(resp.data as Map);
          _error = null;
        });
      } else {
        setState(() => _error = resp.message);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 54, color: AppColors.muted),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 200,
                child: GradientButton(
                  label: 'Reintentar',
                  icon: Icons.refresh_rounded,
                  onPressed: _load,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final d = _data;
    if (d == null) return const Center(child: CircularProgressIndicator());

    final live = d['modo'] == 'live';
    final totalL = (d['totalLempiras'] as num?)?.toDouble() ?? 0;
    final totalUsd = (d['totalDolares'] as num?)?.toDouble() ?? 0;
    final nPaypal = (d['cantidadPaypal'] as num?)?.toInt() ?? 0;
    final nPractica = (d['cantidadPractica'] as num?)?.toInt() ?? 0;
    final nPrueba = (d['cantidadPrueba'] as num?)?.toInt() ?? 0;
    final pagos = ((d['pagos'] as List?) ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.hero,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Cobrado con PayPal',
                        style: TextStyle(color: Color(0xFFD6E4FF), fontSize: 13),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: live ? const Color(0xFF81C784) : AppColors.gold,
                        ),
                      ),
                      child: Text(
                        live ? 'Dinero real' : 'Modo de pruebas',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  money(totalL),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '${dollars(totalUsd)} en $nPaypal pagos',
                  style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          if (nPractica + nPrueba > 0) ...[
            const SizedBox(height: 10),
            Text(
              [
                if (nPrueba > 0) '$nPrueba pagos del sandbox de PayPal',
                if (nPractica > 0) '$nPractica compras de práctica',
              ].join(' y ') +
                  ' no cuentan en el total, porque no fueron dinero real.',
              style: const TextStyle(color: AppColors.muted, fontSize: 12.5),
            ),
          ],
          const SizedBox(height: 16),
          const SectionTitle(icon: Icons.receipt_long_rounded, text: 'Pagos recibidos'),
          const SizedBox(height: 12),
          if (pagos.isEmpty)
            const AppCard(
              child: Text(
                'Todavía no hay pagos.',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          else
            ...pagos.map(_tile),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _tile(Map<String, dynamic> p) {
    final origen = p['origen'];
    final practica = origen == 'practica';
    final prueba = origen == 'prueba';
    final noReal = practica || prueba;
    final usd = (p['usd'] as num?)?.toDouble();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Row(
          children: [
            Icon(
              noReal ? Icons.receipt_long_outlined : Icons.verified_rounded,
              color: noReal ? AppColors.muted : AppColors.success,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${p['producto']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    '${p['usuario']} · ${p['fecha']}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  Text(
                    '${p['numero']} · ${practica ? 'Compra anterior de práctica' : prueba ? 'Prueba en sandbox · ${p['referencia']}' : 'PayPal ${p['referencia']}'}',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  money((p['monto'] as num).toDouble()),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.blue,
                  ),
                ),
                if (usd != null)
                  Text(
                    dollars(usd),
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
