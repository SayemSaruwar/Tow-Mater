import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/providers/order_provider.dart';
import 'exchange_header.dart';

enum _TimelineState { done, next, pending }

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  bool _isAdvancing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<OrderProvider>();
      if (provider.order == null && !provider.isLoading) {
        provider.load();
      }
    });
  }

  Future<void> _advanceStep() async {
    if (_isAdvancing) return;
    setState(() => _isAdvancing = true);

    final provider = context.read<OrderProvider>();
    await provider.advance();
    if (!mounted) return;
    setState(() => _isAdvancing = false);

    if (provider.error != null) {
      AppToast.error(context, provider.error!.message);
      return;
    }

    final updated = provider.order;
    if (updated != null && updated.currentStep == OrderStep.recovered) {
      context.go('/orders/${updated.id}/receipt');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final provider = context.watch<OrderProvider>();
    final order = provider.order;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go('/home');
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            ExchangeHeader(
              title: 'Order in progress',
              subtitle: order != null
                  ? '${order.id} · ${order.handler.name}'
                  : widget.orderId,
              onBack: () => context.go('/home'),
            ),
            Expanded(
              child: provider.isLoading && order == null
                  ? Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(palette.rust),
                      ),
                    )
                  : order == null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(Space.screenMargin),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  provider.error?.message ?? 'Order not found.',
                                  style: textTheme.bodyLarge,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: Space.lg),
                                AppButton.primary(
                                  label: 'Retry',
                                  expand: false,
                                  onPressed: () => provider.load(),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _buildTimeline(context, order),
            ),
            if (order != null)
              BottomActionBar(
                primaryLabel: 'Advance step (demo)',
                onPrimary: _isAdvancing ? null : _advanceStep,
                isPrimaryLoading: _isAdvancing,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(BuildContext context, Order order) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final steps = order.timelineSteps;
    final rawIndex = steps.indexOf(order.currentStep);
    final currentIndex = rawIndex < 0 ? 0 : rawIndex;

    return ListView(
      padding: const EdgeInsets.all(Space.screenMargin),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pickup window: ${order.pickupWindow}',
                style: textTheme.bodyMedium?.copyWith(color: palette.muted),
              ),
              const SizedBox(height: Space.lg),
              for (var i = 0; i < steps.length; i++) ...[
                _TimelineRow(
                  label: steps[i].label,
                  state: i <= currentIndex
                      ? _TimelineState.done
                      : (i == currentIndex + 1
                          ? _TimelineState.next
                          : _TimelineState.pending),
                  isLast: i == steps.length - 1,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.state,
    required this.isLast,
  });

  final String label;
  final _TimelineState state;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final Color circleBg;
    final Color circleFg;
    final IconData? icon;
    final String stateLabel;
    final Color stateColor;

    switch (state) {
      case _TimelineState.done:
        circleBg = palette.ok;
        circleFg = Colors.white;
        icon = Symbols.check;
        stateLabel = 'Done';
        stateColor = palette.ok;
      case _TimelineState.next:
        circleBg = palette.rust;
        circleFg = Colors.white;
        icon = Symbols.arrow_forward;
        stateLabel = 'Next';
        stateColor = palette.rust;
      case _TimelineState.pending:
        circleBg = palette.line;
        circleFg = palette.muted;
        icon = null;
        stateLabel = 'Pending';
        stateColor = palette.muted;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: Sizes.icon + Space.xs,
                height: Sizes.icon + Space.xs,
                decoration: BoxDecoration(
                  color: circleBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: icon != null
                    ? Icon(icon, size: Space.lg, color: circleFg)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    constraints: const BoxConstraints(minHeight: Space.xl),
                    color: state == _TimelineState.done
                        ? palette.ok
                        : palette.line,
                  ),
                ),
            ],
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: isLast ? 0 : Space.lg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: textTheme.titleSmall?.copyWith(
                        color: state == _TimelineState.pending
                            ? palette.muted
                            : palette.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Text(
                    stateLabel,
                    style: textTheme.labelSmall?.copyWith(color: stateColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
