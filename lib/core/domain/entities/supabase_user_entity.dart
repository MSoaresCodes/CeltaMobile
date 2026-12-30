import 'package:equatable/equatable.dart';

class SupabaseUserEntity extends Equatable {
  const SupabaseUserEntity({required this.email});

  final String? email;

  @override
  List<Object?> get props => [email];
}
