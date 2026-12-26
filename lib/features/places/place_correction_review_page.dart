import 'package:flutter/material.dart' hide Text;
import 'package:strasse/core/i18n/tr_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:strasse/data/providers/providers.dart';

class PlaceCorrectionReviewPage extends ConsumerStatefulWidget {
  const PlaceCorrectionReviewPage({super.key});

  @override
  ConsumerState<PlaceCorrectionReviewPage> createState() => _PlaceCorrectionReviewPageState();
}

class _PlaceCorrectionReviewPageState extends ConsumerState<PlaceCorrectionReviewPage> {
  late Future<List<Map<String, dynamic>>> _pending;
  final Map<String, String> _evidenceUrls = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _pending = ref.read(placeCorrectionServiceProvider).pending();
  }

  Future<void> _review(Map<String, dynamic> item, bool approve) async {
    final id = item['id']?.toString();
    if (id == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(placeCorrectionServiceProvider).review(
        id,
        approve: approve,
        note: approve ? 'Preuve vérifiée manuellement.' : 'Preuve insuffisante ou position non confirmée.',
      );
      if (!mounted) return;
      setState(_reload);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(approve ? 'Correction publiée pour tous les utilisateurs.' : 'Signalement refusé.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _evidence(String path) async {
    if (_evidenceUrls.containsKey(path)) return _evidenceUrls[path];
    final url = await ref.read(placeCorrectionServiceProvider).evidenceUrl(path);
    _evidenceUrls[path] = url;
    return url;
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(placeCorrectionServiceProvider).isReviewer) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modération des lieux')),
        body: const Center(child: Text('Accès réservé à un compte modérateur Strasse.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Corrections à vérifier'),
        actions: [IconButton(onPressed: () => setState(_reload), icon: const Icon(Icons.refresh_rounded))],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _pending,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Text('Impossible de charger les signalements : ${snapshot.error}'));
          final items = snapshot.data ?? const [];
          if (items.isEmpty) return const Center(child: Text('Aucune correction en attente.'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final path = item['evidence_path']?.toString() ?? '';
              final original = '${item['original_lat']}, ${item['original_lon']}';
              final proposed = '${item['proposed_lat']}, ${item['proposed_lon']}';
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['place_name']?.toString() ?? 'Lieu sans nom', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text('Position actuelle : $original'),
                      Text('Position proposée : $proposed'),
                      const SizedBox(height: 8),
                      Text(item['evidence_note']?.toString() ?? ''),
                      const SizedBox(height: 10),
                      if (path.isNotEmpty)
                        FutureBuilder<String?>(
                          future: _evidence(path),
                          builder: (context, image) {
                            if (image.hasError) return const Text('Justificatif indisponible.');
                            if (image.data == null) return const LinearProgressIndicator();
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(image.data!, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Text('Impossible d’afficher la photo.')),
                            );
                          },
                        ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: OutlinedButton(onPressed: _busy ? null : () => _review(item, false), child: const Text('Refuser'))),
                          const SizedBox(width: 10),
                          Expanded(child: FilledButton(onPressed: _busy ? null : () => _review(item, true), child: const Text('Approuver et publier'))),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
