import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme.dart';
import 'core/routes.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/service_provider.dart';
import 'services/data_service.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'views/auth/splash_screen.dart';
import 'views/auth/login_page.dart';
import 'views/auth/register_page.dart';
import 'views/client/home_client.dart';
import 'views/client/service_detail_page.dart';
import 'views/client/booking_page.dart';
import 'views/client/history_page.dart';
import 'views/client/promo_page.dart';
import 'views/pro/dashboard_pro.dart';
import 'views/pro/service_form_page.dart';
import 'views/pro/schedule_page.dart';
import 'views/pro/promo_management_page.dart';
import 'views/pro/bookings_management_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR', null);
  await DataService.instance.init();
  await AuthService.instance.init();
  await NotificationService.instance.init();
  runApp(const ServiceBookingApp());
}

class ServiceBookingApp extends StatelessWidget {
  const ServiceBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
      ],
      child: MaterialApp(
        title: 'ServiceBooking',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
          AppRoutes.login: (_) => const LoginPage(),
          AppRoutes.register: (_) => const RegisterPage(),
          AppRoutes.clientHome: (_) => const HomeClient(),
          AppRoutes.serviceDetail: (_) => const ServiceDetailPage(),
          AppRoutes.booking: (_) => const BookingPage(),
          AppRoutes.promoCode: (_) => const PromoPage(),
          AppRoutes.proDashboard: (_) => const DashboardPro(),
          AppRoutes.serviceForm: (_) => const ServiceFormPage(),
          AppRoutes.schedule: (_) => const SchedulePage(),
          AppRoutes.promoManagement: (_) => const PromoManagementPage(),
          AppRoutes.bookingsManagement: (_) => const BookingsManagementPage(),
        },
      ),
    );
  }
}
