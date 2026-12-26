import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../cart/providers/cart_provider.dart';
import '../../orders/providers/orders_provider.dart';
import '../data/ai_chat_repository.dart';
import '../models/chat_models.dart';

String _timeStamp() {
  try {
    return DateFormat('HH:mm').format(DateTime.now());
  } catch (_) {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }
}

const List<ChatMessage> _initialMessages = [
  ChatMessage(
    id: 'msg-welcome',
    role: 'assistant',
    text:
        'أهلاً بك في R7 Burger! أقدر أرشّح لك أفضل وجبة حسب ذوقك، أشرح لك المكونات والحساسية، أو أطبّق لك أقوى كوبون متاح.',
    timestamp: 'الآن',
    actionChips: [
      AiActionChip(
        id: 'init-1',
        labelAr: 'أفضل وجبة لشخصين',
        type: 'ADD_TO_CART',
        payload: 'item-night-combo',
      ),
      AiActionChip(
        id: 'init-2',
        labelAr: 'طبّق خصم R7WELCOME',
        type: 'APPLY_COUPON',
        payload: 'R7WELCOME',
      ),
      AiActionChip(
        id: 'init-3',
        labelAr: 'اعرض البرجر الحار',
        type: 'FILTER_MENU',
        payload: 'spicy',
      ),
    ],
  ),
];

class AiChatState {
  const AiChatState({
    this.messages = _initialMessages,
    this.loading = false,
    this.sessionId,
  });

  final List<ChatMessage> messages;
  final bool loading;
  final String? sessionId;

  AiChatState copyWith({
    List<ChatMessage>? messages,
    bool? loading,
    String? sessionId,
  }) =>
      AiChatState(
        messages: messages ?? this.messages,
        loading: loading ?? this.loading,
        sessionId: sessionId ?? this.sessionId,
      );
}

class AiChatNotifier extends StateNotifier<AiChatState> {
  AiChatNotifier(this._repo, this._ref) : super(const AiChatState()) {
    _restoreHistory();
  }

  final AiChatRepository _repo;
  final Ref _ref;

  Future<void> _restoreHistory() async {
    final storage = _ref.read(secureStorageProvider);
    final id = await storage.readString('r7_chat_session_v1');
    if (id == null || id.isEmpty) return;
    try {
      final data = await _repo.fetchHistory(id);
      final messages = (data['messages'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();
      if (messages.isNotEmpty) state = state.copyWith(messages: messages, sessionId: id);
    } catch (_) {}
  }

  Future<void> sendMessage(String rawText) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty || state.loading) return;

    final userMsg = ChatMessage(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      role: 'user',
      text: trimmed,
      timestamp: _timeStamp(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      loading: true,
    );

    final cart = _ref.read(cartProvider);
    final ongoingOrder = _ref.read(ordersProvider).ongoingOrder;

    try {
      final reply = await _repo.sendMessage(
        message: trimmed,
        cartSummary: cart.items
            .map((c) => {
                  'name': c.menuItem.nameAr,
                  'qty': c.quantity,
                  'price': c.unitTotal,
                })
            .toList(),
        activeOrder: ongoingOrder == null
            ? null
            : {
                'id': ongoingOrder.id,
                'number': ongoingOrder.orderNumber,
                'status': ongoingOrder.status.name,
                'eta': ongoingOrder.etaMinutes,
              },
        sessionId: state.sessionId,
      );
      final sessionId = reply.sessionId ?? state.sessionId;
      if (sessionId != null) {
        await _ref.read(secureStorageProvider).writeString('r7_chat_session_v1', sessionId);
      }
      state = state.copyWith(
        loading: false,
        sessionId: sessionId,
        messages: [
          ...state.messages,
          ChatMessage(
            id: 'a-${DateTime.now().millisecondsSinceEpoch}',
            role: 'assistant',
            text: reply.reply,
            timestamp: _timeStamp(),
            actionChips: reply.actionChips,
          ),
        ],
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        messages: [
          ...state.messages,
          ChatMessage(
            id: 'e-${DateTime.now().millisecondsSinceEpoch}',
            role: 'assistant',
            text: e.toString(),
            timestamp: _timeStamp(),
            isError: true,
          ),
        ],
      );
    }
  }

  void clearChat() {
    state = const AiChatState(messages: _initialMessages, loading: false);
    _ref.read(secureStorageProvider).delete('r7_chat_session_v1');
  }
}

final aiChatProvider = StateNotifierProvider<AiChatNotifier, AiChatState>(
  (ref) => AiChatNotifier(ref.watch(aiChatRepositoryProvider), ref),
);
