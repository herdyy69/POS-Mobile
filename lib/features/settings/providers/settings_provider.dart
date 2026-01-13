import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/supabase_client.dart';

final globalMarginProvider = FutureProvider<double>((ref) async {
  try {
    final response = await SupabaseService.client
        .from('app_settings')
        .select()
        .eq('setting_key', 'global_margin')
        .maybeSingle();

    if (response == null) {
      return 20.0;
    }

    final value = response['setting_value'];

    if (value == null) {
      return 20.0;
    }

    return value is double ? value : (value as num).toDouble();
  } catch (e) {
    return 20.0;
  }
});

final settingsProvider = Provider<SettingsProvider>(
  (ref) => SettingsProvider(),
);

class SettingsProvider {
  Future<void> updateGlobalMargin(double margin) async {
    try {
      await SupabaseService.client.from('app_settings').upsert({
        'setting_key': 'global_margin',
        'setting_value': margin,
      }, onConflict: 'setting_key');
    } catch (e) {
      throw Exception('Failed to update global margin: ${e.toString()}');
    }
  }
}
