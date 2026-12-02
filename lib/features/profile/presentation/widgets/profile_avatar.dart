import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:sabor_politecnico/app/theme/app_palette.dart';

/// Foto de perfil o, si no hay, las iniciales.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.initials,
    this.photo,
    this.size = 88,
    this.busy = false,
    super.key,
  });

  final String initials;
  final Uint8List? photo;
  final double size;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipOval(
            child: switch (photo) {
              final bytes? => Image.memory(
                bytes,
                key: const Key('profile_photo'),
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => _Initials(initials, size),
              ),
              null => _Initials(initials, size),
            },
          ),
          if (busy)
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.textPrimary.withValues(alpha: 0.4),
              ),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials(this.text, this.size);

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.accentMuted,
    child: Center(
      child: Text(
        text,
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: context.colors.accent,
        ),
      ),
    ),
  );
}
