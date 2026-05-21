import 'package:flutter_test/flutter_test.dart';
import 'package:pose_app/main.dart';

void main() {
  testWidgets('App starts and shows menu', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Pose Detection Menu'), findsOneWidget);
    expect(find.text('Camera Live Feed'), findsOneWidget);
    expect(find.text('Gallery (Image/Video)'), findsOneWidget);
  });
}
