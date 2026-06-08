import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_stats.dart';
import '../models/quest.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUserProfile(String uid, String displayName, String email) async {
    try {
      final userRef = _db.collection('users').doc(uid);
      
      final docSnap = await userRef.get();
      if (docSnap.exists) return;

      await userRef.set({
        'displayName': displayName,
        'email': email,
        'currentHP': 100,
        'maxHP': 100,
        'totalXP': 0,
        'currentLevel': 1,
        'goldBalance': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      
      await _addDefaultQuests(uid);
    } catch (e) {
      throw Exception('Failed to initialize hero profile in the cloud: $e');
    }
  }
  
  Future<void> _addDefaultQuests(String uid) async {
    final questsRef = _db.collection('users').doc(uid).collection('quests');
    final batch = _db.batch();

    batch.set(questsRef.doc(), {
      'title': 'Drink Water',
      'baseXP': 10,
      'baseGold': 5,
      'frequency': 'Daily',
      'isActive': true,
      'requiresPhoto': false,
    });

    batch.set(questsRef.doc(), {
      'title': 'Read 10 Pages',
      'baseXP': 20,
      'baseGold': 10,
      'frequency': 'Daily',
      'isActive': true,
      'requiresPhoto': false,
    });

    batch.set(questsRef.doc(), {
      'title': 'Workout',
      'baseXP': 50,
      'baseGold': 25,
      'frequency': 'Daily',
      'isActive': true,
      'requiresPhoto': false,
    });

    await batch.commit();
  }

  Stream<UserStats> streamUserStats(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        return UserStats(hp: 100, xp: 0, level: 1, gold: 0);
      }
      return UserStats.fromJson(snap.data()!);
    });
  }

  Future<void> updateUserStats(String uid, int xpGained, int goldGained, int hpChange) async {
    try {
      await _db.collection('users').doc(uid).update({
        if (xpGained != 0) 'totalXP': FieldValue.increment(xpGained),
        if (goldGained != 0) 'goldBalance': FieldValue.increment(goldGained),
        if (hpChange != 0) 'currentHP': FieldValue.increment(hpChange),
      });
    } catch (e) {
      throw Exception('Failed to sync progression to the cloud: $e');
    }
  }

  Stream<List<Quest>> streamActiveQuests(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('quests')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Quest.fromJson(doc.data(), doc.id)).toList();
    });
  }

  Stream<List<Quest>> streamPendingDailyQuests(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('quests')
        .where('isActive', isEqualTo: true)
        .where('frequency', isEqualTo: 'Daily')
        .snapshots()
        .map((snapshot) {
      final quests = snapshot.docs.map((doc) => Quest.fromJson(doc.data(), doc.id)).toList();
      return quests.where((quest) => !quest.isCompleted).toList();
    });
  }

  Future<void> completeQuest(String uid, String questId, int xpReward, int goldReward) async {
    try {
      final batch = _db.batch();
      
      final userRef = _db.collection('users').doc(uid);
      final questRef = userRef.collection('quests').doc(questId);

      batch.update(questRef, {
        'lastCompletedDate': FieldValue.serverTimestamp(),
      });

      batch.update(userRef, {
        'totalXP': FieldValue.increment(xpReward),
        'goldBalance': FieldValue.increment(goldReward),
      });

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to record quest completion: $e');
    }
  }

  Future<void> addCustomLoot(String uid, String name, int cost) async {
    try {
      await _db.collection('users').doc(uid).collection('custom_loot').add({
        'name': name,
        'cost': cost,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to save loot: $e');
    }
  }

  Stream<QuerySnapshot> streamCustomLoot(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('custom_loot')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> deleteCustomLoot(String uid, String lootId) async {
    try {
      await _db.collection('users').doc(uid).collection('custom_loot').doc(lootId).delete();
    } catch (e) {
      throw Exception('Failed to delete loot: $e');
    }
  }

  Future<void> updateHeroName(String uid, String newName) async {
    try {
      await _db.collection('users').doc(uid).update({
        'displayName': newName,
      });
    } catch (e) {
      throw Exception('Failed to update hero name: $e');
    }
  }
}
