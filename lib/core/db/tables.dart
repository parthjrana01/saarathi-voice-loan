import 'package:drift/drift.dart';

// Enums are stored as text, timestamps as UTC epoch ms, ids as UUID v4 text.

@DataClassName('UserRow')
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get mobile => text().unique()();
  TextColumn get firstName => text()();
  TextColumn get middleName => text().nullable()();
  TextColumn get lastName => text()();
  TextColumn get email => text().nullable()();
  TextColumn get uiLanguage => text().withDefault(const Constant('en'))();
  TextColumn get answerMode => text().withDefault(const Constant('voice'))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SessionEntryRow')
class AppSession extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('ApplicationRow')
@TableIndex(name: 'idx_applications_user', columns: {#userId})
@TableIndex(name: 'idx_applications_status', columns: {#status})
class Applications extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get loanType => text()();
  TextColumn get displayNo => text()();
  TextColumn get status => text()();
  TextColumn get currentSectionId => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get submittedAt => integer().nullable()();
  IntColumn get lastActivityAt => integer()();
  TextColumn get decisionReason => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SectionStateRow')
class SectionStates extends Table {
  TextColumn get applicationId => text().references(Applications, #id)();
  TextColumn get sectionId => text()();
  TextColumn get status => text()();
  TextColumn get evaluatorMessage => text().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {applicationId, sectionId};
}

@DataClassName('AnswerRow')
class Answers extends Table {
  TextColumn get id => text()();
  TextColumn get applicationId => text().references(Applications, #id)();
  TextColumn get questionId => text()();
  TextColumn get inputMode => text()();
  TextColumn get value => text().nullable()();
  TextColumn get transcript => text().nullable()();
  TextColumn get translation => text().nullable()();
  TextColumn get answerLanguage => text().nullable()();
  TextColumn get audioPath => text().nullable()();
  TextColumn get processingStatus => text()();
  TextColumn get errorMessage => text().nullable()();
  TextColumn get verifiedValue => text().nullable()();
  TextColumn get verifiedBy => text().nullable()();
  IntColumn get verifiedAt => integer().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {applicationId, questionId},
  ];
}

@DataClassName('DocumentRow')
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get applicationId => text().references(Applications, #id)();
  TextColumn get docType => text()();
  TextColumn get filePath => text()();
  TextColumn get status => text()();
  IntColumn get uploadedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ActivityEventRow')
@TableIndex(name: 'idx_activity_app_time', columns: {#applicationId, #createdAt})
class ActivityEvents extends Table {
  TextColumn get id => text()();
  TextColumn get applicationId => text().references(Applications, #id)();
  TextColumn get actor => text()();
  TextColumn get type => text()();
  TextColumn get payloadJson => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}
