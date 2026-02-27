import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// الحالة الأولية
class AuthInitial extends AuthState {
  const AuthInitial();
}

// جاري التحميل
class AuthLoading extends AuthState {
  const AuthLoading();
}

// المستخدم مسجل دخول
class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated({required this.user});

  @override
  List<Object?> get props => [user];
}

// المستخدم غير مسجل دخول
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

// حدث خطأ
class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}

// تم إرسال رابط استعادة كلمة المرور بنجاح
class ForgotPasswordSuccess extends AuthState {
  final String message;

  const ForgotPasswordSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}
