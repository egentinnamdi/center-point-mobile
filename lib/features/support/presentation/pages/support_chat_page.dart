import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/cp_header.dart';
import '../../../../core/widgets/cp_icon.dart';
import '../../../../core/widgets/cp_status_pill.dart';
import '../../domain/entities/support_models.dart';
import '../controllers/support_chat_controller.dart';

/// Live Customer <-> Admin Support Chat screen.
class SupportChatPage extends StatefulWidget {
  const SupportChatPage({super.key, required this.controller});

  final SupportChatController controller;

  @override
  State<SupportChatPage> createState() => _SupportChatPageState();
}

class _SupportChatPageState extends State<SupportChatPage> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  int _lastMessageCount = 0;

  static const List<String> _quickTopics = [
    'Account verification (KYC / KYB)',
    'Post-No-Debit (PND) status',
    'Transfer or inflow question',
    'Airtime, data or bill payment',
  ];

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    Future.microtask(() async {
      await widget.controller.loadThread();
      widget.controller.startPolling();
    });
  }

  void _onControllerChanged() {
    final count = widget.controller.messages.length;
    if (count > _lastMessageCount) {
      _lastMessageCount = count;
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
  }

  Future<void> _send([String? presetText, String? subject]) async {
    final text = (presetText ?? _inputCtrl.text).trim();
    if (text.isEmpty) return;
    if (presetText == null) {
      _inputCtrl.clear();
    }
    await widget.controller.sendMessage(text, subject: subject);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    widget.controller.stopPolling();
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: ctrl,
            builder: (context, _) {
              final conv = ctrl.conversation;
              final status = conv?.status ?? SupportConversationStatus.open;
              final badgeStatus = switch (status) {
                SupportConversationStatus.resolved => CpBadgeStatus.success,
                SupportConversationStatus.pendingUser => CpBadgeStatus.info,
                SupportConversationStatus.open => CpBadgeStatus.pending,
              };

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: CpHeader(
                      title: 'Center Point Support',
                      onBack: () => context.pop(),
                      trailing: CpStatusPill(
                        status: badgeStatus,
                        label: status.label,
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  if (ctrl.errorMessage != null)
                    Container(
                      width: double.infinity,
                      color: AppColors.dangerBg,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              ctrl.errorMessage!,
                              style: AppTypography.captionMedium.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => ctrl.loadThread(),
                            child: Text(
                              'Retry',
                              style: AppTypography.labelMedium.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: ctrl.isLoading && ctrl.messages.isEmpty
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryOrange,
                            ),
                          )
                        : RefreshIndicator(
                            color: AppColors.primaryOrange,
                            onRefresh: () => ctrl.loadThread(),
                            child: ListView(
                              controller: _scrollCtrl,
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                16,
                                16,
                                20,
                              ),
                              children: [
                                for (final msg in ctrl.messages) ...[
                                  _MessageBubble(message: msg),
                                  const SizedBox(height: 10),
                                ],
                                if (!ctrl.hasCustomerMessages) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'QUICK TOPICS',
                                    style: AppTypography.captionMedium.copyWith(
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final topic in _quickTopics)
                                        ActionChip(
                                          backgroundColor: AppColors.surface,
                                          side: const BorderSide(
                                            color: AppColors.border,
                                          ),
                                          label: Text(
                                            topic,
                                            style: AppTypography.captionMedium
                                                .copyWith(
                                              color: AppColors.brandNavy,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          onPressed: ctrl.isSending
                                              ? null
                                              : () => _send(
                                                    'Hi, I need help with $topic.',
                                                    topic,
                                                  ),
                                        ),
                                    ],
                                  ),
                                ],
                                if (status ==
                                    SupportConversationStatus.resolved) ...[
                                  const SizedBox(height: 12),
                                  Center(
                                    child: TextButton.icon(
                                      onPressed: () =>
                                          ctrl.startNewConversation(),
                                      icon: const CpIcon(
                                        CpIconName.plus,
                                        size: 16,
                                        color: AppColors.primaryOrange,
                                      ),
                                      label: Text(
                                        'Start a new conversation',
                                        style: AppTypography.labelMedium
                                            .copyWith(
                                          color: AppColors.primaryOrange,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(
                        top: BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('support_chat_input'),
                            controller: _inputCtrl,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            style: AppTypography.bodyLarge.copyWith(
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Write a message…',
                              hintStyle: AppTypography.bodyLarge.copyWith(
                                color: AppColors.textMuted,
                              ),
                              filled: true,
                              fillColor: AppColors.canvas,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Material(
                          color: ctrl.isSending
                              ? AppColors.border
                              : AppColors.primaryOrange,
                          shape: const CircleBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: const Key('support_chat_send_btn'),
                            onTap: ctrl.isSending ? null : () => _send(),
                            child: SizedBox(
                              width: 46,
                              height: 46,
                              child: Center(
                                child: ctrl.isSending
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.surface,
                                        ),
                                      )
                                    : const CpIcon(
                                        CpIconName.arrowUp,
                                        size: 20,
                                        color: AppColors.surface,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final SupportMessage message;

  static final DateFormat _timeFormat = DateFormat('h:mm a');

  @override
  Widget build(BuildContext context) {
    final timeStr = _timeFormat.format(message.createdAt.toLocal());

    if (message.isSystem) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.infoBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            message.body,
            textAlign: TextAlign.center,
            style: AppTypography.captionMedium.copyWith(
              color: AppColors.brandNavy,
            ),
          ),
        ),
      );
    }

    final isCustomer = message.isFromCustomer;

    return Align(
      alignment: isCustomer ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          color: isCustomer ? AppColors.brandNavy : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isCustomer ? 18 : 4),
            bottomRight: Radius.circular(isCustomer ? 4 : 18),
          ),
          border: isCustomer ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment:
              isCustomer ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isCustomer) ...[
              Text(
                message.senderName,
                style: AppTypography.captionMedium.copyWith(
                  color: AppColors.primaryOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
            ],
            Text(
              message.body,
              style: AppTypography.bodyMedium.copyWith(
                color: isCustomer ? AppColors.surface : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              timeStr,
              style: AppTypography.captionMedium.copyWith(
                fontSize: 10,
                color: isCustomer
                    ? AppColors.textOnDarkSubtle
                    : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
