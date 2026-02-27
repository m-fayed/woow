import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_shopppe/core/database/hive_service.dart';
import 'package:flutter_shopppe/core/services/firestore_user_service.dart';
import 'package:flutter_shopppe/core/notification/firebase_notification_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirestoreUserService _firestoreUserService = FirestoreUserService();

  AuthBloc() : super(const AuthInitial()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthForgotPasswordRequested>(_onForgotPasswordRequested);
  }

  // تسجيل الدخول مع Firebase
  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: event.email.trim(),
        password: event.password,
      );

      // حفظ/تحديث بيانات المستخدم في Firestore
      final user = userCredential.user!;
      final fcmToken = await FirebaseNotificationService().getToken();
      
      await _firestoreUserService.saveUserData(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
        fcmToken: fcmToken,
      );

      // حفظ البريد الإلكتروني في Hive
      await HiveService().setUserEmail(event.email.trim());

      emit(AuthAuthenticated(user: user));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(message: _getErrorMessage(e.code)));
    } catch (e) {
      emit(const AuthError(message: 'حدث خطأ غير متوقع'));
    }
  }

  // إنشاء حساب جديد مع Firebase
  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: event.email.trim(),
        password: event.password,
      );

      final user = userCredential.user!;

      // تحديث اسم المستخدم
      await user.updateDisplayName(event.name);
      
      // الحصول على FCM Token
      final fcmToken = await FirebaseNotificationService().getToken();

      // حفظ بيانات المستخدم الجديد في Firestore
      await _firestoreUserService.saveUserData(
        uid: user.uid,
        email: user.email ?? '',
        displayName: event.name,
        photoUrl: user.photoURL,
        fcmToken: fcmToken,
      );

      // حفظ البريد الإلكتروني في Hive
      await HiveService().setUserEmail(event.email.trim());

      emit(AuthAuthenticated(user: userCredential.user!));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(message: _getErrorMessage(e.code)));
    } catch (e) {
      emit(const AuthError(message: 'حدث خطأ غير متوقع'));
    }
  }

  // تسجيل الخروج
  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _firebaseAuth.signOut();
      
      // مسح البريد الإلكتروني من Hive
      await HiveService().clearUserData();
      
      emit(const AuthUnauthenticated());
    } catch (e) {
      emit(const AuthError(message: 'فشل تسجيل الخروج'));
    }
  }

  // التحقق من حالة المستخدم
  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null) {
        // حفظ البريد الإلكتروني في Hive عند التحقق
        await HiveService().setUserEmail(user.email ?? '');
        emit(AuthAuthenticated(user: user));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }

  // إرسال رابط استعادة كلمة المرور
  Future<void> _onForgotPasswordRequested(
    AuthForgotPasswordRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    try {
      await _firebaseAuth.sendPasswordResetEmail(
        email: event.email.trim(),
      );

      emit(ForgotPasswordSuccess(
        message: 'تم إرسال رابط استعادة كلمة المرور إلى بريدك الإلكتروني',
      ));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(message: _getErrorMessage(e.code)));
    } catch (e) {
      emit(const AuthError(message: 'حدث خطأ غير متوقع'));
    }
  }

  // تحويل رموز الأخطاء إلى رسائل عربية
  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'البريد الإلكتروني غير مسجل';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صحيح';
      case 'too-many-requests':
        return 'محاولات كثيرة، حاول لاحقاً';
      case 'operation-not-allowed':
        return 'التسجيل معطل حالياً';
      default:
        return 'حدث خطأ: $code';
    }
  }
}
