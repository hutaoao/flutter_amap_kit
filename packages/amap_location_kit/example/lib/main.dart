import 'package:amap_location_kit/amap_location_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  final AmapLocationKit _location = AmapLocationKit();
  AmapLocationResult? _result;

  @override
  void initState() {
    super.initState();
    _location.onLocationChanged.listen((result) {
      if (mounted) setState(() => _result = result);
    });
  }

  Future<void> _start() async {
    await AmapLocationKit.setApiKey(
      androidKey: 'YOUR_ANDROID_KEY',
      iosKey: 'YOUR_IOS_KEY',
    );
    await AmapLocationKit.updatePrivacyShow(
      hasContains: true,
      hasShow: true,
    );
    await AmapLocationKit.updatePrivacyAgree(true);
    await _location.start(
      option:
          const AmapLocationOption(needAddress: true, locationInterval: 2000),
    );
  }

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('amap_location_kit example')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(onPressed: _start, child: const Text('Start')),
              const SizedBox(height: 16),
              Text(
                result == null
                    ? 'No location yet'
                    : result.success
                        ? '${result.latitude}, ${result.longitude}\n${result.address}'
                        : 'Error: ${result.errorInfo}',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
