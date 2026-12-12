import '../../../../core/error/failure.dart';
import '../entities/application.dart';
import '../entities/loan_config.dart';
import '../repositories/application_repository.dart';

/// (none) -> draft: only when the user has no active application.
class StartApplication {
  StartApplication(this._config, this._apps);

  final LoanConfig _config;
  final ApplicationRepository _apps;

  Future<Result<Application>> call(String userId) async {
    final active = await _apps.watchActive(userId).first;
    if (active != null) return Ok(active);
    return _apps.create(
      userId,
      _config.loanType,
      _config.sections.map((s) => s.id).toList(),
    );
  }
}
