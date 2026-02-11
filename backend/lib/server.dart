import 'database.dart';
class BackendService {
  static final BackendService _instance = BackendService._internal();

  factory BackendService() => _instance;

  BackendService._internal();

  Future<void> initialize() async {
    await DatabaseHelper().connect();
    print('Backend database connected successfully');
  }
}

void main() async {
  await BackendService().initialize();
  print('Backend service initialized successfully');
}
