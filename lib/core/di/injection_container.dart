import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/appointment/domain/repositories/appointment_repository.dart';
import '../../features/appointment/domain/repositories/user_appointment_repository.dart';
import '../../features/appointment/domain/usecases/get_appointments_usecase.dart';
import '../../features/appointment/domain/usecases/update_appointment_status_usecase.dart';
import '../../features/appointment/domain/usecases/update_appointment_usecase.dart';
import '../../features/appointment/domain/usecases/book_appointment_usecase.dart';
import '../../features/appointment/domain/usecases/get_user_appointments_usecase.dart';
import '../../features/appointment/domain/usecases/get_todays_appointments_usecase.dart';
import '../../features/appointment/domain/usecases/get_todays_revenue_usecase.dart';
import '../../features/appointment/domain/usecases/get_weekly_revenue_usecase.dart';
import '../../features/appointment/domain/usecases/get_monthly_revenue_usecase.dart';
import '../../features/appointment/domain/usecases/get_pending_appointments_count_usecase.dart';
import '../../features/appointment/presentation/admin_appointment_view_model.dart';
import '../../features/appointment/presentation/user_appointment_view_model.dart';
import '../../features/appointment/presentation/admin_dashboard_view_model.dart';
import '../../features/staff/domain/repositories/staff_repository.dart';
import '../../features/staff/domain/usecases/get_all_staff_usecase.dart';
import '../../features/staff/domain/usecases/create_staff_usecase.dart';
import '../../features/staff/domain/usecases/update_staff_usecase.dart';
import '../../features/staff/domain/usecases/delete_staff_usecase.dart';
import '../../features/staff/domain/usecases/get_active_staff_count_usecase.dart';
import '../../features/staff/presentation/staff_view_model.dart';
import '../../features/service/domain/repositories/service_repository.dart';
import '../../features/service/domain/repositories/user_service_repository.dart';
import '../../features/service/domain/usecases/get_all_services_usecase.dart';
import '../../features/service/domain/usecases/get_service_by_id_usecase.dart';
import '../../features/service/domain/usecases/create_service_usecase.dart';
import '../../features/service/domain/usecases/update_service_usecase.dart';
import '../../features/service/domain/usecases/delete_service_usecase.dart';
import '../../features/service/presentation/admin_service_view_model.dart';
import '../../features/service/presentation/user_service_view_model.dart';
import '../../features/user/domain/repositories/user_repository.dart';
import '../../features/user/domain/repositories/customer_repository.dart';
import '../../features/user/domain/usecases/get_user_profile_usecase.dart';
import '../../features/user/domain/usecases/update_user_profile_usecase.dart';
import '../../features/user/domain/usecases/get_all_customers_usecase.dart';
import '../../features/user/domain/usecases/get_customer_by_id_usecase.dart';
import '../../features/user/domain/usecases/create_customer_usecase.dart';
import '../../features/user/domain/usecases/update_customer_usecase.dart';
import '../../features/user/domain/usecases/delete_customer_usecase.dart';
import '../../features/user/domain/usecases/create_admin_usecase.dart';
import '../../features/user/domain/repositories/admin_repository.dart';
import '../../features/user/presentation/user_profile_view_model.dart';
import '../../features/user/presentation/customer_view_model.dart';
import '../../utils/notification_service.dart';

// Import datasources and implementations
import '../../features/appointment/data/datasources/appointment_firebase_datasource.dart';
import '../../features/appointment/data/repositories/appointment_repository_impl.dart';
import '../../features/appointment/data/repositories/user_appointment_repository_impl.dart';
import '../../features/staff/data/datasources/staff_firebase_datasource.dart';
import '../../features/staff/data/repositories/staff_repository_impl.dart';
import '../../features/service/data/datasources/service_firebase_datasource.dart';
import '../../features/service/data/repositories/service_repository_impl.dart';
import '../../features/service/data/repositories/user_service_repository_impl.dart';
import '../../features/user/data/datasources/customer_firebase_datasource.dart';
import '../../features/user/data/datasources/admin_firebase_datasource.dart';
// user_local_datasource removed; use CustomerFirebaseDataSource instead
import '../../features/user/data/repositories/user_repository_impl.dart';
import '../../features/user/data/repositories/customer_repository_impl.dart';
import '../../features/user/data/repositories/admin_repository_impl.dart';
final getIt = GetIt.instance;

