import '../core/constants/app_constants.dart';

/// Runtime application configuration.
class AppConfig {
  AppConfig._();

  static const String appName = AppConstants.appName;
  static const bool enableDebugLogs = bool.fromEnvironment('dart.vm.product') == false;
}
