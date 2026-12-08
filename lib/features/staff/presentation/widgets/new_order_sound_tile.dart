import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sabor_politecnico/app/l10n/l10n.dart';
import 'package:sabor_politecnico/features/staff/presentation/viewmodels/new_order_sound_viewmodel.dart';

/// Interruptor «Sonido de pedidos nuevos» (RF-101).
class NewOrderSoundTile extends StatelessWidget {
  const NewOrderSoundTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<NewOrderSoundViewModel, NewOrderSoundState>(
      builder: (context, state) => SwitchListTile(
        key: const Key('staff_sound_switch'),
        secondary: const Icon(Icons.notifications_active_outlined),
        title: Text(l10n.staffNewOrderSoundTitle),
        subtitle: Text(l10n.staffNewOrderSoundSubtitle),
        value: state.enabled,
        onChanged: state.loaded
            ? (value) => context.read<NewOrderSoundViewModel>().setEnabled(
                enabled: value,
              )
            : null,
      ),
    );
  }
}
