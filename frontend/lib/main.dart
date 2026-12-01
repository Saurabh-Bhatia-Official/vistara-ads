import 'package:flutter/material.dart';
import 'screens/main_screen.dart';

// Screens - Main
export 'screens/main_screen.dart';

// Screens - Publisher
export 'screens/publisher/publisher_earnings_view.dart';
export 'screens/publisher/publisher_properties_view.dart';
export 'screens/publisher/publisher_placements_view.dart';
export 'screens/publisher/publisher_analytics_view.dart';
export 'screens/publisher/publisher_payouts_view.dart';
export 'screens/publisher/publisher_blocklists_view.dart';

// Screens - Advertiser
export 'screens/advertiser/advertiser_campaigns_view.dart';
export 'screens/advertiser/advertiser_creatives_view.dart';
export 'screens/advertiser/advertiser_marketplace_view.dart';
export 'screens/advertiser/advertiser_analytics_reports_view.dart';
export 'screens/advertiser/advertiser_wallet_view.dart';
export 'screens/advertiser/advertiser_ab_testing_view.dart';

// Screens - Admin
export 'screens/admin/admin_overview_view.dart';
export 'screens/admin/admin_users_view.dart';
export 'screens/admin/admin_reviews_view.dart';
export 'screens/admin/admin_taxonomy_view.dart';
export 'screens/admin/admin_finance_view.dart';
export 'screens/admin/admin_fraud_view.dart';
export 'screens/admin/admin_system_settings_view.dart';

// Screens - Common
export 'screens/common/policy_center_view.dart';
export 'screens/common/support_tickets_view.dart';

// Widgets
export 'widgets/common/notification_bell_button.dart';
export 'widgets/publisher/placement_code_dialog.dart';
export 'widgets/publisher/ad_placement_preview_dialog.dart';
export 'widgets/advertiser/ad_banner_live_preview_widget.dart';
export 'widgets/advertiser/creative_preview_dialog.dart';
export 'widgets/advertiser/upload_creative_poster_dialog.dart';

// Auth, Core & Models
export 'auth/auth_screen.dart';
export 'core/api_service.dart';
export 'models/models.dart';

void main() {
  runApp(const VistaraAdsApp());
}

class VistaraAdsApp extends StatelessWidget {
  const VistaraAdsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vistara Ads Platform',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E3A8A),
          primary: const Color(0xFF2563EB),
          secondary: const Color(0xFF0D9488),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        cardTheme: const CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          color: Colors.white,
        ),
      ),
      home: const MainScreen(),
    );
  }
}
