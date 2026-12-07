import 'package:biluca_financas/app/accountability_identifications/accountability_identifications_page.dart';
import 'package:biluca_financas/app/accountability_page/accountability_page.dart';
import 'package:biluca_financas/app/app_layout/app_layout.dart';
import 'package:biluca_financas/app/home/home.dart';
import 'package:biluca_financas/app/investments_control/investments_control_page.dart';
import 'package:biluca_financas/app/investments_report/investments_report_page.dart';
import 'package:biluca_financas/app/navigator_key.dart';
import 'package:biluca_financas/app/settings/settings_page.dart';
import 'package:biluca_financas/app/accountability_monthly_report/monthly_report.dart';
import 'package:biluca_financas/app/accountability_yearly_report/yearly_report.dart';
import 'package:go_router/go_router.dart';

GoRouter routes() {
  return GoRouter(
    initialLocation: '/',
    navigatorKey: navigatorKey,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppLayout(
          fillAvailableHeight: state.uri.path == '/accountability',
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Home(),
          ),
          GoRoute(
            path: '/accountability',
            builder: (context, state) => const AccountabilityPage(),
          ),
          GoRoute(
            path: '/identifications',
            builder: (context, state) =>
                const AccountabilityIdentificationsPage(),
          ),
          GoRoute(
            path: '/monthly-report',
            builder: (context, state) => const MonthlyReport(),
          ),
          GoRoute(
            path: '/yearly-report',
            builder: (context, state) => const YearlyReport(),
          ),
          GoRoute(
            path: '/investments-report',
            builder: (context, state) => const InvestmentsReportPage(),
          ),
          GoRoute(
            path: '/investments-control',
            builder: (context, state) => const InvestmentsControlPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          )
        ],
      ),
    ],
  );
}
