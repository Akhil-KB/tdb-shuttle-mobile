import 'package:flutter/material.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.tone,
    this.pillKey,
  });

  final String label;
  final StatusTone tone;
  final Key? pillKey;

  @override
  Widget build(BuildContext context) {
    final colors = switch (tone) {
      StatusTone.positive => (
          background: const Color(0xFFE5F4EA),
          foreground: const Color(0xFF1B6B3A),
        ),
      StatusTone.warning => (
          background: const Color(0xFFFFF1D6),
          foreground: const Color(0xFF8A5A00),
        ),
      StatusTone.danger => (
          background: const Color(0xFFF8E4E8),
          foreground: const Color(0xFF8B1E3F),
        ),
      StatusTone.neutral => (
          background: const Color(0xFFECE7E4),
          foreground: const Color(0xFF5C4A4E),
        ),
    };

    return Container(
      key: pillKey,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: colors.foreground,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

enum StatusTone { positive, warning, danger, neutral }
