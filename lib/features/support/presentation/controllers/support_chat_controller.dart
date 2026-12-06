import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/usecase/use_case.dart';
import '../../domain/entities/support_models.dart';
import '../../domain/usecases/support_use_cases.dart';

/// Presentation controller for Center Point Live Support Chat.
/// Depends strictly inward on Domain UseCases and Entities—zero `/data/` imports.
final class SupportChatController extends ChangeNotifier {
  SupportChatController({
    required this.getSupportThreadUseCase,
    required this.sendSupportMessageUseCase,
    required this.startNewSupportConversationUseCase,
    this.pollInterval = const Duration(seconds: 4),
  });

  final GetSupportThreadUseCase getSupportThreadUseCase;
  final SendSupportMessageUseCase sendSupportMessageUseCase;
  final StartNewSupportConversationUseCase startNewSupportConversationUseCase;
  final Duration pollInterval;

  SupportConversation? _conversation;
  SupportConversation? get conversation => _conversation;

  List<SupportMessage> _messages = const [];
  List<SupportMessage> get messages => List.unmodifiable(_messages);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSending = false;
  bool get isSending => _isSending;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Timer? _pollTimer;
  bool _isPolling = false;

  bool get hasCustomerMessages =>
      _messages.any((m) => m.senderType == SupportSenderType.user);

  Future<void> loadThread({bool silent = false}) async {
    if (_isPolling && silent) return;
    if (silent) {
      _isPolling = true;
    } else {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    final result = await getSupportThreadUseCase(const NoParams());
    _isLoading = false;
    _isPolling = false;

    result.fold(
      onSuccess: (snapshot) {
        _conversation = snapshot.conversation;
        _messages = snapshot.messages;
        if (!silent) _errorMessage = null;
      },
      onFailure: (failure) {
        if (!silent) {
          _errorMessage = failure.message;
        }
      },
    );
    notifyListeners();
  }

  void startPolling() {
    _pollTimer?.cancel();
    if (pollInterval <= Duration.zero) return;
    _pollTimer = Timer.periodic(pollInterval, (_) {
      unawaited(loadThread(silent: true));
    });
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<bool> sendMessage(String body, {String? subject}) async {
    if (_isSending) return false;
    _isSending = true;
    _errorMessage = null;
    notifyListeners();

    final result = await sendSupportMessageUseCase(
      SendSupportMessageParams(
        body: body,
        conversationId: _conversation?.id,
        subject: subject,
      ),
    );

    _isSending = false;
    return result.fold(
      onSuccess: (sent) {
        _conversation = sent.conversation;
        final exists = _messages.any((m) => m.id == sent.message.id);
        if (!exists) {
          _messages = [..._messages, sent.message];
        }
        notifyListeners();
        return true;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
    );
  }

  Future<void> startNewConversation({String? subject}) async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await startNewSupportConversationUseCase(subject);
    _isLoading = false;
    result.fold(
      onSuccess: (snapshot) {
        _conversation = snapshot.conversation;
        _messages = snapshot.messages;
      },
      onFailure: (failure) {
        _errorMessage = failure.message;
      },
    );
    notifyListeners();
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}
