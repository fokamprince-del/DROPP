import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/l10n/contexte_l10n.dart';
import '../../../../shared/theme/espacements.dart';
import '../../../../shared/theme/icons.dart';
import '../../../../shared/widgets/image_reseau.dart';
import '../../data/contenus_vendeur.dart';
import '../../data/produits_vendeur.dart';

/// Choix des produits liés (5 au plus, archivés et rejetés exclus).
class FeuilleProduits extends ConsumerStatefulWidget {
  const FeuilleProduits({
    super.key,
    required this.selection,
    this.maximum = PublicationsVendeurRepository.maxProduitsLies,
  });

  final List<String> selection;
  final int maximum;

  @override
  ConsumerState<FeuilleProduits> createState() => _FeuilleProduitsState();
}

class _FeuilleProduitsState extends ConsumerState<FeuilleProduits> {
  late final _choix = List.of(widget.selection);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final etat = ref.watch(mesProduitsProvider);
    final plein = _choix.length >= widget.maximum;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      builder: (context, defilement) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Espacements.l),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.vendeurProduitsLies(_choix.length, widget.maximum),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, _choix),
                  child: Text(l10n.vendeurValider),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (etat) {
              AsyncData(:final value) => () {
                final liables = value.where((p) => p.liable).toList();
                if (liables.isEmpty) {
                  return Center(child: Text(l10n.vendeurAucunProduit));
                }
                return ListView.builder(
                  controller: defilement,
                  itemCount: liables.length,
                  itemBuilder: (context, i) {
                    final p = liables[i];
                    final coche = _choix.contains(p.id);
                    return CheckboxListTile(
                      value: coche,
                      onChanged: !coche && plein
                          ? null
                          : (v) => setState(
                              () => v == true
                                  ? _choix.add(p.id)
                                  : _choix.remove(p.id),
                            ),
                      secondary: VignetteProduit(url: p.vignetteUrl),
                      title: Text(
                        p.nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                );
              }(),
              AsyncError() => Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(mesProduitsProvider),
                  child: Text(l10n.reessayer),
                ),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

class VignetteProduit extends StatelessWidget {
  const VignetteProduit({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(
        dimension: 44,
        child: url == null
            ? ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: const Center(
                  child: FaIcon(IconesDropp.imagesGalery, size: 16),
                ),
              )
            : ImageReseau(url: url),
      ),
    );
  }
}
