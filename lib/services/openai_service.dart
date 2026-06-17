import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../config/app_config.dart';
import '../models/dish.dart';
import '../utils/app_exception.dart';

class OpenAiService {
  OpenAiService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  static const _uuid = Uuid();

  Future<List<Dish>> parseMenu(String ocrText) async {
    if (ocrText.trim().isEmpty) {
      throw const AppException('Scan text is empty.');
    }

    try {
      final response = await _client.functions.invoke(
        AppConfig.parseMenuFunction,
        body: {'text': ocrText.trim()},
      );
      if (response.status < 200 || response.status >= 300) {
        throw AppException('Menu parsing failed (${response.status}).');
      }

      final data = response.data;
      if (data is! Map || data['dishes'] is! List) {
        throw const AppException('Menu parsing returned an invalid response.');
      }

      final dishes = (data['dishes'] as List)
          .whereType<Map>()
          .map((row) {
            final map = Map<String, dynamic>.from(row);
            return Dish(
              id: _uuid.v4(),
              name: map['name']?.toString().trim() ?? '',
              description: map['description']?.toString().trim() ?? '',
              price: _toDouble(map['price']),
            );
          })
          .where((dish) => dish.name.isNotEmpty)
          .toList(growable: false);

      if (dishes.isEmpty) {
        throw const AppException('No dishes were identified in this scan.');
      }
      return dishes;
    } on FunctionException catch (error) {
      throw AppException(
        'AI menu parsing is unavailable. Retry shortly.',
        cause: error,
      );
    } on AppException {
      rethrow;
    } catch (error) {
      throw AppException('Unable to parse this menu.', cause: error);
    }
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    final normalized = value?.toString().replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(normalized ?? '') ?? 0;
  }
}
