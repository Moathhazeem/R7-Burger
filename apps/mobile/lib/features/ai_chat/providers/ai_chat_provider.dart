import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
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
  });

  final List<ChatMessage> messages;
  final bool loading;

  AiChatState copyWith({
    List<ChatMessage>? messages,
    bool? loading,
  }) =>
      AiChatState(
        messages: messages ?? this.messages,
        loading: loading ?? this.loading,
      );
}

class AiChatNotifier extends StateNotifier<AiChatState> {
  AiChatNotifier(this._repo, this._ref) : super(const AiChatState());

  final AiChatRepository _repo;
  final Ref _ref;

  Future<void> sendMessage(String rawText) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty || state.loading) return;

    final userMsg = ChatMessage(
      id: 'u-${DateTime.now().millisecondsSinceEpoch}',
      role: 'user',
      text: trimmed,
      timestamp: _timeStamp(),
    );

    final historySnapshot = state.messages
        .where((m) => !m.isError)
        .toList();
    final recentHistory = (historySnapshot.length > 6
            ? historySnapshot.sublist(historySnapshot.length - 6)
            : historySnapshot)
        .map((m) => {'role': m.role, 'text': m.text})
        .toList();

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
        history: recentHistory,
      );
      state = state.copyWith(
        loading: false,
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
  }
}

final aiChatProvider = StateNotifierProvider<AiChatNotifier, AiChatState>(
  (ref) => AiChatNotifier(ref.watch(aiChatRepositoryProvider), ref),
);
