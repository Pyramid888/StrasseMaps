import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:strasse/app/widgets/common.dart';
import 'package:strasse/core/i18n/tr_text.dart';
import 'package:strasse/core/core.dart';
import 'package:strasse/data/providers/providers.dart';
import 'package:strasse/domain/domain.dart';

class PlaceCorrectionSheet extends ConsumerStatefulWidget {
  const PlaceCorrectionSheet({super.key, required this.place, required this.proposedPoint});
  final Place place;
  final GeoPoint proposedPoint;

  @override
  ConsumerState<PlaceCorrectionSheet> createState() => _PlaceCorrectionSheetState();
}

class _PlaceCorrectionSheetState extends ConsumerState<PlaceCorrectionSheet> {
  final _note = TextEditingController();
  Uint8List? _evidenceBytes;
  String? _evidenceName;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _chooseEvidence() async {
    final files = await FilePicker.pickFiles(type: FileType.image);
    if (!mounted || files.isEmpty) return;
    final file = files.first;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.isEmpty) {
      showMessage(context, 'Impossible de lire cette image. Choisissez un autre fichier.');
      return;
    }
    if (bytes.length > 10 * 1024 * 1024) {
      showMessage(context, 'La photo doit peser moins de 10 Mo.');
      return;
    }
    setState(() {
      _evidenceBytes = bytes;
      _evidenceName = file.name;
    });
  }

  Future<void> _submit() async {
    final evidence = _evidenceBytes;
    final filename = _evidenceName;
    if (evidence == null || filename == null) {
      showMessage(context, 'Ajoutez une photo justificative pour continuer.');
      return;
    }
    if (_note.text.trim().length < 10) {
      showMessage(context, 'Expliquez le problème en au moins 10 caractères.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(placeCorrectionServiceProvider).submit(
        place: widget.place,
        proposedPoint: widget.proposedPoint,
        evidence: evidence,
        filename: filename,
        note: _note.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      showMessage(context, 'Signalement envoyé. Il sera publié uniquement après vérification.');
    } catch (error) {
      if (mounted) showMessage(context, toFailure(error).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(placeCorrectionServiceProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Signaler un emplacement incorrect', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(widget.place.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text('Position actuelle : ${widget.place.coordsLabel}'),
            Text('Position proposée : ${widget.proposedPoint.lat.toStringAsFixed(6)}, ${widget.proposedPoint.lon.toStringAsFixed(6)}'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : _chooseEvidence,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(_evidence?.name ?? 'Ajouter une photo justificative'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              minLines: 3,
              maxLines: 5,
              maxLength: 2000,
              decoration: const InputDecoration(
                labelText: 'Pourquoi la position est-elle incorrecte ?',
                hintText: 'Décrivez ce que montre la photo et où se trouve réellement le lieu.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 6),
            Text('Le signalement restera privé jusqu’à sa vérification manuelle. Seule une correction approuvée sera partagée avec les utilisateurs Strasse.', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy || !service.secure.isSignedIn ? null : _submit,
                icon: _busy
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.send_rounded),
                label: Text(_busy ? 'Envoi…' : 'Envoyer le signalement'),
              ),
            ),
            if (!service.secure.isSignedIn)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Connectez-vous à Strasse pour envoyer un signalement.', style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}
