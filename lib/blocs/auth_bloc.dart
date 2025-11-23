import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object> get props => [];
}

class LoadUsersRequested extends AuthEvent {}

class CreateUserRequested extends AuthEvent {
  final String name;
  final String mobileNumber;
  final String pin;

  const CreateUserRequested({
    required this.name,
    required this.mobileNumber,
    required this.pin,
  });

  @override
  List<Object> get props => [name, mobileNumber, pin];
}

class LoginWithPinRequested extends AuthEvent {
  final User user;
  final String pin;

  const LoginWithPinRequested({required this.user, required this.pin});

  @override
  List<Object> get props => [user, pin];
}

class LogoutRequested extends AuthEvent {}

// States
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}

class AuthUsersLoaded extends AuthState {
  final List<User> users;
  const AuthUsersLoaded(this.users);
  @override
  List<Object> get props => [users];
}

class AuthAuthenticated extends AuthState {
  final User user;
  const AuthAuthenticated(this.user);
  @override
  List<Object> get props => [user];
}

class AuthFailure extends AuthState {
  final String error;
  const AuthFailure(this.error);
  @override
  List<Object> get props => [error];
}

// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final UserRepository userRepository;

  AuthBloc({required this.userRepository}) : super(AuthInitial()) {
    on<LoadUsersRequested>(_onLoadUsersRequested);
    on<CreateUserRequested>(_onCreateUserRequested);
    on<LoginWithPinRequested>(_onLoginWithPinRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoadUsersRequested(LoadUsersRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final users = await userRepository.getAllUsers();
      emit(AuthUsersLoaded(users));
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onCreateUserRequested(CreateUserRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await userRepository.createUser(
        name: event.name,
        mobileNumber: event.mobileNumber,
        pin: event.pin,
      );
      add(LoadUsersRequested());
    } catch (e) {
      emit(AuthFailure(e.toString()));
      // After failure, reload users to show the list again (or handle error in UI)
      // For now, let's just reload users after a slight delay or keep the failure state?
      // Better to emit failure, then maybe the UI listens and shows snackbar, then we go back to loaded.
      // But to keep it simple, let's re-emit loaded users after failure if possible, or just let the UI handle the retry.
      // Actually, if I emit AuthFailure, the UI will likely show an error screen. 
      // I should probably emit AuthUsersLoaded again with the error message? No, that's messy.
      // Let's stick to AuthFailure. The UI should listen to it.
      // But wait, if I stay in AuthFailure, the user list is gone.
      // I'll re-fetch users to restore the state.
       final users = await userRepository.getAllUsers();
       emit(AuthUsersLoaded(users));
    }
  }

  Future<void> _onLoginWithPinRequested(LoginWithPinRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final isValid = await userRepository.verifyPin(event.user, event.pin);
      if (isValid) {
        emit(AuthAuthenticated(event.user));
      } else {
        emit(const AuthFailure('Invalid PIN'));
        final users = await userRepository.getAllUsers();
        emit(AuthUsersLoaded(users));
      }
    } catch (e) {
      emit(AuthFailure(e.toString()));
      final users = await userRepository.getAllUsers();
      emit(AuthUsersLoaded(users));
    }
  }

  void _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) {
    add(LoadUsersRequested());
  }
}
