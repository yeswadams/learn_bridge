import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config/api_config.dart';
import 'core/network/api_client.dart';
import 'features/auth/presentation/controllers/auth_state.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>(
          create: (_) => ApiClient(config: ApiConfig.fromEnvironment()),
          dispose: (_, apiClient) => apiClient.close(),
        ),
        ChangeNotifierProvider<AuthState>(create: (_) => AuthState()),
      ],
      child: const MyApp(),
    ),
  );
}
