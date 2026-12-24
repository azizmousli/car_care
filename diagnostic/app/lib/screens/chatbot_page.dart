import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/ai_service.dart';
import '../services/chatbot_service.dart' show kGarageTag;
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class _Msg {
  final bool moi;
  String texte;
  bool garage = false;
  final Uint8List? photo;
  _Msg(this.moi, this.texte, {this.photo});
}

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  // Mettre false quand tout fonctionne (cache le détail technique).
  static const bool _debug = true;

  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  final _picker = ImagePicker();
  final List<_Msg> _msgs = [
    _Msg(false,
        'Bonjour ! Dites-moi quel voyant est allumé ou quel problème vous '
        'avez, ou envoyez une photo 📷'),
  ];

  bool _enCours = false;
  bool _enLigne = true;
  Uint8List? _photo;

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _descendre() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  /// Historique envoyé au serveur (les 20 derniers échanges, sans l'accueil).
  List<Map<String, String>> _historique() {
    final l = <Map<String, String>>[];
    for (final m in _msgs.skip(1)) {
      if (m.texte.trim().isEmpty) continue;
      l.add({'role': m.moi ? 'user' : 'assistant', 'content': m.texte});
    }
    return l.length > 20 ? l.sublist(l.length - 20) : l;
  }

  Future<void> _choisirPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (c) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Appareil photo'),
            onTap: () => Navigator.pop(c, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Galerie'),
            onTap: () => Navigator.pop(c, ImageSource.gallery),
          ),
        ]),
      ),
    );
    if (source == null) return;
    try {
      final f = await _picker.pickImage(
          source: source, maxWidth: 1024, imageQuality: 80);
      if (f == null) return;
      final bytes = await f.readAsBytes();
      if (mounted) setState(() => _photo = bytes);
    } catch (e) {
      _snack('Photo impossible : $e');
    }
  }

  void _snack(String t) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  }

  Future<void> _envoyer([String? rapide]) async {
    final texte = (rapide ?? _ctrl.text).trim();
    if (_enCours || (texte.isEmpty && _photo == null)) return;

    final photo = _photo;
    final question = texte.isEmpty ? 'Que signale ce voyant ?' : texte;

    setState(() {
      _msgs.add(_Msg(true, question, photo: photo));
      _msgs.add(_Msg(false, ''));
      _enCours = true;
      _photo = null;
      _ctrl.clear();
    });
    _descendre();

    final reponse = _msgs.last;
    final historique = _historique();
    final b64 = photo == null ? null : base64Encode(photo);

    try {
      var brut = '';
      await for (final t in AiService.instance
          .repondre(historique, imageBase64: b64)) {
        brut += t;
        if (!mounted) return;
        setState(() {
          reponse.garage = brut.contains(kGarageTag);
          reponse.texte = brut.replaceAll(kGarageTag, '').trim();
        });
        _descendre();
      }
      if (reponse.texte.isEmpty) {
        reponse.texte = 'Je n\'ai pas de réponse pour le moment.';
      }
    } catch (e) {
      reponse.texte = 'Une erreur est survenue. Réessayez.';
      if (_debug) reponse.texte += '\n⚠️ Détail : $e';
    } finally {
      if (mounted) {
        setState(() {
          _enLigne = AiService.instance.enLigne;
          _enCours = false;
        });
        _descendre();
      }
    }
  }

  Future<void> _ouvrirGarages() async {
    final uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=garage+automobile');
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) _snack('Impossible d\'ouvrir Google Maps.');
    } catch (_) {
      _snack('Impossible d\'ouvrir Google Maps.');
    }
  }

  Widget _bulle(_Msg m) {
    final attente = !m.moi && m.texte.isEmpty && _enCours;
    return Align(
      alignment: m.moi ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        margin: const EdgeInsets.symmetric(vertical: 5),
        child: GlassCard(
          glow: m.moi ? Neon.cyan : Neon.green,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (m.photo != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(m.photo!, height: 140, fit: BoxFit.cover),
                  ),
                ),
              if (attente)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                SelectableText(m.texte),
              if (m.garage)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: FilledButton.icon(
                    onPressed: _ouvrirGarages,
                    icon: const Icon(Icons.location_on),
                    label: const Text('Garages proches'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _puce(String libelle, String question) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ActionChip(
          label: Text(libelle),
          onPressed: _enCours ? null : () => _envoyer(question),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assistant'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (_enLigne ? Neon.green : Neon.dim)
                      .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _enLigne ? 'IA en ligne' : 'Hors ligne',
                  style: TextStyle(
                      fontSize: 12, color: _enLigne ? Neon.green : Neon.dim),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              children: [for (final m in _msgs) _bulle(m)],
            ),
          ),
          if (_debug && !_enLigne && AiService.instance.derniereErreur != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '⚠️ ${AiService.instance.derniereErreur}',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Neon.dim),
              ),
            ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _puce('Bilan de ma voiture',
                    'Fais-moi un bilan complet de ma voiture'),
                _puce('Entretiens en retard',
                    'Quels entretiens sont en retard ?'),
                _puce('Voyants récurrents', 'Quel voyant revient souvent ?'),
                _puce('Garage proche', 'Je cherche un garage proche'),
              ],
            ),
          ),
          if (_photo != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(_photo!, height: 56, width: 56,
                        fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('Photo prête à envoyer')),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _photo = null),
                  ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.photo_camera),
                    onPressed: _enCours ? null : _choisirPhoto,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _envoyer(),
                      decoration: const InputDecoration(
                          hintText: 'Écrivez votre question...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _enCours ? null : () => _envoyer(),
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
