import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/rating.dart';
import 'student_id.dart';
import 'targets_data.dart';

/// Thrown when this student already rated the same teacher or event.
class AlreadyRatedException implements Exception {
  const AlreadyRatedException();

  @override
  String toString() => 'You already rated this.';
}

/// Thrown when a rating to edit no longer exists (for example, deleted on
/// another device).
class RatingNotFoundException implements Exception {
  const RatingNotFoundException();

  @override
  String toString() => 'This rating no longer exists.';
}

class RatingService {
  static const _projectId = 'capstone-dano';
  static const _host = 'firestore.googleapis.com';
  static const _docRoot = 'projects/$_projectId/databases/(default)/documents';
  static const _base = '/v1/$_docRoot/ratings';
  static const _headers = {'Content-Type': 'application/json'};

  Uri _uri([Map<String, dynamic>? query]) {
    return Uri.https(_host, _base, query);
  }

  void _check(http.Response res) {
    if (res.statusCode >= 400) {
      throw Exception('Request failed: ${res.statusCode} ${res.body}');
    }
  }

  /// Only the date is saved, not the time of day. An exact timestamp could
  /// be matched against when someone was seen using the app.
  String _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
  }

  Map<String, dynamic> _body(Rating rating) {
    return {
      'fields': {
        'target': {'stringValue': rating.target},
        'stars': {'doubleValue': rating.stars},
        'comment': {'stringValue': rating.comment},
        'createdAt': {'timestampValue': _today()},
      },
    };
  }

  double _number(Map<String, dynamic> value) {
    final raw = value['doubleValue'] ?? value['integerValue'];
    return raw is num ? raw.toDouble() : double.parse('$raw');
  }

  Rating _fromDoc(Map<String, dynamic> doc) {
    final fields = doc['fields'] as Map<String, dynamic>;
    final id = (doc['name'] as String).split('/').last;
    final created = (fields['createdAt'] as Map<String, dynamic>?)?['timestampValue'] as String?;
    return Rating.fromMap(id, {
      'target': (fields['target'] as Map<String, dynamic>)['stringValue'],
      'stars': _number(fields['stars'] as Map<String, dynamic>),
      'comment': (fields['comment'] as Map<String, dynamic>?)?['stringValue'] ?? '',
      'createdAt': created == null ? null : DateTime.tryParse(created)?.toLocal(),
    });
  }

  // ---------------------------------------------------------------- CREATE

  /// Saves a rating. The document ID is the hash of (student, target), so if
  /// this student already rated this target, Firestore answers 409 and we
  /// throw [AlreadyRatedException]. The check and the save are one atomic step.
  Future<void> add(Rating rating, String studentId) async {
    final key = StudentId.keyFor(studentId, rating.target);
    final res = await http.post(
      _uri({'documentId': key}),
      headers: _headers,
      body: json.encode(_body(rating)),
    );
    if (res.statusCode == 409) throw const AlreadyRatedException();
    _check(res);
  }

  // ------------------------------------------------------------------ READ

  /// This student's own ratings, keyed by target name, in one request.
  /// The student is never stored: the app just rebuilds the hashed document
  /// IDs from the typed ID and asks Firestore which of them exist.
  Future<Map<String, Rating>> _mine(String studentId) async {
    final byDoc = {
      for (final t in targets) '$_docRoot/ratings/${StudentId.keyFor(studentId, t.name)}': t.name,
    };

    final res = await http.post(
      Uri.https(_host, '/v1/$_docRoot:batchGet'),
      headers: _headers,
      body: json.encode({'documents': byDoc.keys.toList()}),
    );
    _check(res);

    final mine = <String, Rating>{};
    for (final item in json.decode(res.body) as List) {
      final found = (item as Map<String, dynamic>)['found'] as Map<String, dynamic>?;
      final name = found?['name'] as String?;
      if (found != null && name != null && byDoc.containsKey(name)) {
        mine[byDoc[name]!] = _fromDoc(found);
      }
    }
    return mine;
  }

  /// Which teachers/events this student already rated.
  Future<Set<String>> ratedTargets(String studentId) async {
    return (await _mine(studentId)).keys.toSet();
  }

  /// The student's own ratings, in the same order as the target list.
  Future<List<Rating>> myRatings(String studentId) async {
    final mine = await _mine(studentId);
    return [
      for (final t in targets)
        if (mine.containsKey(t.name)) mine[t.name]!,
    ];
  }

  /// Every rating from every student (used by the Results screen).
  Future<List<Rating>> fetchAll() async {
    final ratings = <Rating>[];
    String? token;

    do {
      final res = await http.get(_uri({
        'orderBy': 'createdAt',
        'pageSize': '300',
        if (token != null) 'pageToken': token,
      }));
      _check(res);

      final data = json.decode(res.body) as Map<String, dynamic>;
      final docs = (data['documents'] as List?) ?? [];
      ratings.addAll(docs.map((d) => _fromDoc(d as Map<String, dynamic>)));
      token = data['nextPageToken'] as String?;
    } while (token != null);

    return ratings;
  }

  // ---------------------------------------------------------------- UPDATE

  /// Changes the stars and comment of this student's own rating. Only those
  /// two fields are sent, so the rest of the document stays as it was.
  Future<void> update(String studentId, String target, double stars, String comment) async {
    final key = StudentId.keyFor(studentId, target);
    final res = await http.patch(
      Uri.https(_host, '$_base/$key', {
        'updateMask.fieldPaths': ['stars', 'comment'],
        'currentDocument.exists': 'true',
      }),
      headers: _headers,
      body: json.encode({
        'fields': {
          'stars': {'doubleValue': stars},
          'comment': {'stringValue': comment},
        },
      }),
    );
    if (res.statusCode == 404) throw const RatingNotFoundException();
    _check(res);
  }

  // ---------------------------------------------------------------- DELETE

  /// Removes this student's rating. Afterwards the student can rate the same
  /// teacher or event again.
  Future<void> delete(String studentId, String target) async {
    final key = StudentId.keyFor(studentId, target);
    final res = await http.delete(Uri.https(_host, '$_base/$key'), headers: _headers);
    _check(res);
  }
}
