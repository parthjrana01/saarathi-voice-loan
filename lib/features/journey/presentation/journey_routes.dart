import '../domain/entities/loan_config.dart';

/// Where a section opens in the borrower journey.
String sectionRoute(String appId, SectionConfig s, {int q = 0}) => switch (s.kind) {
  SectionKind.questions => '/application/$appId/section/${s.id}?q=$q',
  SectionKind.documents => '/application/$appId/documents',
  SectionKind.review => '/application/$appId/review',
};
