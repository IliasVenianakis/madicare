import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

/// One suggestion for the medicine search field.
class DrugSuggestion {
  const DrugSuggestion({
    required this.name,
    this.route = '',
    this.strengths = const [],
  });

  /// Name stored in the medicine, e.g. "Amoxicillin".
  final String name;

  /// Route and form, e.g. "Oral Pill", "Oral Liquid", "Injectable".
  final String route;

  /// Available strengths, e.g. ["250 mg Cap", "500 mg Tab"].
  final List<String> strengths;

  /// Extra text for the list, e.g. "Oral Pill · 250 mg Cap, 500 mg Cap".
  String get details =>
      [route, strengths.join(', ')].where((s) => s.isNotEmpty).join(' · ');
}

/// Medicine name suggestions.
///
/// Source: RxTerms autocomplete API of the U.S. National Library of
/// Medicine (free, no key): https://clinicaltables.nlm.nih.gov/apidoc/rxterms/v3/doc.html
/// RxTerms holds international non-proprietary names (paracetamol is listed
/// as "acetaminophen") and U.S. brand names.
///
/// The Firestore `drugs` collection is used as a fallback when the API
/// cannot be reached, and its names are shown first when they match.
class DrugSearchRepository {
  DrugSearchRepository({http.Client? client, FirebaseFirestore? firestore})
      : _client = client ?? http.Client(),
        _firestore = firestore;

  final http.Client _client;
  final FirebaseFirestore? _firestore;
  List<String>? _localNames;

  static const _endpoint = 'clinicaltables.nlm.nih.gov';
  static const _timeout = Duration(seconds: 6);

  Future<List<DrugSuggestion>> search(String query, {int limit = 20}) async {
    final q = query.trim();
    if (q.length < 2) return const [];

    final local = (await _local())
        .where((n) => n.toLowerCase().startsWith(q.toLowerCase()))
        .map((n) => DrugSuggestion(name: n))
        .toList();

    // The same drug can come once per form (pill, liquid, ...): keep each.
    final seen = <String>{};
    final remote = (await _rxTerms(q, limit))
        .where((d) => seen.add('${d.name.toLowerCase()}|${d.route}'))
        .toList();
    // A local name that the API also knows is shown with the API's details.
    final remoteNames = remote.map((d) => d.name.toLowerCase()).toSet();
    return [
      ...local.where((d) => !remoteNames.contains(d.name.toLowerCase())),
      ...remote,
    ].take(limit).toList();
  }

  Future<List<DrugSuggestion>> _rxTerms(String query, int limit) async {
    try {
      final uri = Uri.https(_endpoint, '/api/rxterms/v3/search', {
        'terms': query,
        'maxList': '$limit',
        'ef': 'STRENGTHS_AND_FORMS',
      });
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) return const [];

      // [total, codes, {extra fields}, [[display], ...]]
      final body = json.decode(response.body) as List<dynamic>;
      final names = (body[1] as List).cast<String>();
      final extras = body[2] is Map
          ? body[2] as Map<String, dynamic>
          : const <String, dynamic>{};
      final strengths = extras['STRENGTHS_AND_FORMS'] as List<dynamic>?;

      return [
        for (var i = 0; i < names.length; i++)
          _fromDisplayName(
            names[i],
            strengths != null && i < strengths.length
                ? [
                    for (final s in strengths[i] as List)
                      if ('$s'.trim().isNotEmpty) '$s'.trim()
                  ]
                : const <String>[],
          ),
      ];
    } catch (e) {
      log('Drug search API not reachable: $e');
      return const [];
    }
  }

  /// "AMOXICILLIN (Oral Pill)" -> name "Amoxicillin", route "Oral Pill"
  DrugSuggestion _fromDisplayName(String display, List<String> strengths) {
    final open = display.indexOf(' (');
    final rawName = open > 0 ? display.substring(0, open) : display;
    final route = open > 0 && display.endsWith(')')
        ? display.substring(open + 2, display.length - 1)
        : '';
    return DrugSuggestion(
      name: _titleCase(rawName),
      route: route,
      strengths: strengths,
    );
  }

  String _titleCase(String s) {
    // Brand names come in capitals ("ARAVA"), generics in lower case.
    if (s != s.toUpperCase() && s != s.toLowerCase()) return s;
    return s
        .toLowerCase()
        .split(' ')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  Future<List<String>> _local() async {
    if (_localNames != null) return _localNames!;
    try {
      final snapshot = await (_firestore ?? FirebaseFirestore.instance)
          .collection('drugs')
          .get()
          .timeout(_timeout);
      _localNames = snapshot.docs
          .map((d) => d.data()['name'])
          .whereType<String>()
          .toList();
    } catch (_) {
      return const []; // try again next time
    }
    return _localNames!;
  }
}
