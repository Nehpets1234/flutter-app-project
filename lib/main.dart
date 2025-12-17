import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'utils/theme.dart';
import 'screens/landing_page.dart';
import 'screens/customer/onboarding_login_screen.dart';
import 'screens/customer/home_screen.dart';
import 'screens/customer/service_selection_screen.dart';
import 'screens/customer/staff_selection_screen.dart';
import 'screens/customer/service_details_screen.dart';
import 'screens/customer/staff_list_screen.dart';
import 'screens/customer/staff_details_screen.dart';
import 'screens/customer/booking_confirmation_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_notifications_screen.dart';
import 'screens/admin/admin_appointment_management_screen.dart';
import 'screens/admin/admin_staff_management_screen.dart';
import 'screens/admin/admin_service_catalog_screen.dart';
import 'screens/admin/admin_customer_database_screen.dart';
import 'providers/auth_provider.dart';
import 'features/appointment/presentation/admin_appointment_view_model.dart';
import 'providers/appointment_provider.dart';
import 'core/di/injection_container.dart';
import 'models/service.dart';
import 'models/staff.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  setupDependencyInjection();
  runApp(const MyApp());
}

class AppInitialWrapper extends StatelessWidget {
  const AppInitialWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    if (authProvider.isLoggedIn) {
      return const AuthWrapper();
    } else {
      return const LandingPage();
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(getIt()),
        ),
        ChangeNotifierProvider(
          create: (_) => AppointmentProvider(getIt()),
        ),
        ChangeNotifierProvider<AdminAppointmentViewModel>(
          create: (_) => getIt<AdminAppointmentViewModel>(),
        ),
      ],
      child: MaterialApp(
        title: 'SalonStyle',
        theme: AppTheme.themeData,
        debugShowCheckedModeBanner: false,
        home: const AppInitialWrapper(),
        routes: {
          '/onboarding': (context) {
            final args = ModalRoute.of(context)!.settings.arguments;
            bool isAdmin = false;
            bool startWithLogin = false;
            if (args is bool) {
              isAdmin = args;
            } else if (args is Map<String, dynamic>) {
              isAdmin = args['isAdmin'] as bool? ?? false;
              startWithLogin = args['startWithLogin'] as bool? ?? false;
            }
            return OnboardingLoginScreen(isAdminMode: isAdmin, startWithLogin: startWithLogin);
          },
          '/home': (context) => const AuthWrapper(),
          '/admin': (context) => const AdminDashboardScreen(),
          '/services': (context) => const ServiceSelectionScreen(),
          '/service_details': (context) => ServiceDetailsScreen(
                service: ModalRoute.of(context)!.settings.arguments as Service,
              ),
          '/staff': (context) => StaffSelectionScreen(
                selectedService: ModalRoute.of(context)!.settings.arguments as Service,
              ),
          '/admin/appointments': (context) => const AdminAppointmentManagementScreen(),
          '/admin/notifications': (context) => const AdminNotificationsScreen(),
          '/admin/staff': (context) => const AdminStaffManagementScreen(),
          '/admin/services': (context) => const AdminServiceCatalogScreen(),
          '/admin/customers': (context) => const AdminCustomerDatabaseScreen(),
              '/staff_list': (context) => const StaffListScreen(),
              '/staff_details': (context) => const StaffDetailsScreen(),
              '/booking': (context) {
                final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
                return BookingConfirmationScreen(
                  service: args['service'] as Service,
                  staff: args['staff'] as Staff,
                );
              },
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (!authProvider.isLoggedIn) {
      return const OnboardingLoginScreen(isAdminMode: false, startWithLogin: true);
    }

    if (authProvider.currentUser == null) {
      // Show loading while user data is being loaded
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return (authProvider.currentUser!.isAdmin || authProvider.currentUser!.email == 'admin@salon.com')
        ? const AdminDashboardScreen()
        : const HomeScreen();
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2D3748),
        elevation: 0,
      ),
      body: Center(
        child: Text(
          '$title\nComing Soon!',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(
       
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        
        title: Text(widget.title),
      ),
      body: Center(
       
        child: Column(
          
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}


