import 'package:flutter_test/flutter_test.dart';
import 'package:oops/services/local_voice_summary.dart';

void main() {
  const dash = {
    'worker_name': 'Ravi',
    'is_available': true,
    'available_jobs': 10,
    'recommended_jobs': 3,
    'active_applications': 0,
  };

  test('dashboard summary in English reads the real numbers', () {
    final t = LocalVoiceSummary.buildText('dashboard', dash, 'en')!;
    expect(t, contains('Ravi'));
    expect(t, contains('10 jobs'));
    expect(t, contains('3 are recommended'));
    expect(t, contains('available'));
  });

  test('unavailable worker is announced as not available', () {
    final t = LocalVoiceSummary.buildText('dashboard', {...dash, 'is_available': false}, 'en')!;
    expect(t, contains('not available'));
  });

  test('Hindi and Marathi produce Devanagari text', () {
    expect(LocalVoiceSummary.buildText('dashboard', dash, 'hi')!, contains('काम'));
    expect(LocalVoiceSummary.buildText('dashboard', dash, 'mr')!, contains('कामे'));
  });

  test('wallet is deliberately not spoken (placeholder numbers)', () {
    expect(LocalVoiceSummary.buildText('wallet', {'wallet_balance': '₹5,750'}, 'en'), isNull);
  });

  test('marketplace and my_jobs have local summaries', () {
    expect(LocalVoiceSummary.buildText('marketplace', {'total_open_jobs': 4, 'recommended_count': 1}, 'en'),
        contains('4 open jobs'));
    expect(LocalVoiceSummary.buildText('my_jobs', {'active_jobs': 2, 'pending_confirmation': 0, 'completed_jobs': 5}, 'en'),
        contains('2 active jobs'));
  });
}
