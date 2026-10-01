import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openbible/models/contributor_profile.dart';
import 'package:openbible/pages/about_screen.dart';

void main() {
  testWidgets('AboutScreen renders developer and designer information correctly', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: const AboutScreen(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Title & Header
    expect(find.text('About'), findsOneWidget);
    expect(find.text('OpenBible'), findsNWidgets(2));

    // Verify Developer Section
    expect(find.text('About the Developer'), findsOneWidget);
    expect(find.text('Joseph Tadesse'), findsOneWidget);
    expect(find.text('Lead Developer'), findsOneWidget);
    expect(
      find.text('Software Engineering Student at Wolkite University'),
      findsOneWidget,
    );
    expect(find.text('Christian and Programmer'), findsOneWidget);
    expect(find.text('+251-96-276-8497'), findsOneWidget);

    // Verify Developer Links
    expect(find.text('Portfolio'), findsOneWidget);
    expect(find.text('Linktree'), findsOneWidget);
    expect(find.text('Telegram'), findsNWidgets(2)); // Both have Telegram
    expect(find.text('Gursha'), findsOneWidget);
    expect(find.text('TikTok'), findsNWidgets(2)); // Both have TikTok

    // Verify Logo Designer Section
    expect(find.text('About the Logo Designer'), findsOneWidget);
    expect(find.text('Mintesinot Belete'), findsOneWidget);
    expect(find.text('Logo Designer'), findsOneWidget);
    expect(find.text('Christian and Graphic Designer'), findsOneWidget);
    expect(find.text('+251-96-113-8675'), findsOneWidget);
    expect(find.text('Behance'), findsOneWidget);

    // Verify App Info
    expect(find.text('OpenBible Information'), findsOneWidget);
  });

  test('ContributorData contains all required links and details', () {
    final dev = ContributorData.developer;
    expect(dev.name, 'Joseph Tadesse');
    expect(dev.avatarUrl, 'https://josepht273.vercel.app/avatar.png');
    expect(dev.phone, '+251-96-276-8497');
    final devLinks = dev.links.map((l) => l.url).toList();
    expect(devLinks, contains('https://linktr.ee/josepht273'));
    expect(devLinks, contains('https://josepht273.vercel.app/'));
    expect(devLinks, contains('https://t.me/josepht273'));
    expect(devLinks, contains('https://www.gurshaplus.com/josepht273'));
    expect(devLinks, contains('https://www.tiktok.com/@josepht.273'));

    final designer = ContributorData.logoDesigner;
    expect(designer.name, 'Mintesinot Belete');
    expect(designer.phone, '+251-96-113-8675');
    final designerLinks = designer.links.map((l) => l.url).toList();
    expect(designerLinks, contains('https://www.behance.net/mintesibelete'));
    expect(designerLinks, contains('https://t.me/mitedesigns'));
    expect(designerLinks, contains('https://www.tiktok.com/@mitecreative.designs'));
  });
}
