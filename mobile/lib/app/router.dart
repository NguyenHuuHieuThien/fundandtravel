import 'package:go_router/go_router.dart';

import '../features/auth/splash_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/forgot_password_screen.dart';

import '../features/home/main_shell_screen.dart';

import '../features/groups/group_list_screen.dart';
import '../features/groups/create_group_screen.dart';
import '../features/groups/group_detail_screen.dart';
import '../features/groups/group_settings_screen.dart';

import '../features/members/group_members_screen.dart';
import '../features/funds/fund_list_screen.dart';
import '../features/funds/create_fund_screen.dart';

import '../features/transactions/transaction_list_screen.dart';
import '../features/transactions/create_expense_screen.dart';
import '../features/transactions/create_income_screen.dart';

import '../features/contributions/contribution_list_screen.dart';
import '../features/contributions/create_campaign_screen.dart';

import '../features/payments/payment_method_screen.dart';
import '../features/payments/momo_payment_screen.dart';
import '../features/payments/payment_result_screen.dart';

import '../features/debts/debt_list_screen.dart';
import '../features/budgets/budget_list_screen.dart';
import '../features/reports/group_reports_screen.dart';
import '../features/notifications/notification_list_screen.dart';
import '../features/profile/user_profile_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    // Auth Routes
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
    GoRoute(path: '/forgot-password', builder: (context, state) => const ForgotPasswordScreen()),

    // Main App Shell (Bottom Navigation)
    GoRoute(path: '/home', builder: (context, state) => const MainShellScreen()),

    // Groups Routes
    GoRoute(path: '/groups', builder: (context, state) => const GroupListScreen()),
    GoRoute(path: '/groups/create', builder: (context, state) => const CreateGroupScreen()),
    GoRoute(
      path: '/groups/:groupId',
      builder: (context, state) => GroupDetailScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/settings',
      builder: (context, state) => GroupSettingsScreen(groupId: state.pathParameters['groupId']!),
    ),

    // Sub-module Routes within Group
    GoRoute(
      path: '/groups/:groupId/members',
      builder: (context, state) => GroupMembersScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/funds',
      builder: (context, state) => FundListScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/funds/create',
      builder: (context, state) => CreateFundScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/transactions',
      builder: (context, state) => TransactionListScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/transactions/create-expense',
      builder: (context, state) => CreateExpenseScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/transactions/create-income',
      builder: (context, state) => CreateIncomeScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/contributions',
      builder: (context, state) => ContributionListScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/campaigns/create',
      builder: (context, state) => CreateCampaignScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/debts',
      builder: (context, state) => DebtListScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/budgets',
      builder: (context, state) => BudgetListScreen(groupId: state.pathParameters['groupId']!),
    ),
    GoRoute(
      path: '/groups/:groupId/reports',
      builder: (context, state) => GroupReportsScreen(groupId: state.pathParameters['groupId']!),
    ),

    // Payment Routes
    GoRoute(path: '/payment/methods', builder: (context, state) => const PaymentMethodScreen()),
    GoRoute(path: '/payment/momo', builder: (context, state) => const MomoPaymentScreen()),
    GoRoute(
      path: '/payment/result',
      builder: (context, state) => PaymentResultScreen(status: state.uri.queryParameters['status'] ?? 'SUCCESS'),
    ),

    // Independent Nav Routes
    GoRoute(path: '/notifications', builder: (context, state) => const NotificationListScreen()),
    GoRoute(path: '/profile', builder: (context, state) => const UserProfileScreen()),
  ],
);
