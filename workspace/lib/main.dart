import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as localizations;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:provider/provider.dart';
import 'package:window_size/window_size.dart';

import 'constants/base.dart';
import 'repositories/foundations/cache/cache_hive.dart';
import 'repositories/foundations/rest/rest.dart';
import 'repositories/modules/app/app_cache.dart';
import 'repositories/modules/app/app_event_bus.dart';
import 'repositories/modules/app/app_model.dart';
import 'repositories/modules/theme/theme_provider.dart';
import 'router/go_router.dart';
import 'utils/file.dart';
import 'utils/local_server.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const env = String.fromEnvironment('ENV', defaultValue: 'dev');

  // 窗口最小尺寸
  if (!isPhone) setWindowMinSize(const Size(400, 700));

  await Config.init(env);
  await CacheHive.instance.init();
  debugPrint('server-host: ${ServerHostCache.instance.get()}');
  if (serverSetState()) await Rest.init();

  runApp(
    MultiProvider(
      // 全局状态
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const Main(),
    ),
  );
}

class Main extends StatefulWidget {
  const Main({super.key});

  @override
  State<Main> createState() => _MainState();
}

class _MainState extends State<Main> {
  @override
  dispose() {
    appEventBus.dispose();
    if (!isWeb) {
      LocalHttpServer.stopAll();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    // 加载播放器 启动本地播放器服务
    if (!isWeb) {
      loadVideoPlayer(useCache: false).catchError((error) {
        debugPrint('❌❌❌ Failed to load video player: $error');
        return '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        localizations.GlobalMaterialLocalizations.delegate,
        localizations.GlobalCupertinoLocalizations.delegate,
        localizations.GlobalWidgetsLocalizations.delegate,
        FlutterQuillLocalizations.delegate,
      ],
      locale: langCN,
      supportedLocales: const [langCN, langUS],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: context.watch<ThemeProvider>().themeMode,
    );
  }
}