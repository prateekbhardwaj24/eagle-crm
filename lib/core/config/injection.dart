import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/config/injection.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init', // default
  preferRelativeImports: false, // default
  asExtension: true, // default
)
Future<void> configureDependencies() async => getIt.init();
