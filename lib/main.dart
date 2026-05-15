import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/property_provider.dart';
import 'core/providers/favorite_provider.dart';
import 'core/providers/notification_provider.dart';
import 'core/providers/subscription_provider.dart';
import 'core/providers/contract_provider.dart';
import 'core/providers/owner_provider.dart';
import 'core/providers/agent_provider.dart';
import 'core/providers/admin_provider.dart';
import 'core/providers/chat_provider.dart';
import 'core/providers/payment_provider.dart';
import 'core/providers/occupancy_request_provider.dart';
import 'core/services/notification_polling_scope.dart';
import 'core/services/api_service.dart';
import 'core/models/property.dart';
import 'core/models/user.dart';

// Screens
import 'features/splash/screens/splash_screen.dart';

// Auth screens
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/reset_password_screen.dart';

// Home & Search screens
import 'features/home/screens/home_screen.dart';
import 'features/search/screens/search_screen.dart';

// Property screens
import 'features/property/screens/create_property_screen.dart';
import 'features/property/screens/create_property_stepper_screen.dart';
import 'features/property/screens/create_property_with_owner_screen.dart';
import 'features/property/screens/occupancy_screen.dart';
import 'features/property_details/screens/property_details_screen.dart';

// Profile & Favorites
import 'features/profile/screens/profile_screen.dart';
import 'features/favorites/screens/favorites_screen.dart';

// Client screens
import 'features/client/screens/client_dashboard_screen.dart';
import 'features/client/screens/client_favorites_screen.dart';
import 'features/client/screens/client_transactions_screen.dart';
import 'features/client/screens/client_receipts_screen.dart';
import 'features/client/screens/client_notifications_screen.dart';
import 'features/client/screens/client_help_screen.dart';
import 'features/client/screens/client_properties_filter_screen.dart';
import 'features/client/screens/client_occupancy_detail_screen.dart';
import 'features/client/screens/client_payments_screen.dart';
import 'features/client/screens/client_payment_stripe_screen.dart';

// Owner screens
import 'features/owner/screens/register_owner_screen.dart';
import 'features/owner/screens/owner_dashboard_screen.dart';
import 'features/owner/screens/owner_properties_screen.dart';
import 'features/owner/screens/owner_agents_screen.dart';
import 'features/owner/screens/owner_occupants_screen.dart';
import 'features/owner/screens/owner_transactions_screen.dart';
import 'features/owner/screens/owner_chat_list_screen.dart';
import 'features/owner/screens/owner_notifications_screen.dart';

// Agent screens
import 'features/agent/screens/agent_dashboard_screen.dart';
import 'features/agent/screens/agent_properties_screen.dart';

import 'features/agent/screens/agent_discussions_screen.dart';
import 'features/agent/screens/agent_occupancy_requests_screen.dart';
import 'features/agent/screens/agent_notifications_screen.dart';

import 'features/agent/screens/agent_profile_screen.dart';

// Admin screens
import 'features/admin/screens/admin_dashboard_screen.dart';
import 'features/admin/screens/admin_all_properties_screen.dart';
import 'features/admin/screens/admin_withdrawals_screen.dart';
import 'features/admin/screens/admin_properties_screen.dart';
import 'features/admin/screens/admin_users_screen.dart';
import 'features/admin/screens/admin_transactions_screen.dart';
import 'features/admin/screens/admin_transaction_detail_screen.dart';
import 'features/admin/screens/admin_contracts_screen.dart';
import 'features/admin/screens/admin_contract_detail_screen.dart';
import 'features/admin/screens/admin_all_conversations_screen.dart';
import 'features/admin/screens/admin_reports_screen.dart';
import 'features/admin/screens/admin_user_report_screen.dart';
import 'features/admin/screens/admin_activity_feed_screen.dart';
import 'features/admin/screens/admin_user_detail_screen.dart';
import 'features/admin/screens/admin_conversation_search_screen.dart';

// Chat screens
import 'features/chat/screens/chat_list_screen.dart';
import 'features/chat/screens/chat_detail_screen.dart';

