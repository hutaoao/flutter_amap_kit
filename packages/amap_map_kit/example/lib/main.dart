import 'package:amap_map_kit/amap_map_kit.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('amap_map_kit example')),
        body: AmapMapView(
          apiKeys: const AmapApiKeys(
            androidKey: 'YOUR_ANDROID_KEY',
            iosKey: 'YOUR_IOS_KEY',
          ),
          privacyStatement: const AmapPrivacyStatement(
            hasContains: true,
            hasShow: true,
            hasAgree: true,
          ),
          initialCenter: const AmapLatLng(30.3245, 120.0918),
          initialZoom: 16,
          showMyLocation: true,
          polygons: const [
            AmapPolygon(
              id: 'sample-fence',
              points: [
                AmapLatLng(30.3245, 120.0918),
                AmapLatLng(30.3219, 120.0870),
                AmapLatLng(30.3181, 120.0882),
                AmapLatLng(30.3216, 120.0972),
              ],
            ),
          ],
          onMapCreated: (controller) {
            controller.moveCamera(
              target: const AmapLatLng(30.3245, 120.0918),
              zoom: 16,
            );
          },
        ),
      ),
    );
  }
}
