import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/store_service.dart';
import '../widgets/ui_kit.dart';

String metodoNombre(String m) {
  switch (m) {
    case 'paypal':
      return 'PayPal';
    case 'tarjeta':
      return 'Tarjeta';
    default:
      return 'Billetera';
  }
}

/// Texto plano del recibo, para copiarlo y pegarlo en un mensaje o correo.
String receiptText(Purchase c) {
  final b = StringBuffer()
    ..writeln('MEMORY HONDURAS - Comprobante de pago')
    ..writeln('Recibo: ${c.numero}')
    ..writeln('Fecha: ${c.fecha}');
  if (c.comprador.isNotEmpty) b.writeln('Jugador: ${c.comprador}');
  b
    ..writeln('Producto: ${c.nombre}')
    ..writeln('Total: ${money(c.monto)}');
  if (c.usd != null) b.writeln('Cobrado en PayPal: ${dollars(c.usd!)}');
  b
    ..writeln('Metodo: ${metodoNombre(c.metodo)}')
    ..writeln('Transaccion: ${c.referencia}');
  if (c.orden != null) b.writeln('Pedido PayPal: ${c.orden}');
  b.writeln('Estado: PAGADO');
  return b.toString();
}

Future<void> copyReceipt(BuildContext context, Purchase c) async {
  await Clipboard.setData(ClipboardData(text: receiptText(c)));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Comprobante copiado')),
  );
}

class _Dashed extends StatelessWidget {
  const _Dashed();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final n = (c.maxWidth / 8).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            n,
            (_) => const SizedBox(
              width: 4,
              height: 1.5,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.line),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Recibo con forma de comprobante, se usa al pagar y en el historial.
class ReceiptCard extends StatelessWidget {
  final Purchase purchase;

  const ReceiptCard({super.key, required this.purchase});

  Widget _row(String k, String v, {bool strong = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
                fontSize: strong ? 17 : 13.5,
                color: strong ? AppColors.blue : AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = purchase;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: const BoxDecoration(gradient: AppColors.hero),
            child: Row(
              children: [
                const Icon(Icons.receipt_long_rounded,
                    color: AppColors.gold, size: 34),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Memory Honduras',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'Comprobante de pago',
                        style: TextStyle(color: Color(0xFFD6E4FF), fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'PAGADO',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: Column(
              children: [
                _row('Recibo', c.numero),
                _row('Fecha', c.fecha),
                if (c.comprador.isNotEmpty) _row('Jugador', c.comprador),
                const SizedBox(height: 8),
                const _Dashed(),
                const SizedBox(height: 8),
                _row('Producto', c.nombre),
                _row('Método de pago', metodoNombre(c.metodo)),
                if (c.usd != null) _row('Cobrado en PayPal', dollars(c.usd!)),
                const SizedBox(height: 8),
                const _Dashed(),
                const SizedBox(height: 8),
                _row('Total', money(c.monto), strong: true),
                const SizedBox(height: 8),
                const _Dashed(),
                const SizedBox(height: 8),
                _row('Transacción', c.referencia),
                if (c.orden != null) _row('Pedido PayPal', c.orden!),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ReceiptScreen extends StatelessWidget {
  final Purchase purchase;

  const ReceiptScreen({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Recibo', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    ReceiptCard(purchase: purchase),
                    const SizedBox(height: 18),
                    GradientButton(
                      label: 'Copiar comprobante',
                      icon: Icons.copy_rounded,
                      onPressed: () => copyReceipt(context, purchase),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
