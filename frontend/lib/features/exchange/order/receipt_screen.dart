import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/providers/assessment_provider.dart';
import '../../../data/providers/order_provider.dart';
import 'exchange_header.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  bool _recorded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _recordRecovery());
  }

  Future<void> _recordRecovery() async {
    if (!mounted || _recorded) return;
    _recorded = true;

    final orderProvider = context.read<OrderProvider>();
    if (orderProvider.order == null && !orderProvider.isLoading) {
      await orderProvider.load();
    }
    if (!mounted) return;

    final order = orderProvider.order;
    if (order == null) return;

    await context
        .read<AssessmentProvider>()
        .markRecovered(order.id, order.offer);
  }

  Future<void> _acknowledgeAndGoHome(Order? order) async {
    if (order != null) {
      await context.read<OrderProvider>().acknowledge(order.id);
    }
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final orderProvider = context.watch<OrderProvider>();
    final order = orderProvider.order;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _acknowledgeAndGoHome(order);
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            ExchangeHeader(
              title: 'Recovered',
              onBack: () => _acknowledgeAndGoHome(order),
            ),
            Expanded(
              child: orderProvider.isLoading && order == null
                  ? Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(palette.rust),
                      ),
                    )
                  : order == null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(Space.screenMargin),
                            child: Text(
                              orderProvider.error?.message ??
                                  'Receipt unavailable.',
                              style: textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : _buildReceiptBody(context, order),
            ),
            BottomActionBar(
              primaryLabel: 'Back to home',
              onPrimary: () => _acknowledgeAndGoHome(order),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptBody(BuildContext context, Order order) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(Space.screenMargin),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: Sizes.icon + Space.xl,
                height: Sizes.icon + Space.xl,
                decoration: BoxDecoration(
                  color: palette.ok.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Symbols.check,
                  size: Sizes.icon,
                  color: palette.ok,
                ),
              ),
              const SizedBox(height: Space.lg),
              Text(
                '${order.id} · ${order.handler.name}',
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
              const SizedBox(height: Space.xs),
              Text(
                'Recovery receipt',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: Space.lg),
              Text(
                formatTaka(order.offer.netToUserBdt),
                style: textTheme.displayLarge?.copyWith(color: palette.ink),
              ),
              const SizedBox(height: Space.xs),
              Text(
                'Estimated net recovery.',
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
