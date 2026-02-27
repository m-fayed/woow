import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// User Model للحفظ في Firestore
class UserModel {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime lastLogin;
  final String? fcmToken;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.createdAt,
    required this.lastLogin,
    this.fcmToken,
  });

  /// تحويل إلى Map للحفظ في Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin.toIso8601String(),
      'fcmToken': fcmToken,
    };
  }

  /// تحويل من Map في Firestore إلى Object
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String,
      email: map['email'] as String,
      displayName: map['displayName'] as String?,
      photoUrl: map['photoUrl'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastLogin: DateTime.parse(map['lastLogin'] as String),
      fcmToken: map['fcmToken'] as String?,
    );
  }
}

/// خدمة Firestore لإدارة بيانات المستخدمين
class FirestoreUserService {
  static final FirestoreUserService _instance =
      FirestoreUserService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // اسم Collection في Firestore
  static const String usersCollection = 'users';

  factory FirestoreUserService() {
    return _instance;
  }

  FirestoreUserService._internal();

  /// حفظ بيانات المستخدم بعد التسجيل الناجح
  Future<void> saveUserData({
    required String uid,
    required String email,
    String? displayName,
    String? photoUrl,
    String? fcmToken,
  }) async {
    try {
      final now = DateTime.now();

      final userModel = UserModel(
        uid: uid,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        createdAt: now,
        lastLogin: now,
        fcmToken: fcmToken,
      );

      // حفظ المستخدم في
      await _firestore
          .collection(usersCollection)
          .doc(uid)
          .set(userModel.toMap());

      print('✅ تم حفظ بيانات المستخدم: $email');
    } catch (e) {
      print('❌ خطأ في حفظ بيانات المستخدم: $e');
      rethrow;
    }
  }

  /// تحديث آخر وقت دخول
  Future<void> updateLastLogin(String uid) async {
    try {
      await _firestore.collection(usersCollection).doc(uid).update({
        'lastLogin': DateTime.now().toIso8601String(),
      });

      print('✅ تم تحديث آخر وقت دخول');
    } catch (e) {
      print('❌ خطأ في تحديث آخر وقت دخول: $e');
    }
  }

  /// تحديث FCM Token للمستخدم
  Future<void> updateUserFCMToken(String uid, String? fcmToken) async {
    try {
      await _firestore.collection(usersCollection).doc(uid).update({
        'fcmToken': fcmToken,
      });

      print('✅ تم تحديث FCM Token');
    } catch (e) {
      print('❌ خطأ في تحديث FCM Token: $e');
    }
  }

  /// الحصول على بيانات المستخدم الحالي
  Future<UserModel?> getCurrentUserData() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        print('لا يوجد مستخدم قيد المتابعة');
        return null;
      }

      final doc = await _firestore
          .collection(usersCollection)
          .doc(currentUser.uid)
          .get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }

      print('لم يتم العثور على المستخدم في Firestore');
      return null;
    } catch (e) {
      print('❌ خطأ في جلب بيانات المستخدم: $e');
      return null;
    }
  }

  /// الحصول على بيانات مستخدم معين
  Future<UserModel?> getUserData(String uid) async {
    try {
      final doc =
          await _firestore.collection(usersCollection).doc(uid).get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }

      return null;
    } catch (e) {
      print('❌ خطأ في جلب بيانات المستخدم: $e');
      return null;
    }
  }

  /// الاستماع لبيانات المستخدم الحالي (Real-time updates)
  Stream<UserModel?> getCurrentUserStream() {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        return Stream.value(null);
      }

      return _firestore
          .collection(usersCollection)
          .doc(currentUser.uid)
          .snapshots()
          .map((doc) {
        if (doc.exists) {
          return UserModel.fromMap(doc.data() as Map<String, dynamic>);
        }
        return null;
      });
    } catch (e) {
      print('❌ خطأ في إنشاء stream: $e');
      return Stream.value(null);
    }
  }

  /// حذف حساب المستخدم من Firestore
  Future<void> deleteUser(String uid) async {
    try {
      await _firestore.collection(usersCollection).doc(uid).delete();

      print('✅ تم حذف بيانات المستخدم');
    } catch (e) {
      print('❌ خطأ في حذف المستخدم: $e');
      rethrow;
    }
  }

  /// الحصول على جميع المستخدمين (للأدمن فقط)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot =
          await _firestore.collection(usersCollection).get();

      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('❌ خطأ في جلب المستخدمين: $e');
      return [];
    }
  }

  /// البحث عن مستخدم حسب الـ email
  Future<UserModel?> searchUserByEmail(String email) async {
    try {
      final snapshot = await _firestore
          .collection(usersCollection)
          .where('email', isEqualTo: email)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return UserModel.fromMap(
            snapshot.docs.first.data() as Map<String, dynamic>);
      }

      return null;
    } catch (e) {
      print('❌ خطأ في البحث عن المستخدم: $e');
      return null;
    }
  }

  /// عدد المستخدمين
  Future<int> getUsersCount() async {
    try {
      final snapshot =
          await _firestore.collection(usersCollection).get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ خطأ في الحصول على عدد المستخدمين: $e');
      return 0;
    }
  }
}
