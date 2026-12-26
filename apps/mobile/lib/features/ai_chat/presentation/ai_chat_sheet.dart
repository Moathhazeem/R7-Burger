import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/r7_theme.dart';
import '../../../core/widgets/r7_toast.dart';
import '../../cart/presentation/cart_sheet.dart';
import '../../cart/providers/cart_provider.dart';
import '../../menu/providers/menu_provider.dart';
import '../../orders/providers/orders_provider.dart';
import '../models/chat_models.dart';
import '../providers/ai_chat_provider.dart';

const _quickPrompts = [
  'اقترح لي وجبة حارة مع شيك',
  'أقوى كوبون خصم متاح؟',
  'وجبة خالية من البيض',
  'أعد طلب آخر وجبة',
];

Future<void> showAiChatSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const AiChatSheet(),
  );
}

class AiChatSheet extends ConsumerStatefulWidget {
  const AiChatSheet({super.key});

  @override
  ConsumerState<AiChatSheet> createState() => _AiChatSheetState();
}

class _AiChatSheetState extends ConsumerState<AiChatSheet> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send() {
    final txt = _inputCtrl.text.trim();
    if (txt.isEmpty) return;
    _inputCtrl.clear();
    ref.read(aiChatProvider.notifier).sendMessage(txt);
    _scrollToBottom();
  }

  Future<void> _executeChip(AiActionChip chip) async {
    switch (chip.type) {
      case 'ADD_TO_CART':
        final items = ref.read(menuProvider).items;
        final hit = items.where((m) => m.id == chip.payload);
        if (hit.isNotEmpty) {
          ref.read(cartProvider.notifier).addItem(hit.first);
          showR7Toast(context, 'أُضيف "${hit.first.nameAr}" إلى السلة',
              tone: R7ToastTone.success);
          Navigator.of(context).pop();
          showCartSheet(context);
        }
        break;
      case 'APPLY_COUPON':
        final res =
            await ref.read(cartProvider.notifier).applyCoupon(chip.payload);
        if (!mounted) return;
        showR7Toast(context, res.messageAr,
            tone: res.valid ? R7ToastTone.success : R7ToastTone.error);
        Navigator.of(context).pop();
        showCartSheet(context);
        break;
      case 'TRACK_ORDER':
        if (chip.payload.isNotEmpty) {
          ref.read(ordersProvider.notifier).setActiveOrder(chip.payload);
        }
        Navigator.of(context).pop();
        context.push('/tracking/${chip.payload}');
        break;
      case 'REORDER_LAST':
        final orders = ref.read(ordersProvider).orders;
        if (orders.isNotEmpty) {
          ref.read(ordersProvider.notifier).reorder(orders.first);
          showR7Toast(context, 'تمت إعادة إضافة آخر طلب إلى السلة',
              tone: R7ToastTone.success);
          Navigator.of(context).pop();
          showCartSheet(context);
        }
        break;
      case 'FILTER_MENU':
        Navigator.of(context).pop();
        final menu = ref.read(menuProvider.notifier);
        if (chip.payload == 'spicy') {
          menu.setSpicyOnly(true);
          menu.setCategory('cat-all');
        } else {
          menu.setSpicyOnly(false);
          menu.setCategory('cat-${chip.payload}');
        }
        context.go('/');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(aiChatProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF141414) : R7Colors.cream;
    final bubbleSurface = isDark ? const Color(0xFF1E1E1E) : R7Colors.pureWhite;
    final border = (isDark ? Colors.white : R7Colors.night).withValues(alpha: 0.08);

    _scrollToBottom();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.86,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Brand Red (#D62828) & Pure White (#FFFFFF) Header
            Container(
              color: R7Colors.brandRed,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: R7Colors.pureWhite,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.auto_awesome_rounded,
                              color: R7Colors.brandRed, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'مساعد R7 الذكي',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'عربي / English · متصل بالقائمة',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          color: Colors.white,
                          onPressed: () =>
                              ref.read(aiChatProvider.notifier).clearChat(),
                          icon: const Icon(Icons.restart_alt_rounded, size: 20),
                        ),
                        IconButton(
                          color: Colors.white,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Messages list
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.all(14),
                itemCount: chat.messages.length + (chat.loading ? 1 : 0),
                itemBuilder: (_, idx) {
                  if (idx == chat.messages.length) {
                    return Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: bubbleSurface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: R7Colors.brandRed,
                              ),
                            ),
                            SizedBox(width: 8),
                            Text('جاري التحقق...', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    );
                  }

                  final msg = chat.messages[idx];
                  final isUser = msg.role == 'user';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: isUser
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.sizeOf(context).width * 0.80,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isUser
                                ? R7Colors.brandRed
                                : msg.isError
                                    ? R7Colors.brandRed.withValues(alpha: 0.12)
                                    : bubbleSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: isUser
                                ? null
                                : Border.all(
                                    color: msg.isError
                                        ? R7Colors.brandRed.withValues(alpha: 0.3)
                                        : border,
                                  ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                msg.text,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.45,
                                  color: isUser
                                      ? Colors.white
                                      : msg.isError
                                          ? R7Colors.brandRed
                                          : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                msg.timestamp,
                                style: TextStyle(
                                  fontSize: 9,
                                  color: isUser
                                      ? Colors.white.withValues(alpha: 0.7)
                                      : (isDark ? R7Colors.cream : R7Colors.night)
                                          .withValues(alpha: 0.5),
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (msg.actionChips.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: msg.actionChips.map((chip) {
                              return ActionChip(
                                label: Text(
                                  chip.labelAr,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: R7Colors.brandRed,
                                  ),
                                ),
                                backgroundColor: bubbleSurface,
                                side: BorderSide(
                                  color: R7Colors.brandRed.withValues(alpha: 0.35),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                onPressed: () => _executeChip(chip),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),

            // Quick prompts
            Container(
              height: 44,
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: border)),
              ),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                scrollDirection: Axis.horizontal,
                itemCount: _quickPrompts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (_, idx) {
                  final prompt = _quickPrompts[idx];
                  return InkWell(
                    onTap: chat.loading
                        ? null
                        : () {
                            ref.read(aiChatProvider.notifier).sendMessage(prompt);
                            _scrollToBottom();
                          },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: bubbleSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: border),
                      ),
                      child: Text(
                        prompt,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Input bar
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161616) : R7Colors.pureWhite,
                border: Border(top: BorderSide(color: border)),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'اسأل عن وجبة أو كوبون...',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: R7Colors.brandRed,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(44, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: chat.loading ? null : _send,
                      icon: const Icon(Icons.send_rounded, size: 19),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
