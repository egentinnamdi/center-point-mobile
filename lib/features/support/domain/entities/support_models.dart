/// Pure-Dart domain models for Center Point Live Support Chat.
library;

enum SupportSenderType {
  user,
  admin,
  system,
}

enum SupportConversationStatus {
  open('Open'),
  pendingUser('Replied'),
  resolved('Resolved');

  const SupportConversationStatus(this.label);
  final String label;
}

final class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.conversationId,
    required this.senderType,
    required this.senderName,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String conversationId;
  final SupportSenderType senderType;
  final String senderName;
  final String body;
  final DateTime createdAt;

  bool get isFromCustomer => senderType == SupportSenderType.user;
  bool get isSystem => senderType == SupportSenderType.system;
}

final class SupportConversation {
  const SupportConversation({
    required this.id,
    required this.subject,
    required this.status,
    required this.lastMessagePreview,
    required this.lastMessageAt,
    required this.unreadByUser,
  });

  final String id;
  final String subject;
  final SupportConversationStatus status;
  final String lastMessagePreview;
  final DateTime lastMessageAt;
  final int unreadByUser;
}

final class SupportThreadSnapshot {
  const SupportThreadSnapshot({
    required this.conversation,
    required this.messages,
  });

  final SupportConversation conversation;
  final List<SupportMessage> messages;
}
