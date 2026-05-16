import 'package:cloud_firestore/cloud_firestore.dart';

class RaidService {
  RaidService({required FirebaseFirestore firestore}) : _firestore = firestore;

  static const int capacity = 15;
  static const String _eventId = 'dragon_raid';

  final FirebaseFirestore _firestore;
  Future<void> _operationQueue = Future<void>.value();

  Future<int> get joinedCount async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _eventDocument
        .get();
    final Map<String, dynamic>? data = snapshot.data();
    return data?['slots_filled'] as int? ?? 0;
  }

  Future<void> initialize() {
    return _eventDocument.set(<String, Object>{
      'slots_filled': 0,
      'max_slots': capacity,
    });
  }

  Future<bool> joinRaid({required String userId}) {
    return _serialize<bool>(() {
      return _firestore.runTransaction<bool>((Transaction transaction) async {
        final DocumentSnapshot<Map<String, dynamic>> snapshot =
            await transaction.get(_eventDocument);
        final Map<String, dynamic>? data = snapshot.data();
        final int slotsFilled = data?['slots_filled'] as int? ?? 0;
        final int maxSlots = data?['max_slots'] as int? ?? capacity;

        if (slotsFilled >= maxSlots) {
          return false;
        }

        transaction.update(_eventDocument, <String, Object>{
          'slots_filled': slotsFilled + 1,
          'last_joined_user_id': userId,
        });
        return true;
      });
    });
  }

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final Future<T> result = _operationQueue.then((_) => operation());
    _operationQueue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  DocumentReference<Map<String, dynamic>> get _eventDocument =>
      _firestore.collection('events').doc(_eventId);
}
