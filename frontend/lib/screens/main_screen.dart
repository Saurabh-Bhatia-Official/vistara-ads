import 'package:flutter/material.dart';
import '../auth/auth_screen.dart';
import '../core/api_service.dart';
import '../widgets/common/notification_bell_button.dart';

import 'admin/admin_overview_view.dart';
import 'admin/admin_users_view.dart';
import 'admin/admin_reviews_view.dart';
import 'admin/admin_taxonomy_view.dart';
import 'admin/admin_finance_view.dart';
import 'admin/admin_fraud_view.dart';

import 'advertiser/advertiser_campaigns_view.dart';
import 'advertiser/advertiser_creatives_view.dart';
import 'advertiser/advertiser_marketplace_view.dart';
import 'advertiser/advertiser_analytics_reports_view.dart';
import 'advertiser/advertiser_wallet_view.dart';
import 'advertiser/advertiser_ab_testing_view.dart';

import 'publisher/publisher_earnings_view.dart';
import 'publisher/publisher_properties_view.dart';
import 'publisher/publisher_placements_view.dart';
import 'publisher/publisher_analytics_view.dart';
import 'publisher/publisher_payouts_view.dart';

import 'common/support_tickets_view.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _demoLogin(String email, String password) async {
    try {
      await apiService.login(email, password);
    } catch (_) {}
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!apiService.isAuthenticated) {
      return AuthScreen(
        onAuthSuccess: () {
          setState(() {
            _selectedIndex = 0;
          });
        },
      );
    }

    final isDesktop = MediaQuery.of(context).size.width >= 768;
    final currentRole = apiService.role ?? 'ROLE_PUBLISHER';

    List<NavigationDestination> destinations = [];
    List<NavigationRailDestination> railDestinations = [];

    if (currentRole == 'ROLE_SUPER_ADMIN') {
      destinations = const [
        NavigationDestination(icon: Icon(Icons.analytics_rounded), label: 'Overview & Analytics'),
        NavigationDestination(icon: Icon(Icons.manage_accounts_rounded), label: 'User Management'),
        NavigationDestination(icon: Icon(Icons.supervisor_account_rounded), label: 'Pub & Adv Control'),
        NavigationDestination(icon: Icon(Icons.campaign_rounded), label: 'Ad & Campaign Mgmt'),
        NavigationDestination(icon: Icon(Icons.account_balance_rounded), label: 'Revenue & Finance'),
        NavigationDestination(icon: Icon(Icons.security_rounded), label: 'Policy, Fraud & Support'),
      ];
      railDestinations = const [
        NavigationRailDestination(icon: Icon(Icons.analytics_rounded), label: Text('Overview & Analytics')),
        NavigationRailDestination(icon: Icon(Icons.manage_accounts_rounded), label: Text('User Management')),
        NavigationRailDestination(icon: Icon(Icons.supervisor_account_rounded), label: Text('Pub & Adv Control')),
        NavigationRailDestination(icon: Icon(Icons.campaign_rounded), label: Text('Ad & Campaign Mgmt')),
        NavigationRailDestination(icon: Icon(Icons.account_balance_rounded), label: Text('Revenue & Finance')),
        NavigationRailDestination(icon: Icon(Icons.security_rounded), label: Text('Policy, Fraud & Support')),
      ];
    } else if (currentRole == 'ROLE_ADVERTISER') {
      destinations = const [
        NavigationDestination(icon: Icon(Icons.campaign_rounded), label: 'Campaigns'),
        NavigationDestination(icon: Icon(Icons.add_photo_alternate_rounded), label: 'Creatives & Posters'),
        NavigationDestination(icon: Icon(Icons.track_changes_rounded), label: 'Targeting & Inventory'),
        NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'Analytics & Reports'),
        NavigationDestination(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Billing & Payments'),
        NavigationDestination(icon: Icon(Icons.science_rounded), label: 'A/B Testing'),
        NavigationDestination(icon: Icon(Icons.support_agent_rounded), label: 'Support & Help'),
      ];
      railDestinations = const [
        NavigationRailDestination(icon: Icon(Icons.campaign_rounded), label: Text('Campaigns')),
        NavigationRailDestination(icon: Icon(Icons.add_photo_alternate_rounded), label: Text('Creatives & Posters')),
        NavigationRailDestination(icon: Icon(Icons.track_changes_rounded), label: Text('Targeting & Inventory')),
        NavigationRailDestination(icon: Icon(Icons.bar_chart_rounded), label: Text('Analytics & Reports')),
        NavigationRailDestination(icon: Icon(Icons.account_balance_wallet_rounded), label: Text('Billing & Payments')),
        NavigationRailDestination(icon: Icon(Icons.science_rounded), label: Text('A/B Testing')),
        NavigationRailDestination(icon: Icon(Icons.support_agent_rounded), label: Text('Support & Help')),
      ];
    } else {
      // Publisher
      destinations = const [
        NavigationDestination(icon: Icon(Icons.analytics_rounded), label: 'Earnings & Perf'),
        NavigationDestination(icon: Icon(Icons.devices_other_rounded), label: 'Websites & Apps'),
        NavigationDestination(icon: Icon(Icons.crop_square_rounded), label: 'Ad Units & Integrations'),
        NavigationDestination(icon: Icon(Icons.trending_up_rounded), label: 'Traffic & Rev Analytics'),
        NavigationDestination(icon: Icon(Icons.payments_rounded), label: 'Payments & Invoices'),
        NavigationDestination(icon: Icon(Icons.support_agent_rounded), label: 'Support & Settings'),
      ];
      railDestinations = const [
        NavigationRailDestination(icon: Icon(Icons.analytics_rounded), label: Text('Earnings & Perf')),
        NavigationRailDestination(icon: Icon(Icons.devices_other_rounded), label: Text('Websites & Apps')),
        NavigationRailDestination(icon: Icon(Icons.crop_square_rounded), label: Text('Ad Units & Integrations')),
        NavigationRailDestination(icon: Icon(Icons.trending_up_rounded), label: Text('Traffic & Rev Analytics')),
        NavigationRailDestination(icon: Icon(Icons.payments_rounded), label: Text('Payments & Invoices')),
        NavigationRailDestination(icon: Icon(Icons.support_agent_rounded), label: Text('Support & Settings')),
      ];
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.bolt, color: Color(0xFF2563EB), size: 28),
            const SizedBox(width: 8),
            const Text('Vistara Ads', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Text(
                currentRole == 'ROLE_SUPER_ADMIN'
                    ? 'Super Admin / Company Team'
                    : currentRole == 'ROLE_PUBLISHER'
                        ? 'Publisher (Ad Space Owner)'
                        : 'Advertiser (Ad Campaign Owner)',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
              ),
            ),
          ],
        ),
        actions: [
          // 12 Core Engines Action Button
          OutlinedButton.icon(
            onPressed: () => _showEnginesDialog(context),
            icon: const Icon(Icons.hub_outlined, size: 16),
            label: const Text('12 Core Engines'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2563EB),
              side: const BorderSide(color: Color(0xFFBFDBFE)),
            ),
          ),
          const SizedBox(width: 8),
          const NotificationBellButton(),
          PopupMenuButton<String>(
            tooltip: 'Account & Settings',
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (val) {
              if (val == 'profile') _showProfileDialog(context);
              if (val == 'activity') _showLoginActivityDialog(context);
              if (val == '2fa') _showTwoFactorDialog(context);
              if (val == 'admin') _demoLogin('admin@vistara.io', 'Admin@12345');
              if (val == 'pub') _demoLogin('publisher@demo.com', 'Demo@12345');
              if (val == 'adv') _demoLogin('advertiser@demo.com', 'Demo@12345');
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Row(children: [Icon(Icons.person, size: 18), SizedBox(width: 8), Text('Profile & Settings')]),
              ),
              const PopupMenuItem(
                value: 'activity',
                child: Row(children: [Icon(Icons.history, size: 18), SizedBox(width: 8), Text('Login Activity & Devices')]),
              ),
              const PopupMenuItem(
                value: '2fa',
                child: Row(children: [Icon(Icons.security, size: 18), SizedBox(width: 8), Text('Two-Factor Auth (2FA)')]),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'admin', child: Text('Switch: Company Super Admin')),
              const PopupMenuItem(value: 'pub', child: Text('Switch: Publisher Portal')),
              const PopupMenuItem(value: 'adv', child: Text('Switch: Advertiser Portal')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.power_settings_new),
            tooltip: 'Logout',
            onPressed: () {
              apiService.logout();
              setState(() => _selectedIndex = 0);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          if (isDesktop)
            NavigationRail(
              selectedIndex: _selectedIndex.clamp(0, railDestinations.length - 1),
              onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
              labelType: NavigationRailLabelType.all,
              destinations: railDestinations,
            ),
          Expanded(
            child: _buildPortalView(currentRole, _selectedIndex.clamp(0, destinations.length - 1)),
          ),
        ],
      ),
      bottomNavigationBar: !isDesktop
          ? NavigationBar(
              selectedIndex: _selectedIndex.clamp(0, destinations.length - 1),
              onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
              destinations: destinations,
            )
          : null,
    );
  }

  Widget _buildPortalView(String role, int index) {
    if (role == 'ROLE_SUPER_ADMIN') {
      switch (index) {
        case 0: return const AdminOverviewView();
        case 1: return const AdminUsersView();
        case 2: return const AdminReviewsView();
        case 3: return const AdminTaxonomyView();
        case 4: return const AdminFinanceView();
        case 5: return const AdminFraudView();
      }
    } else if (role == 'ROLE_ADVERTISER') {
      switch (index) {
        case 0: return const AdvertiserCampaignsView();
        case 1: return const AdvertiserCreativesView();
        case 2: return const AdvertiserMarketplaceView();
        case 3: return const AdvertiserAnalyticsReportsView();
        case 4: return const AdvertiserWalletView();
        case 5: return const AdvertiserAbTestingView();
        case 6: return const SupportTicketsView();
      }
    } else {
      // Publisher
      switch (index) {
        case 0: return const PublisherEarningsView();
        case 1: return const PublisherPropertiesView();
        case 2: return const PublisherPlacementsView();
        case 3: return const PublisherAnalyticsView();
        case 4: return const PublisherPayoutsView();
        case 5: return const SupportTicketsView();
      }
    }
    return const Center(child: Text('View not found'));
  }

  void _showEnginesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => FutureBuilder<List<dynamic>>(
        future: apiService.getEngines(),
        builder: (context, snapshot) {
          final engines = snapshot.data ?? [];
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.hub_rounded, color: Color(0xFF2563EB)),
                SizedBox(width: 10),
                Text('Platform-Wide Engines (12 Core Engines)', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            content: SizedBox(
              width: 650,
              height: 480,
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: engines.length,
                      itemBuilder: (ctx, i) {
                        final e = engines[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFFEFF6FF),
                              child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                            ),
                            title: Text(e['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${e['tagline'] ?? ''}\nAvg Latency: ${e['latencyMs']} ms • Throughput: ${e['throughputRps']} req/s'),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(12)),
                              child: Text(e['status'] ?? 'OPERATIONAL', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF15803D))),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            ],
          );
        },
      ),
    );
  }

  void _showLoginActivityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => FutureBuilder<List<dynamic>>(
        future: apiService.getLoginActivity(),
        builder: (context, snapshot) {
          final activities = snapshot.data ?? [];
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.history, color: Color(0xFF2563EB)),
                SizedBox(width: 8),
                Text('Login Activity & Device History', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            content: SizedBox(
              width: 500,
              height: 380,
              child: activities.isEmpty
                  ? const Center(child: Text('No recorded device sessions.'))
                  : ListView.builder(
                      itemCount: activities.length,
                      itemBuilder: (ctx, i) {
                        final a = activities[i];
                        return ListTile(
                          leading: const Icon(Icons.devices),
                          title: Text('${a['deviceType'] ?? 'Desktop'} • ${a['ipAddress'] ?? '127.0.0.1'}'),
                          subtitle: Text('Location: ${a['location'] ?? 'India'}\nTime: ${a['loginTime'] ?? 'Recent'}'),
                          trailing: const Chip(label: Text('ACTIVE'), backgroundColor: Color(0xFFDCFCE7)),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done')),
            ],
          );
        },
      ),
    );
  }

  void _showTwoFactorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.security, color: Color(0xFF2563EB)),
            SizedBox(width: 8),
            Text('Two-Factor Authentication (2FA)', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Enhance your account security using TOTP Authenticator apps (Google Authenticator / Authy).'),
            SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 20),
                SizedBox(width: 8),
                Text('2FA Enforcement: ACTIVE for your role', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showProfileDialog(BuildContext context) {
    final nameCtrl = TextEditingController(text: apiService.fullName);
    final phoneCtrl = TextEditingController(text: '+91 98765 43210');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Profile & Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(enabled: false, decoration: InputDecoration(labelText: 'Email Address', hintText: apiService.email, border: const OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Verified Mobile Number', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await apiService.updateProfile(nameCtrl.text, phoneCtrl.text);
              if (mounted) setState(() {});
            },
            child: const Text('Save Profile'),
          ),
        ],
      ),
    );
  }
}
