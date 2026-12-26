import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../models/chat_models.dart';

class AiChatReply {
  const AiChatReply({required this.reply, required this.actionChips});
  final String reply;
  final List<AiActionChip> actionChips;
}

class AiChatRepository {
  AiChatRepository(this._client);
  final DioClient _client;

  Future<AiChatReply> sendMessage({
    required String message,
    required List<Map<String, dynamic>> cartSummary,
    Map<String, dynamic>? activeOrder,
    required List<Map<String, String>> history,
  }) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        '/ai/chat',
        data: {
          'message': message,
          'cart': cartSummary,
          'activeOrder': activeOrder,
          'history': history,
        },
      );
      final data = res.data ?? const {};
      final chips = (data['actionChips'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AiActionChip.fromJson)
          .toList();
      return AiChatReply(
        reply: data['reply'] as String? ?? 'أهلاً بك في R7 Burger! كيف أساعدك؟',
        actionChips: chips,
      );
    } catch (e) {
      throw ApiException(
        _client.extractErrorMessage(
          e,
          fallback: 'تعذّر الاتصال بالمساعد الذكي حالياً. يرجى المحاولة لاحقاً.',
        ),
      );
    }
  }
}

final aiChatRepositoryProvider = Provider<AiChatRepository>(
  (ref) => AiChatRepository(ref.watch(dioClientProvider)),
);
