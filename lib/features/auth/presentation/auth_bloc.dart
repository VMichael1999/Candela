import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../domain/models/user_profile.dart';
import '../../../domain/repositories/user_repository.dart';

class AuthState extends Equatable {
  const AuthState({
    required this.user,
    this.isAuthenticated = true,
  });

  final UserProfile user;
  final bool isAuthenticated;

  AuthState copyWith({
    UserProfile? user,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }

  factory AuthState.fromJson(Map<String, dynamic> json) {
    return AuthState(
      user: UserProfile.fromJson(
        (json['user'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      isAuthenticated: json['isAuthenticated'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        'isAuthenticated': isAuthenticated,
      };

  @override
  List<Object?> get props => [user, isAuthenticated];
}

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class AuthLoggedOut extends AuthEvent {
  const AuthLoggedOut();
}

class AuthBloc extends HydratedBloc<AuthEvent, AuthState> {
  AuthBloc(UserRepository userRepository)
      : super(AuthState(user: userRepository.getDefaultUser())) {
    on<AuthLoginSubmitted>((event, emit) {
      final cleanEmail = event.email.trim().isEmpty
          ? UserProfile.michaelDev.email
          : event.email.trim();
      emit(
        state.copyWith(
          user: UserProfile(
            name: UserProfile.michaelDev.name,
            email: cleanEmail,
          ),
          isAuthenticated: true,
        ),
      );
    });

    on<AuthLoggedOut>((event, emit) {
      emit(state.copyWith(isAuthenticated: false));
    });
  }

  @override
  AuthState? fromJson(Map<String, dynamic> json) => AuthState.fromJson(json);

  @override
  Map<String, dynamic>? toJson(AuthState state) => state.toJson();
}
