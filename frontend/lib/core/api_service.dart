import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8088/api/v1',
  );

  static String get backendOrigin =>
      baseUrl.replaceFirst(RegExp(r'/api/v1/?$'), '');

  String? token;
  String? userId;
  String? advertiserId;
  String? publisherId;
  String? email;
  String? fullName;
  String? role; // ROLE_PUBLISHER, ROLE_ADVERTISER, ROLE_SUPER_ADMIN

  bool get isAuthenticated => token != null;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200 && data['success'] == true) {
      token = data['data']['token'];
      userId = data['data']['userId'];
      advertiserId = data['data']['advertiserId'];
      publisherId = data['data']['publisherId'];
      this.email = data['data']['email'];
      fullName = data['data']['fullName'];
      role = data['data']['role'];
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }

  Future<Map<String, dynamic>> register(
      String email, String password, String fullName, String role, String? company) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'fullName': fullName,
        'role': role,
        'companyName': company,
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200 && data['success'] == true) {
      token = data['data']['token'];
      userId = data['data']['userId'];
      advertiserId = data['data']['advertiserId'];
      publisherId = data['data']['publisherId'];
      this.email = data['data']['email'];
      fullName = data['data']['fullName'];
      role = data['data']['role'];
      return data['data'];
    } else {
      throw Exception(data['message'] ?? 'Registration failed');
    }
  }

  void logout() {
    token = null;
    userId = null;
    advertiserId = null;
    publisherId = null;
    email = null;
    fullName = null;
    role = null;
  }

  // Publisher
  Future<List<dynamic>> getProperties() async {
    final res = await http.get(Uri.parse('$baseUrl/publisher/properties'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<Map<String, dynamic>> createProperty(String name, String type, String domain) async {
    final res = await http.post(
      Uri.parse('$baseUrl/publisher/properties'),
      headers: _headers,
      body: jsonEncode({'name': name, 'type': type, 'domainOrBundle': domain}),
    );
    final data = jsonDecode(res.body);
    return data['data'];
  }

  Future<void> verifyProperty(String propertyId) async {
    await http.post(
      Uri.parse('$baseUrl/publisher/properties/$propertyId/verify?method=DNS_TXT'),
      headers: _headers,
    );
  }

  Future<List<dynamic>> getPlacements([String? propertyId]) async {
    final url = (propertyId != null && propertyId.isNotEmpty)
        ? '$baseUrl/publisher/properties/$propertyId/placements'
        : '$baseUrl/publisher/placements';
    final res = await http.get(Uri.parse(url), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<Map<String, dynamic>> createPlacement(
      String propertyId, String name, String format, int width, int height, int floorCpmMicros) async {
    final res = await http.post(
      Uri.parse('$baseUrl/publisher/placements'),
      headers: _headers,
      body: jsonEncode({
        'propertyId': propertyId,
        'name': name,
        'format': format,
        'width': width,
        'height': height,
        'floorCpmMicros': floorCpmMicros,
      }),
    );
    final data = jsonDecode(res.body);
    return data['data'];
  }

  Future<Map<String, dynamic>> getPlacementCode(String placementId) async {
    final res = await http.get(Uri.parse('$baseUrl/publisher/placements/$placementId/code'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'];
  }

  Future<Map<String, dynamic>> getPublisherApiToken() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/publisher/api-token'), headers: _headers);
      final data = jsonDecode(res.body);
      return data['data'] ?? {};
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> regeneratePublisherApiToken() async {
    try {
      final res = await http.post(Uri.parse('$baseUrl/publisher/api-token/regenerate'), headers: _headers);
      final data = jsonDecode(res.body);
      return data['data'] ?? {};
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> serveAdPreview(String placementId, int width, int height) async {
    try {
      final rootUrl = baseUrl.replaceAll('/api/v1', '');
      final res = await http.get(Uri.parse('$rootUrl/serve/v1/ad?placementId=$placementId&width=$width&height=$height'));
      final data = jsonDecode(res.body);
      return data['data'] ?? {};
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> getPublisherEarnings() async {
    final res = await http.get(Uri.parse('$baseUrl/publisher/earnings'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  Future<List<dynamic>> getWithdrawals() async {
    final res = await http.get(Uri.parse('$baseUrl/publisher/withdrawals'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> requestWithdrawal(int amountMicros) async {
    await http.post(
      Uri.parse('$baseUrl/publisher/withdrawals?amountMicros=$amountMicros'),
      headers: _headers,
    );
  }

  Future<List<dynamic>> getBlocklists() async {
    final res = await http.get(Uri.parse('$baseUrl/publisher/blocklists'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> addBlocklist(String? category, String? domain) async {
    await http.post(
      Uri.parse('$baseUrl/publisher/blocklists?category=${category ?? ''}&domain=${domain ?? ''}'),
      headers: _headers,
    );
  }

  Future<void> removeBlocklist(String id) async {
    await http.delete(Uri.parse('$baseUrl/publisher/blocklists/$id'), headers: _headers);
  }

  Future<List<dynamic>> getPayoutMethods() async {
    final res = await http.get(Uri.parse('$baseUrl/publisher/payout-methods'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> addPayoutMethod(String type, String holder, String account, String ifsc, String upi) async {
    await http.post(
      Uri.parse('$baseUrl/publisher/payout-methods?type=$type&holder=$holder&accountNumber=$account&ifsc=$ifsc&upiId=$upi'),
      headers: _headers,
    );
  }

  Future<List<dynamic>> getPublisherViolations() async {
    final res = await http.get(Uri.parse('$baseUrl/publisher/violations'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> submitPublisherAppeal(String violationId, String explanation) async {
    await http.post(
      Uri.parse('$baseUrl/publisher/appeals?violationId=$violationId&explanation=${Uri.encodeComponent(explanation)}'),
      headers: _headers,
    );
  }

  // Advertiser
  Future<Map<String, dynamic>> getAdvertiserProfile() async {
    final res = await http.get(Uri.parse('$baseUrl/advertiser/profile'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  Future<void> topUpAdvertiser(int amountMicros, String method, String reference) async {
    await http.post(
      Uri.parse('$baseUrl/advertiser/topups'),
      headers: _headers,
      body: jsonEncode({
        'amountMicros': amountMicros,
        'paymentMethod': method,
        'referenceNumber': reference,
      }),
    );
  }

  Future<List<dynamic>> getCampaigns() async {
    final res = await http.get(Uri.parse('$baseUrl/advertiser/campaigns'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<Map<String, dynamic>> createCampaign(
      String name, String pricingModel, int bidMicros, int dailyBudgetMicros, int totalBudgetMicros) async {
    final res = await http.post(
      Uri.parse('$baseUrl/advertiser/campaigns'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'pricingModel': pricingModel,
        'bidMicros': bidMicros,
        'dailyBudgetMicros': dailyBudgetMicros,
        'totalBudgetMicros': totalBudgetMicros,
      }),
    );
    final data = jsonDecode(res.body);
    return data['data'];
  }

  Future<void> toggleCampaign(String campaignId, bool resume) async {
    final endpoint = resume ? 'resume' : 'pause';
    await http.post(Uri.parse('$baseUrl/advertiser/campaigns/$campaignId/$endpoint'), headers: _headers);
  }

  Future<List<dynamic>> getCreatives(String campaignId) async {
    final res = await http.get(Uri.parse('$baseUrl/advertiser/campaigns/$campaignId/creatives'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<Map<String, dynamic>> uploadBanner(List<int> bytes, String filename) async {
    final base64Data = base64Encode(bytes);
    final res = await http.post(
      Uri.parse('$baseUrl/advertiser/creatives/upload'),
      headers: _headers,
      body: jsonEncode({
        'base64': base64Data,
        'filename': filename,
      }),
    );
    final data = jsonDecode(res.body);
    if (data['data'] != null) {
      return data['data'];
    }
    throw Exception(data['message'] ?? 'Failed to upload banner');
  }

  Future<Map<String, dynamic>> createCreative(
      String campaignId, String name, String format, int width, int height, String title, String desc, String imageUrl, String landingUrl) async {
    final res = await http.post(
      Uri.parse('$baseUrl/advertiser/creatives'),
      headers: _headers,
      body: jsonEncode({
        'campaignId': campaignId,
        'name': name,
        'format': format,
        'width': width,
        'height': height,
        'title': title,
        'description': desc,
        'imageUrl': imageUrl,
        'landingUrl': landingUrl,
      }),
    );
    final data = jsonDecode(res.body);
    return data['data'];
  }

  Future<Map<String, dynamic>> updateCreative({
    required String creativeId,
    String? name,
    String? format,
    int? width,
    int? height,
    String? title,
    String? desc,
    String? imageUrl,
    String? landingUrl,
    String? status,
  }) async {
    final Map<String, dynamic> payload = {};
    if (name != null) payload['name'] = name;
    if (format != null) payload['format'] = format;
    if (width != null) payload['width'] = width;
    if (height != null) payload['height'] = height;
    if (title != null) payload['title'] = title;
    if (desc != null) payload['description'] = desc;
    if (imageUrl != null) payload['imageUrl'] = imageUrl;
    if (landingUrl != null) payload['landingUrl'] = landingUrl;
    if (status != null) payload['status'] = status;

    final res = await http.put(
      Uri.parse('$baseUrl/advertiser/creatives/$creativeId'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  Future<void> deleteCreative(String creativeId) async {
    await http.delete(
      Uri.parse('$baseUrl/advertiser/creatives/$creativeId'),
      headers: _headers,
    );
  }

  Future<List<dynamic>> getInvoices() async {
    final res = await http.get(Uri.parse('$baseUrl/advertiser/invoices'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<List<dynamic>> getConversions() async {
    final res = await http.get(Uri.parse('$baseUrl/advertiser/conversions'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> createConversionAction(String name, String category, {String? campaignId, String? postbackUrl}) async {
    final queryParams = [
      'name=${Uri.encodeComponent(name)}',
      'category=$category',
      if (campaignId != null && campaignId.trim().isNotEmpty) 'campaignId=${Uri.encodeComponent(campaignId.trim())}',
      if (postbackUrl != null && postbackUrl.trim().isNotEmpty) 'postbackUrl=${Uri.encodeComponent(postbackUrl.trim())}',
    ].join('&');
    await http.post(
      Uri.parse('$baseUrl/advertiser/conversions?$queryParams'),
      headers: _headers,
    );
  }

  Future<bool> fireTestConversion({required String campaignId, String action = 'PURCHASE', int valueMicros = 0}) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/t/conv?campaignId=${Uri.encodeComponent(campaignId)}&action=${Uri.encodeComponent(action)}&valueMicros=$valueMicros'),
      );
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<dynamic>> getAdvertiserViolations() async {
    final res = await http.get(Uri.parse('$baseUrl/advertiser/violations'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> submitAdvertiserAppeal(String violationId, String explanation) async {
    await http.post(
      Uri.parse('$baseUrl/advertiser/appeals?violationId=$violationId&explanation=${Uri.encodeComponent(explanation)}'),
      headers: _headers,
    );
  }

  // --- Advertiser Analytics & Reports ---
  Future<Map<String, dynamic>> getAdvertiserAnalytics([String range = 'Last 7 Days']) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/advertiser/analytics/overview?range=${Uri.encodeComponent(range)}'),
        headers: _headers,
      );
      final data = jsonDecode(res.body);
      return data['data'] ?? {};
    } catch (_) {
      return {};
    }
  }

  Future<String> exportAdvertiserReportCsv([String range = 'All Time']) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/advertiser/reports/export?range=${Uri.encodeComponent(range)}'),
        headers: _headers,
      );
      return res.body;
    } catch (_) {
      return '';
    }
  }

  // Admin
  Future<Map<String, dynamic>> getAdminOverview() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/platform/overview'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  Future<List<dynamic>> getAdminProperties() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/review/properties'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> decideProperty(String propertyId, bool approve) async {
    await http.post(Uri.parse('$baseUrl/admin/review/properties/$propertyId/decision?approved=$approve'), headers: _headers);
  }

  Future<List<dynamic>> getAdminCampaigns() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/review/campaigns'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> decideCampaign(String campaignId, bool approve) async {
    await http.post(Uri.parse('$baseUrl/admin/review/campaigns/$campaignId/decision?approved=$approve'), headers: _headers);
  }

  Future<List<dynamic>> getAdminPayouts() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/payouts'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> approvePayout(String payoutId) async {
    await http.post(Uri.parse('$baseUrl/admin/payouts/$payoutId/approve'), headers: _headers);
  }

  Future<void> markPayoutPaid(String payoutId, String ref) async {
    await http.post(Uri.parse('$baseUrl/admin/payouts/$payoutId/mark-paid?reference=$ref'), headers: _headers);
  }

  Future<Map<String, dynamic>> getLedgerReconciliation() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/ledger/reconciliation'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  Future<List<dynamic>> getFraudAlerts() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/fraud/alerts'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> resolveFraudAlert(String id) async {
    await http.post(Uri.parse('$baseUrl/admin/fraud/alerts/$id/resolve'), headers: _headers);
  }

  Future<List<dynamic>> getAllUsers() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/users'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> toggleUserStatus(String userId, bool suspend) async {
    final action = suspend ? 'suspend' : 'restore';
    await http.post(Uri.parse('$baseUrl/admin/users/$userId/$action'), headers: _headers);
  }

  Future<List<dynamic>> getAdminAppeals() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/appeals'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> decideAppeal(String appealId, bool approve) async {
    await http.post(Uri.parse('$baseUrl/admin/appeals/$appealId/decision?approved=$approve'), headers: _headers);
  }

  Future<List<dynamic>> getCategories() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/categories'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> createCategory(String name, String desc, bool prohibited) async {
    await http.post(
      Uri.parse('$baseUrl/admin/categories?name=${Uri.encodeComponent(name)}&description=${Uri.encodeComponent(desc)}&isProhibited=$prohibited'),
      headers: _headers,
    );
  }

  // Support & Disputes
  Future<List<dynamic>> getSupportTickets() async {
    final res = await http.get(Uri.parse('$baseUrl/support/tickets'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<Map<String, dynamic>> createSupportTicket(String subject, String category, String priority, String message) async {
    final res = await http.post(
      Uri.parse('$baseUrl/support/tickets'),
      headers: _headers,
      body: jsonEncode({
        'subject': subject,
        'category': category,
        'priority': priority,
        'message': message,
      }),
    );
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  Future<List<dynamic>> getTicketMessages(String ticketId) async {
    final res = await http.get(Uri.parse('$baseUrl/support/tickets/$ticketId/messages'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> replySupportTicket(String ticketId, String message) async {
    await http.post(
      Uri.parse('$baseUrl/support/tickets/$ticketId/reply'),
      headers: _headers,
      body: jsonEncode({'message': message}),
    );
  }

  // Notifications
  Future<List<dynamic>> getNotifications() async {
    final res = await http.get(Uri.parse('$baseUrl/notifications'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<int> getUnreadNotificationCount() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/notifications/unread-count'), headers: _headers);
      final data = jsonDecode(res.body);
      return (data['data']?['unreadCount'] as num?)?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> markNotificationAsRead(String id) async {
    await http.post(Uri.parse('$baseUrl/notifications/$id/read'), headers: _headers);
  }

  // Marketplace & Direct Deals
  Future<List<dynamic>> getMarketplaceInventory() async {
    final res = await http.get(Uri.parse('$baseUrl/marketplace/inventory'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<List<dynamic>> getDirectDeals({String? advertiserId, String? publisherId}) async {
    String q = '';
    if (advertiserId != null) q = '?advertiserId=$advertiserId';
    if (publisherId != null) q = '?publisherId=$publisherId';
    final res = await http.get(Uri.parse('$baseUrl/marketplace/direct-deals$q'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<Map<String, dynamic>> createDirectDeal(
      String advertiserId, String publisherId, String placementId, String dealName, int fixedCpmMicros) async {
    final res = await http.post(
      Uri.parse('$baseUrl/marketplace/direct-deals?advertiserId=$advertiserId&publisherId=$publisherId&placementId=$placementId&dealName=${Uri.encodeComponent(dealName)}&fixedCpmMicros=$fixedCpmMicros'),
      headers: _headers,
    );
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  // Super Admin: Non-Automatic Billability & Earnings Reconciliation
  Future<Map<String, dynamic>> finalizeEarnings() async {
    final res = await http.post(Uri.parse('$baseUrl/admin/finance/finalize-earnings'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  // Super Admin: Creative Ad Quality Review Queue
  Future<List<dynamic>> getCreativesReviewQueue() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/review/creatives'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<void> decideCreative(String creativeId, bool approved, {String? rejectionReason}) async {
    String q = '?approved=$approved';
    if (rejectionReason != null) q += '&rejectionReason=${Uri.encodeComponent(rejectionReason)}';
    await http.post(Uri.parse('$baseUrl/admin/review/creatives/$creativeId/decision$q'), headers: _headers);
  }

  // Super Admin: Platform Configuration
  Future<Map<String, dynamic>> getPlatformConfig() async {
    final res = await http.get(Uri.parse('$baseUrl/admin/config'), headers: _headers);
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  Future<void> updatePlatformConfig(Map<String, dynamic> config) async {
    await http.post(
      Uri.parse('$baseUrl/admin/config'),
      headers: _headers,
      body: jsonEncode(config),
    );
  }

  // --- Platform Engines Status ---
  Future<List<dynamic>> getEngines() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/engines'), headers: _headers);
      final data = jsonDecode(res.body);
      return data['data'] ?? [];
    } catch (_) {
      return [];
    }
  }

  // --- Account & Security ---
  Future<void> forgotPassword(String email) async {
    await http.post(
      Uri.parse('$baseUrl/auth/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
  }

  Future<void> resetPassword(String token, String newPassword) async {
    await http.post(
      Uri.parse('$baseUrl/auth/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'token': token, 'newPassword': newPassword}),
    );
  }

  Future<List<dynamic>> getLoginActivity() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/auth/login-activity'), headers: _headers);
      final data = jsonDecode(res.body);
      return data['data'] ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<void> toggleTwoFactor(bool enabled) async {
    await http.post(
      Uri.parse('$baseUrl/auth/2fa'),
      headers: _headers,
      body: jsonEncode({'enabled': enabled}),
    );
  }

  Future<Map<String, dynamic>> updateProfile(String fullName, String? mobileNumber) async {
    final res = await http.put(
      Uri.parse('$baseUrl/auth/profile'),
      headers: _headers,
      body: jsonEncode({'fullName': fullName, 'mobileNumber': mobileNumber}),
    );
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  // --- A/B Testing ---
  Future<List<dynamic>> getAbExperiments() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/advertiser/ab-experiments'), headers: _headers);
      final data = jsonDecode(res.body);
      return data['data'] ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> createAbExperiment({
    required String name,
    required String campaignAId,
    required String campaignBId,
    int splitPercentage = 50,
    String metric = 'CTR',
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/advertiser/ab-experiments?name=${Uri.encodeComponent(name)}&campaignAId=$campaignAId&campaignBId=$campaignBId&splitPercentage=$splitPercentage&metric=$metric'),
      headers: _headers,
    );
    final data = jsonDecode(res.body);
    return data['data'] ?? {};
  }

  Future<void> concludeAbExperiment(String expId, String winnerCampaignId) async {
    await http.post(
      Uri.parse('$baseUrl/advertiser/ab-experiments/$expId/conclude?winnerCampaignId=$winnerCampaignId'),
      headers: _headers,
    );
  }
}

final apiService = ApiService();
