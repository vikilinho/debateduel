import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/debate_topic.dart';
import '../../data/models/chat_message.dart';

class FirestoreDebateRepository {
  final FirebaseFirestore _firestore;

  FirestoreDebateRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Creates a new debate room and returns the Room ID.
  Future<String> createDebateRoom(DebateTopic topic) async {
    final roomRef = _firestore.collection('debate_rooms').doc();

    await roomRef.set({
      'topicId': topic.id,
      'topicTitle': topic.title,
      'topicDescription': topic.description,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'active', // active, completed
      'scores': {'user': 0, 'ai': 0},
    });

    return roomRef.id;
  }

  /// Listens to messages for a specific room.
  Stream<List<ChatMessage>> getMessagesStream(String roomId) {
    return _firestore
        .collection('debate_rooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return ChatMessage(
              id: doc.id,
              content: data['content'] as String,
              isUser: data['isUser'] as bool,
              timestamp:
                  (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
              isThinking: data['isThinking'] as bool? ?? false,
            );
          }).toList();
        });
  }

  /// Sends a message to the room.
  Future<void> sendMessage(String roomId, ChatMessage message) async {
    await _firestore
        .collection('debate_rooms')
        .doc(roomId)
        .collection('messages')
        .add({
          'content': message.content,
          'isUser': message.isUser,
          'timestamp': FieldValue.serverTimestamp(),
          'isThinking': message.isThinking,
        });
  }

  /// Fetches the topic details for a room (useful if we only have roomId).
  Future<DebateTopic?> getTopicForRoom(String roomId) async {
    final doc = await _firestore.collection('debate_rooms').doc(roomId).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    return DebateTopic(
      id: data['topicId'] as String,
      title: data['topicTitle'] as String,
      description: data['topicDescription'] as String? ?? '',
      category: 'unknown', // Storing category might be useful for migration
      difficulty: 1, // Defaulting
    );
  }
}
