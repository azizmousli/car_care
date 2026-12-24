import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../config.dart';

/// Client « streaming » : renvoie la réponse de l'IA morceau par morceau.
///
/// [messages] : liste de {'role': 'user'|'assistant', 'content': '...'}.
/// [contexte] : texte des données réelles (véhicule, diagnostics, entretien).
/// [imageBase64] : photo facultative (JPEG encodé en base64).
///
/// Lève une exception en cas d'erreur réseau ou serveur ; l'appelant
/// peut alors basculer sur /api/chat ou sur le mode hors ligne.
class AiStream {
  static Stream<String> repondre({
    required List<Map<String, String>> messages,
    String contexte = '',
    String? imageBase64,
  }) async* {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.postUrl(Uri.parse('$kApiBase/api/stream'));
      req.headers.contentType = ContentType('application', 'json', charset: 'utf-8');
      final body = <String, dynamic>{
        'messages': messages,
        'contexte': contexte,
        if (imageBase64 != null)
          'image': {'mediaType': 'image/jpeg', 'data': imageBase64},
      };
      req.add(utf8.encode(jsonEncode(body)));
      final res = await req.close().timeout(const Duration(seconds: 70));

      if (res.statusCode != 200) {
        final txt = await res.transform(utf8.decoder).join();
        String msg = 'Serveur IA : erreur ${res.statusCode}';
        try {
          msg = (jsonDecode(txt)['erreur'] ?? msg).toString();
        } catch (_) {}
        throw Exception(msg);
      }

      // Une ligne JSON par morceau : {"t":"..."} puis {"done":true}
      await for (final ligne in res
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .timeout(const Duration(seconds: 60))) {
        if (ligne.trim().isEmpty) continue;
        final m = jsonDecode(ligne) as Map<String, dynamic>;
        if (m['erreur'] != null) throw Exception(m['erreur'].toString());
        if (m['t'] != null) yield m['t'] as String;
        if (m['done'] == true) break;
      }
    } finally {
      client.close(force: true);
    }
  }
}