void setupDependencyInjection() {
  // Core Firebase
  final firestore = FirebaseFirestore.instance;

  // Register NotificationService
  getIt.registerLazySingleton<NotificationService>(
    () => NotificationService(firestore),
  );

  // Data Sources
  getIt.registerLazySingleton<AppointmentFirebaseDataSource>(
    () => AppointmentFirebaseDataSourceImpl(),
  );

  getIt.registerLazySingleton<StaffFirebaseDataSource>(
    () => StaffFirebaseDataSourceImpl(),
  );

  getIt.registerLazySingleton<ServiceFirebaseDataSource>(
    () => ServiceFirebaseDataSourceImpl(),
  );


  getIt.registerLazySingleton<CustomerFirebaseDataSource>(
    () => CustomerFirebaseDataSourceImpl(),
  );

  getIt.registerLazySingleton<AdminFirebaseDataSource>(
    () => AdminFirebaseDataSourceImpl(),
  );

  // Repositories
  getIt.registerLazySingleton<AppointmentRepository>(
    () => AppointmentRepositoryImpl(getIt<AppointmentFirebaseDataSource>()),
  );

  getIt.registerLazySingleton<UserAppointmentRepository>(
    () => UserAppointmentRepositoryImpl(getIt<AppointmentFirebaseDataSource>()),
  );

  getIt.registerLazySingleton<StaffRepository>(
    () => StaffRepositoryImpl(getIt<StaffFirebaseDataSource>()),
  );

  getIt.registerLazySingleton<ServiceRepository>(
    () => ServiceRepositoryImpl(getIt<ServiceFirebaseDataSource>()),
  );

  getIt.registerLazySingleton<UserServiceRepository>(
    () => UserServiceRepositoryImpl(getIt<ServiceFirebaseDataSource>()),
  );

  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(getIt<CustomerFirebaseDataSource>()),
  );

  getIt.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(getIt<CustomerFirebaseDataSource>()),
  );

  getIt.registerLazySingleton<AdminRepository>(
    () => AdminRepositoryImpl(getIt<AdminFirebaseDataSource>()),
  );

  // User Use Cases
  getIt.registerLazySingleton<GetUserProfileUseCase>(
    () => GetUserProfileUseCase(getIt<UserRepository>()),
  );

  getIt.registerLazySingleton<UpdateUserProfileUseCase>(
    () => UpdateUserProfileUseCase(getIt<UserRepository>()),
  );

  // Customer Use Cases
  getIt.registerLazySingleton<GetAllCustomersUseCase>(
    () => GetAllCustomersUseCase(getIt<CustomerRepository>()),
  );

  getIt.registerLazySingleton<GetCustomerByIdUseCase>(
    () => GetCustomerByIdUseCase(getIt<CustomerRepository>()),
  );

  getIt.registerLazySingleton<CreateCustomerUseCase>(
    () => CreateCustomerUseCase(getIt<CustomerRepository>()),
  );

  getIt.registerLazySingleton<UpdateCustomerUseCase>(
    () => UpdateCustomerUseCase(getIt<CustomerRepository>()),
  );

  getIt.registerLazySingleton<DeleteCustomerUseCase>(
    () => DeleteCustomerUseCase(getIt<CustomerRepository>()),
  );

  getIt.registerLazySingleton<CreateAdminUseCase>(
    () => CreateAdminUseCase(getIt<AdminRepository>()),
  );

  // Use Cases
  getIt.registerLazySingleton<GetAppointmentsUseCase>(
    () => GetAppointmentsUseCase(getIt<AppointmentRepository>()),
  );

  getIt.registerLazySingleton<UpdateAppointmentStatusUseCase>(
    () => UpdateAppointmentStatusUseCase(getIt<AppointmentRepository>()),
  );

  getIt.registerLazySingleton<UpdateAppointmentUseCase>(
    () => UpdateAppointmentUseCase(getIt<AppointmentRepository>()),
  );

  getIt.registerLazySingleton<BookAppointmentUseCase>(
    () => BookAppointmentUseCase(getIt<UserAppointmentRepository>()),
  );

  getIt.registerLazySingleton<GetUserAppointmentsUseCase>(
    () => GetUserAppointmentsUseCase(getIt<UserAppointmentRepository>()),
  );

  getIt.registerLazySingleton<GetTodaysAppointmentsUseCase>(
    () => GetTodaysAppointmentsUseCase(getIt<AppointmentRepository>()),
  );

  getIt.registerLazySingleton<GetTodaysRevenueUseCase>(
    () => GetTodaysRevenueUseCase(getIt<AppointmentRepository>()),
  );

  getIt.registerLazySingleton<GetWeeklyRevenueUseCase>(
    () => GetWeeklyRevenueUseCase(getIt<AppointmentRepository>()),
  );

  getIt.registerLazySingleton<GetMonthlyRevenueUseCase>(
    () => GetMonthlyRevenueUseCase(getIt<AppointmentRepository>()),
  );

  getIt.registerLazySingleton<GetPendingAppointmentsCountUseCase>(
    () => GetPendingAppointmentsCountUseCase(getIt<AppointmentRepository>()),
  );

  // Staff Use Cases
  getIt.registerLazySingleton<GetAllStaffUseCase>(
    () => GetAllStaffUseCase(getIt<StaffRepository>()),
  );

  getIt.registerLazySingleton<CreateStaffUseCase>(
    () => CreateStaffUseCase(getIt<StaffRepository>()),
  );

  getIt.registerLazySingleton<UpdateStaffUseCase>(
    () => UpdateStaffUseCase(getIt<StaffRepository>()),
  );

  getIt.registerLazySingleton<DeleteStaffUseCase>(
    () => DeleteStaffUseCase(getIt<StaffRepository>()),
  );

  getIt.registerLazySingleton<GetActiveStaffCountUseCase>(
    () => GetActiveStaffCountUseCase(getIt<StaffRepository>()),
  );

  // Service Use Cases
  getIt.registerLazySingleton<GetAllServicesUseCase>(
    () => GetAllServicesUseCase(getIt<ServiceRepository>()),
  );

  getIt.registerLazySingleton<GetServiceByIdUseCase>(
    () => GetServiceByIdUseCase(getIt<ServiceRepository>()),
  );

  getIt.registerLazySingleton<CreateServiceUseCase>(
    () => CreateServiceUseCase(getIt<ServiceRepository>()),
  );

  getIt.registerLazySingleton<UpdateServiceUseCase>(
    () => UpdateServiceUseCase(getIt<ServiceRepository>()),
  );

  getIt.registerLazySingleton<DeleteServiceUseCase>(
    () => DeleteServiceUseCase(getIt<ServiceRepository>()),
  );

  // View Models - Use singleton for AdminAppointmentViewModel for real-time updates
  getIt.registerLazySingleton<AdminAppointmentViewModel>(
    () => AdminAppointmentViewModel(getIt<AppointmentRepository>()),
  );

  // Use a singleton for UserAppointmentViewModel so multiple screens share state
  getIt.registerLazySingleton<UserAppointmentViewModel>(
    () => UserAppointmentViewModel(getIt<UserAppointmentRepository>()),
  );

  getIt.registerFactory<StaffViewModel>(
    () => StaffViewModel(
      getIt<GetAllStaffUseCase>(),
      getIt<CreateStaffUseCase>(),
      getIt<UpdateStaffUseCase>(),
      getIt<DeleteStaffUseCase>(),
    ),
  );

  getIt.registerFactory<AdminServiceViewModel>(
    () => AdminServiceViewModel(
      getIt<GetAllServicesUseCase>(),
      getIt<CreateServiceUseCase>(),
      getIt<UpdateServiceUseCase>(),
      getIt<DeleteServiceUseCase>(),
    ),
  );

  getIt.registerFactory<UserServiceViewModel>(
    () => UserServiceViewModel(getIt<UserServiceRepository>()),
  );

  getIt.registerFactory<UserProfileViewModel>(
    () => UserProfileViewModel(
      getIt<GetUserProfileUseCase>(),
      getIt<UpdateUserProfileUseCase>(),
    ),
  );

  getIt.registerFactory<CustomerViewModel>(
    () => CustomerViewModel(
      getIt<GetAllCustomersUseCase>(),
      getIt<GetCustomerByIdUseCase>(),
      getIt<CreateCustomerUseCase>(),
      getIt<UpdateCustomerUseCase>(),
      getIt<DeleteCustomerUseCase>(),
    ),
  );

  getIt.registerFactory<AdminDashboardViewModel>(
    () => AdminDashboardViewModel(
      getIt<GetAllStaffUseCase>(),
      getIt<GetActiveStaffCountUseCase>(),
    ),
  );

  // NotificationViewModel - removed from DI, created manually in screens
  // This allows userId to be passed from AuthProvider at runtime
}