import 'package:flutter/material.dart';

import '../models/card_symbol.dart';
import 'ui_kit.dart';

/// Colección de cartas del juego: símbolos patrios y departamentos de Honduras.
class CardCollection extends StatefulWidget {
  const CardCollection({super.key});

  @override
  State<CardCollection> createState() => _CardCollectionState();
}

class _CardCollectionState extends State<CardCollection> {
  GameMode _mode = GameMode.departamentos;

  Widget _chip(GameMode mode, String label) {
    final selected = _mode == mode;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _mode = mode),
      selectedColor: AppColors.blue,
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: selected ? Colors.white : AppColors.ink,
      ),
      showCheckmark: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSymbols = _mode == GameMode.simbolos;
    final symbols = isSymbols ? HonduranSymbols.all : HonduranDepartments.all;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          icon: Icons.collections_bookmark_rounded,
          text: 'Colección de cartas',
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            _chip(GameMode.departamentos, 'Departamentos'),
            _chip(GameMode.simbolos, 'Símbolos patrios'),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: symbols.map((s) {
            return Container(
              width: 96,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      s.image,
                      width: 80,
                      height: 70,
                      fit: isSymbols ? BoxFit.cover : BoxFit.contain,
                      errorBuilder: (_, _, _) => const SizedBox(
                        width: 80,
                        height: 70,
                        child: Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
