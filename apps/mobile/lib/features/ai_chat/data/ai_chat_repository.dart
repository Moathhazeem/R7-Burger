import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../models/chat_models.dart';

class AiChatReply {
  const AiChatReply({required this.reply, required this.actionChips, this.sessionId});
  final String reply;
  final List<AiActionChip> actionChips;
  final String? sessionId;
}

class AiChatRepository {
  AiChatRepository(this._client);
  final DioClient _client;

  Future<AiChatReply> sendMessage({
    required String message,
    required List<Map<String, dynamic>> cartSummary,
    Map<String, dynamic>? activeOrder,
    String? sessionId,
  }) async {
    try {
      final res = await _client.dio.post<Map<String, dynamic>>(
        '/chat',
        data: {
          'message': message,
          if (sessionId != null) 'sessionId': sessionId,
          'cart': cartSummary,
          'activeOrder': activeOrder,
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
        sessionId: data['sessionId'] as String?,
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

  Future<Map<String, dynamic>> fetchHistory(String sessionId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/chat/history', queryParameters: {'sessionId': sessionId},
    );
    return response.data ?? const {};
  }
}

final aiChatRepositoryProvider = Provider<AiChatRepository>(
  (ref) => AiChatRepository(ref.watch(dioClientProvider)),
);
