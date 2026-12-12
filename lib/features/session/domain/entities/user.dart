import 'package:equatable/equatable.dart';

import '../../../../core/utils/wire_enum.dart';

enum AnswerMode implements WireEnum {
  voice('voice'),
  typed('typed');

  const AnswerMode(this.wire);
  @override
  final String wire;
}

enum Role implements WireEnum {
  borrower('borrower'),
  verifier('verifier'),
  approver('approver');

  const Role(this.wire);
  @override
  final String wire;

  bool get isEvaluator => this != Role.borrower;
}

class User extends Equatable {
  const User({
    required this.id,
    required this.mobile,
    required this.firstName,
    this.middleName,
    required this.lastName,
    this.email,
    required this.uiLanguage,
    required this.answerMode,
    required this.createdAt,
  });

  final String id;
  final String mobile;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String? email;
  final String uiLanguage;
  final AnswerMode answerMode;
  final int createdAt;

  String get fullName => [
    firstName,
    if (middleName?.isNotEmpty ?? false) middleName,
    lastName,
  ].join(' ');

  User copyWith({String? uiLanguage, AnswerMode? answerMode}) => User(
    id: id,
    mobile: mobile,
    firstName: firstName,
    middleName: middleName,
    lastName: lastName,
    email: email,
    uiLanguage: uiLanguage ?? this.uiLanguage,
    answerMode: answerMode ?? this.answerMode,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, mobile, firstName, middleName, lastName, email, uiLanguage, answerMode];
}

class NewUser {
  const NewUser({
    required this.mobile,
    required this.firstName,
    this.middleName,
    required this.lastName,
    this.email,
    required this.uiLanguage,
    required this.answerMode,
  });

  final String mobile;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String? email;
  final String uiLanguage;
  final AnswerMode answerMode;
}
