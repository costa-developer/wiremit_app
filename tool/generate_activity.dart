import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Generates assets/data/activity.json: 1,000 seeded activity items.
/// Run from the repo root: dart run tool/generate_activity.dart
void main() {
  final rng = Random(42);
  const names = [
    'Tariro M.', 'Tendai C.', 'Farai N.', 'Chipo D.', 'Blessing K.',
    'Nyasha P.', 'Tatenda S.', 'Rudo M.', 'Kudzai H.', 'Simba T.',
    'Anesu G.', 'Rutendo L.', 'Takudzwa B.', 'Memory Z.', 'Tapiwa J.',
    'Ruvimbo W.', 'Panashe R.', 'Vimbai F.', 'Tinashe A.', 'Chiedza V.',
  ];
  const statuses = [
    'paid', 'paid', 'paid', 'paid', 'pending', 'failed', 'cancelled',
  ];

  // 08:12 in Harare (UTC+2) is 06:12 UTC.
  var time = DateTime.utc(2026, 12, 11, 6, 12);
  final items = <Map<String, Object>>[];

  for (var i = 0; i < 1000; i++) {
    final first = i == 0;
    items.add({
      'id': 'act_${(i + 1).toString().padLeft(4, '0')}',
      'counterparty': first ? 'Tariro M.' : names[rng.nextInt(names.length)],
      'amount_minor': first ? 10000 : rng.nextInt(49000) + 500,
      'currency': 'USD',
      'direction': first ? 'out' : (rng.nextInt(3) == 0 ? 'in' : 'out'),
      'status': first ? 'pending' : statuses[rng.nextInt(statuses.length)],
      'created_at': time.toIso8601String(),
    });
    time = time.subtract(Duration(minutes: 20 + rng.nextInt(400)));
  }

  File('assets/data/activity.json').writeAsStringSync(jsonEncode(items));
  stdout.writeln('Wrote ${items.length} items.');
}
