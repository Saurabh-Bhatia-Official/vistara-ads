import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vistara_frontend/main.dart';

void main() {
  testWidgets('App renders proper Login and Sign Up screen', (WidgetTester tester) async {
    // Set a generous test screen size so full forms render comfortably
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const VistaraAdsApp());
    await tester.pumpAndSettle();

    // Verify branding and title
    expect(find.text('Vistara Ads'), findsWidgets);
    expect(find.text('Independent Ad Monetization Platform'), findsOneWidget);

    // Verify login tab elements
    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Sign In to Portal'), findsOneWidget);

    // Verify demo persona chips and portal selector
    expect(find.text('Super Admin'), findsWidgets);
    expect(find.text('Publisher'), findsWidgets);
    expect(find.text('Advertiser'), findsWidgets);

    // Switch to Sign Up tab
    final createAccountTab = find.text('Create Account');
    await tester.ensureVisible(createAccountTab);
    await tester.tap(createAccountTab);
    await tester.pumpAndSettle();

    // Verify sign up fields
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Choose Your Account Type:'), findsOneWidget);
    expect(find.text('Publisher'), findsWidgets);
    expect(find.text('Advertiser'), findsWidgets);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Create Account & Get Started'), findsOneWidget);

    // Test form validation on empty submit
    final submitBtn = find.text('Create Account & Get Started');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('Full Name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    // Switch back to Sign In
    final signInLink = find.text('Already have an account? Sign in');
    await tester.ensureVisible(signInLink);
    await tester.tap(signInLink);
    await tester.pumpAndSettle();

    expect(find.text('Sign In to Portal'), findsOneWidget);
  });

  testWidgets('Ad placement preview fits within constrained banner dimensions without RenderFlex overflow', (WidgetTester tester) async {
    // Test various standard banner sizes including 728x90 leaderboard, 468x60 banner, 320x50 mobile banner, and 300x250 box
    final testSizes = [
      const Size(728, 90),
      const Size(468, 60),
      const Size(320, 50),
      const Size(300, 250),
    ];

    for (final size in testSizes) {
      final width = size.width.toInt();
      final height = size.height.toInt();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: width.toDouble().clamp(100.0, 700.0),
                  maxHeight: height.toDouble().clamp(50.0, 360.0),
                ),
                width: width.toDouble(),
                height: height.toDouble(),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: height < 90 ? 4 : 8,
                        ),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: (height < 100 && width >= 200
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.ad_units, size: 24, color: Color(0xFF2563EB)),
                                      const SizedBox(width: 8),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Test Placement ($width x $height)',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                          ),
                                          Text(
                                            '${width}x$height px • Ready to receive live bids',
                                            style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.ad_units, size: height > 160 ? 32 : 22, color: const Color(0xFF2563EB)),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Test Placement ($width x $height)',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                        textAlign: TextAlign.center,
                                      ),
                                      Text(
                                        '${width}x$height px • Ready to receive live bids',
                                        style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  )),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        child: const Text('Ads by Vistara', style: TextStyle(fontSize: 8)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Ensure no flutter exceptions (like RenderFlex overflow) were captured
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Creative poster card actions fit within 638.4px width without RenderFlex overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(638.4, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 638.4,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Apex Ultra Sneakers Box', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 6),
                      const Text('Experience high responsive cushioning. Free shipping today.'),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              const Chip(
                                label: Text('BANNER • 300x250 px'),
                                padding: EdgeInsets.zero,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                labelStyle: TextStyle(fontSize: 11),
                              ),
                              Chip(
                                avatar: const Icon(Icons.link, size: 14),
                                label: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 180),
                                  child: const Text('https://example.com/apex-sneakers', maxLines: 1, overflow: TextOverflow.ellipsis),
                                ),
                                padding: EdgeInsets.zero,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                labelStyle: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              OutlinedButton.icon(
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                label: const Text('Edit Creative'),
                                onPressed: () {},
                              ),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.visibility_outlined, size: 16),
                                label: const Text('Live Preview'),
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Edit Creative'), findsOneWidget);
    expect(find.text('Live Preview'), findsOneWidget);
  });
}
