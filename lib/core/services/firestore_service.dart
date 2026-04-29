import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // 🔴 YENİ: Haftanın "Kimlik Kartını" oluşturan yardımcı fonksiyon
  String _getCurrentLeagueWeekId() {
    final now = DateTime.now();
    // Haftanın hangi günündeyiz? (Pazartesi = 1, Pazar = 7)
    final int daysSinceMonday = now.weekday - DateTime.monday;
    
    // Bu haftanın Pazartesi gününün tarihini bul (Saatleri sıfırlayarak)
    final DateTime thisMonday = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysSinceMonday));
    
    // Çıktı: "2026_3_16" (Yıl_Ay_Gün)
    return "${thisMonday.year}_${thisMonday.month}_${thisMonday.day}";
  }

  Future<void> saveGameScore(int newScore) async {
    try {
      final User? currentUser = _auth.currentUser;

      if (currentUser == null) {
        print("Uyarı: Giriş yapılmadığı için skor kaydedilemedi.");
        return; 
      }

      final String uid = currentUser.uid;
      final String playerName = currentUser.displayName ?? 'Oyuncu'; 

      // 1. Haftanın ID'sini alıyoruz
      final String currentWeekId = _getCurrentLeagueWeekId();

      // 2. Skoru genel bir yere DEĞİL, bu haftanın özel koleksiyonuna kaydediyoruz!
      final docRef = _db.collection('leaderboard_$currentWeekId').doc(uid);
      
      final docSnapshot = await docRef.get();

      if (docSnapshot.exists) {
        int oldScore = docSnapshot.data()?['score'] ?? 0;
        if (newScore > oldScore) {
          await docRef.update({
            'score': newScore,
            'playerName': playerName,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      } else {
        await docRef.set({
          'uid': uid,
          'playerName': playerName,
          'score': newScore,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print("❌ Skor kaydedilirken hata oluştu: $e");
    }
  }
}