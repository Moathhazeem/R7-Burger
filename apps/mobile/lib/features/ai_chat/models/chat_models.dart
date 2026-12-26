class AiActionChip {
  const AiActionChip({
    required this.id,
    required this.labelAr,
    required this.type,
    this.payload = '',
  });

  final String id;
  final String labelAr;
  final String type; // ADD_TO_CART | APPLY_COUPON | TRACK_ORDER | REORDER_LAST | FILTER_MENU
  final String payload;

  factory AiActionChip.fromJson(Map<String, dynamic> json) => AiActionChip(
        id: json['id'] as String? ?? '',
        labelAr: json['labelAr'] as String? ?? '',
        type: json['type'] as String? ?? '',
        payload: json['payload'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'labelAr': labelAr,
        'type': type,
        'payload': payload,
      };
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.timestamp,
    this.actionChips = const [],
    this.isError = false,
  });

  final String id;
  final String role; // user | assistant | support
  final String text;
  final String timestamp;
  final List<AiActionChip> actionChips;
  final bool isError;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String? ?? '',
        role: json['role'] as String? ?? 'assistant',
        text: json['text'] as String? ?? '',
        timestamp: json['timestamp'] as String? ?? '',
        actionChips: (json['actionChips'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(AiActionChip.fromJson)
            .toList(),
        isError: json['isError'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'text': text,
        'timestamp': timestamp,
        if (actionChips.isNotEmpty)
          'actionChips': actionChips.map((e) => e.toJson()).toList(),
        'isError': isError,
      };
}
