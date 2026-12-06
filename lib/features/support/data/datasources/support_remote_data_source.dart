import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/cp_api_client.dart';
import '../../domain/entities/support_models.dart';

/// Remote data source boundary for Customer Support Chat endpoints.
abstract interface class SupportRemoteDataSource {
  Future<SupportThreadSnapshot> fetchActiveThread();

  Future<({SupportConversation conversation, SupportMessage message})>
      postMessage({
    required String body,
    String? conversationId,
    String? subject,
  });

  Future<SupportThreadSnapshot> postNewConversation({String? subject});
}

/// Live HTTP implementation backed by `center_point_backend` (`/v1/support/*`).
final class HttpSupportRemoteDataSource implements SupportRemoteDataSource {
  HttpSupportRemoteDataSource({required this.apiClient});

  final CpApiClient apiClient;

  @override
  Future<SupportThreadSnapshot> fetchActiveThread() async {
    final data = await apiClient.getJson(
      ApiEndpoints.supportConversation,
      authMode: ApiAuthMode.onboardingOrSession,
    );
    return _parseThread(data);
  }

  @override
  Future<({SupportConversation conversation, SupportMessage message})>
      postMessage({
    required String body,
    String? conversationId,
    String? subject,
  }) async {
    final data = await apiClient.postJson(
      ApiEndpoints.supportMessages,
      authMode: ApiAuthMode.onboardingOrSession,
      body: {
        'body': body,
        if (conversationId != null && conversationId.isNotEmpty)
          'conversationId': conversationId,
        if (subject != null && subject.isNotEmpty) 'subject': subject,
      },
    );

    final conv = _parseConversation(
      data['conversation'] as Map<String, dynamic>? ?? const {},
    );
    final msg = _parseMessage(
      data['message'] as Map<String, dynamic>? ?? const {},
    );
    return (conversation: conv, message: msg);
  }

  @override
  Future<SupportThreadSnapshot> postNewConversation({String? subject}) async {
    final data = await apiClient.postJson(
      ApiEndpoints.supportNewConversation,
      authMode: ApiAuthMode.onboardingOrSession,
      body: {
        if (subject != null && subject.isNotEmpty) 'subject': subject,
      },
    );
    return _parseThread(data);
  }

  static SupportThreadSnapshot _parseThread(Map<String, dynamic> data) {
    final conv = _parseConversation(
      data['conversation'] as Map<String, dynamic>? ?? const {},
    );
    final rawMsgs = data['messages'] as List<dynamic>? ?? const [];
    final messages = rawMsgs
        .whereType<Map<String, dynamic>>()
        .map(_parseMessage)
        .toList(growable: false);
    return SupportThreadSnapshot(conversation: conv, messages: messages);
  }

  static SupportConversation _parseConversation(Map<String, dynamic> json) {
    final statusRaw = (json['status'] as String?) ?? 'open';
    final status = switch (statusRaw) {
      'pending_user' => SupportConversationStatus.pendingUser,
      'resolved' => SupportConversationStatus.resolved,
      _ => SupportConversationStatus.open,
    };
    return SupportConversation(
      id: (json['id'] as String?) ?? '',
      subject: (json['subject'] as String?) ?? 'Center Point Support',
      status: status,
      lastMessagePreview: (json['lastMessagePreview'] as String?) ?? '',
      lastMessageAt:
          DateTime.tryParse((json['lastMessageAt'] as String?) ?? '') ??
              DateTime.now(),
      unreadByUser: (json['unreadByUser'] as num?)?.toInt() ?? 0,
    );
  }

  static SupportMessage _parseMessage(Map<String, dynamic> json) {
    final senderRaw = (json['senderType'] as String?) ?? 'system';
    final senderType = switch (senderRaw) {
      'user' => SupportSenderType.user,
      'admin' => SupportSenderType.admin,
      _ => SupportSenderType.system,
    };
    return SupportMessage(
      id: (json['id'] as String?) ?? '',
      conversationId: (json['conversationId'] as String?) ?? '',
      senderType: senderType,
      senderName: (json['senderName'] as String?) ?? 'Center Point Support',
      body: (json['body'] as String?) ?? '',
      createdAt:
          DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
              DateTime.now(),
    );
  }
}

/// Deterministic stub implementation for widget & unit tests.
final class StubSupportRemoteDataSource implements SupportRemoteDataSource {
  StubSupportRemoteDataSource({
    this.simulatedLatency = const Duration(milliseconds: 100),
  });

  final Duration simulatedLatency;
  String _conversationId = 'conv_stub_1';
  final List<SupportMessage> _messages = [
    SupportMessage(
      id: 'msg_sys_1',
      conversationId: 'conv_stub_1',
      senderType: SupportSenderType.system,
      senderName: 'Center Point Support',
      body:
          'Welcome to Center Point Support. Tell us how we can help and a support specialist will reply right here.',
      createdAt: DateTime(2026, 10, 26, 10, 0),
    ),
  ];

  @override
  Future<SupportThreadSnapshot> fetchActiveThread() async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    return SupportThreadSnapshot(
      conversation: SupportConversation(
        id: _conversationId,
        subject: 'Center Point Support',
        status: SupportConversationStatus.open,
        lastMessagePreview: _messages.last.body,
        lastMessageAt: _messages.last.createdAt,
        unreadByUser: 0,
      ),
      messages: List<SupportMessage>.unmodifiable(_messages),
    );
  }

  @override
  Future<({SupportConversation conversation, SupportMessage message})>
      postMessage({
    required String body,
    String? conversationId,
    String? subject,
  }) async {
    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
    }
    final now = DateTime.now();
    final msg = SupportMessage(
      id: 'msg_${now.millisecondsSinceEpoch}',
      conversationId: _conversationId,
      senderType: SupportSenderType.user,
      senderName: 'You',
      body: body,
      createdAt: now,
    );
    _messages.add(msg);
    return (
      conversation: SupportConversation(
        id: _conversationId,
        subject: subject ?? 'Center Point Support',
        status: SupportConversationStatus.open,
        lastMessagePreview: body,
        lastMessageAt: now,
        unreadByUser: 0,
      ),
      message: msg,
    );
  }

  @override
  Future<SupportThreadSnapshot> postNewConversation({String? subject}) async {
    _conversationId = 'conv_stub_${DateTime.now().millisecondsSinceEpoch}';
    _messages
      ..clear()
      ..add(
        SupportMessage(
          id: 'msg_sys_${DateTime.now().millisecondsSinceEpoch}',
          conversationId: _conversationId,
          senderType: SupportSenderType.system,
          senderName: 'Center Point Support',
          body:
              'Welcome to Center Point Support. Tell us how we can help and a support specialist will reply right here.',
          createdAt: DateTime.now(),
        ),
      );
    return fetchActiveThread();
  }
}