// Notifications
import 'features/notifications/screens/notifications_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ApiService.init();
  
  // Initialize date formatting for French locale
  await initializeDateFormatting('fr_FR', null);
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Helper method to build PropertyDetailsScreen with fallback
  Widget _buildPropertyDetailsScreen(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final property = args?['property'] as Property?;
    final fallbackProperty = property ?? _createEmptyProperty();
    return PropertyDetailsScreen(property: fallbackProperty);
  }

  // Create empty property for fallback
  Property _createEmptyProperty() => Property(
    id: 0,
    title: '',
    description: '',
    catalogType: 'residential',
    propertyType: 'apartment',
    operationType: 'rent',
    price: 0,
    currency: 'XOF',
    condition: 'good',
    address: '',
    city: '',
    region: '',
    latitude: 0,
    longitude: 0,
    bedrooms: 0,
    bathrooms: 0,
    surfaceArea: 0,
    floors: 0,
    starRating: 0,
    mainPhotoUrl: '',
    photos: [],
    amenities: [],
    ownerId: 0,
  );

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PropertyProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => ContractProvider()),
        ChangeNotifierProvider(create: (_) => OwnerProvider()),
        ChangeNotifierProvider(create: (_) => AgentProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => OccupancyRequestProvider()),
      ],
      child: NotificationPollingScope(
        child: MaterialApp(
          title: 'Orizon Immo',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primaryColor: const Color(0xFF1E88E5), // Bleu primaire
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF1E88E5),
              primary: const Color(0xFF1E88E5), // Bleu
              secondary: const Color(0xFF4CAF50), // Vert comme couleur secondaire
              surface: Colors.white, // Blanc pour surfaces
              background: Colors.white, // Blanc pour arrière-plan
              onPrimary: Colors.white, // Texte sur primaire (blanc)
              onSecondary: Colors.white, // Texte sur secondaire (blanc)
            ),
            fontFamily: 'Roboto',
            scaffoldBackgroundColor: Colors.white, // Blanc
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E88E5), // Bleu
              foregroundColor: Colors.white, // Blanc
              elevation: 0,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5), // Bleu
                foregroundColor: Colors.white, // Blanc
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            cardTheme: CardThemeData(
              color: Colors.white, // Blanc
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.grey[50], // Très léger gris pour contraste
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[200]!), // Gris très clair
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF1E88E5), width: 2), // Bleu
              ),
            ),
          ),
          home: const SplashScreen(),
          routes: {
            // ========== AUTH ROUTES ==========
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegisterScreen(),
            '/forgot-password': (context) => const ForgotPasswordScreen(),
            '/reset-password': (context) {
              final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
              return ResetPasswordScreen(
                email: args?['email'] ?? '',
                token: args?['token'] ?? '',
              );
            },
  
            // ========== HOME & SEARCH ROUTES ==========
            '/home': (context) => const HomeScreen(),
            '/search': (context) => const SearchScreen(),
  
            // ========== PROPERTY ROUTES ==========
            '/property/create': (context) => CreatePropertyScreen(),
            '/property/create/stepper': (context) => const CreatePropertyStepperScreen(),
            '/property/details': (context) => _buildPropertyDetailsScreen(context),
  
            // ========== CLIENT ROUTES ==========
            '/client/dashboard': (context) => const ClientDashboardScreen(),
            '/client/favorites': (context) => const ClientFavoritesScreen(),
            '/client/transactions': (context) => const ClientTransactionsScreen(),
            '/client/receipts': (context) => const ClientReceiptsScreen(),
            '/client/notifications': (context) => const ClientNotificationsScreen(),
            '/client/help': (context) => const ClientHelpScreen(),
            '/client/properties/filter': (context) => const ClientPropertiesFilterScreen(),
            '/client/occupancy/detail': (context) {
              final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
              final contract = args?['contract'];
              return ClientOccupancyDetailScreen(contract: contract);
            },
            '/client/payments': (context) => const ClientPaymentsScreen(),
            '/client/payment/stripe': (context) {
              final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
              return ClientPaymentStripeScreen(
                amount: args?['amount'] ?? 0,
                paymentType: args?['paymentType'] ?? 'monthly_rent',
                contract: args?['contract'],
              );
            },
  
            // ========== OWNER ROUTES ==========
            '/owner/register': (context) => const RegisterOwnerScreen(),
            '/owner/dashboard': (context) => const OwnerDashboardScreen(),
            '/owner/properties': (context) => const OwnerPropertiesScreen(),
            '/owner/agents': (context) => const OwnerAgentsScreen(),
            '/owner/occupants': (context) => const OwnerOccupantsScreen(),
            '/owner/transactions': (context) => const OwnerTransactionsScreen(),
            '/owner/chat': (context) => const OwnerChatListScreen(),
            '/owner/notifications': (context) => const OwnerNotificationsScreen(),
  
            // ========== AGENT ROUTES ==========
            '/agent/dashboard': (context) => const AgentDashboardScreen(),
            '/agent/properties': (context) => const AgentPropertiesScreen(),
            '/agent/register-owner': (context) => const RegisterOwnerScreen(),
            '/agent/properties/create/with-owner': (context) => const CreatePropertyWithOwnerScreen(),
  '/agent/discussions': (context) => const AgentDiscussionsScreen(),
            '/agent/occupancy-requests': (context) => const AgentOccupancyRequestsScreen(),
            '/agent/notifications': (context) => const AgentNotificationsScreen(),
            '/agent/profile': (context) => AgentProfileScreen(),
  
            // ========== ADMIN ROUTES ==========
            '/admin/dashboard': (context) => const AdminDashboardScreen(),
            '/admin/agents': (context) => const AdminUsersScreen(initialIndex: 2),
            '/admin/owners': (context) => const AdminUsersScreen(initialIndex: 3),
            '/admin/users': (context) => const AdminUsersScreen(),
            '/admin/all-properties': (context) => const AdminAllPropertiesScreen(),
            '/admin/properties': (context) => const AdminPropertiesScreen(),
            '/admin/withdrawals': (context) => const AdminWithdrawalsScreen(),
            '/admin/pending-validations': (context) => const AdminAllPropertiesScreen(),
            '/admin/transactions': (context) => const AdminTransactionsScreen(),
            '/admin/transaction/:id': (context) {
              final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
              return AdminTransactionDetailScreen(transaction: args?['transaction']);
            },
            '/admin/contracts': (context) => const AdminContractsScreen(),
            '/admin/contract/:id': (context) {
              final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
              return AdminContractDetailScreen(contract: args?['contract']);
            },
            '/admin/conversations': (context) => const AdminAllConversationsScreen(),
            '/admin/reports': (context) => const AdminReportsScreen(),
            '/admin/report/user/:id': (context) {
              final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
              return AdminUserReportScreen(userName: args?['userName'] ?? '', userType: args?['userType'] ?? '');
            },
            '/admin/activity': (context) => const AdminActivityFeedScreen(),
            '/admin/user/detail': (context) {
              final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
              final user = args?['user'];
              if (user != null) {
                return AdminUserDetailScreen(user: user);
              }
              // Fallback: create empty user if not provided
              return AdminUserDetailScreen(user: User(
                id: 0,
                email: '',
                userType: 'user',
                role: 'user',
                status: 'active',
                createdAt: DateTime.now(),
              ));
            },
            '/admin/conversations/search': (context) => const AdminConversationSearchScreen(),
  
            // ========== PROFILE & FAVORITES ROUTES ==========
            '/profile': (context) => const ProfileScreen(),
            '/favorites': (context) => const FavoritesScreen(),
  
            // ========== CHAT ROUTES ==========
            '/chat/list': (context) => const ChatListScreen(),
            '/chat/:id': (context) {
              final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
              return ChatDetailScreen(conversation: args?['conversation']);
            },
  
            // ========== NOTIFICATION ROUTES ==========
            '/notifications': (context) => const NotificationsScreen(),
  
            // ========== OCCUPANCY ROUTE ==========
            '/occupancy': (context) {
              final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
              final property = args?['property'] as Property?;
              final fallbackProperty = property ?? _createEmptyProperty();
              return OccupancyScreen(property: fallbackProperty);
            },
          },
        ),
      ),
    );
  }
}

