import 'package:flutter/material.dart';
import '../domain/entities/task_entity.dart';
import '../presentation/auth/forgot_password_screen.dart';
import '../presentation/auth/login_screen.dart';
import '../presentation/auth/onboarding_screen.dart';
import '../presentation/auth/register_screen.dart';
import '../presentation/auth/splash_screen.dart';
import '../presentation/dashboard/dashboard_screen.dart';
import '../presentation/profile/profile_screen.dart';
import '../presentation/tasks/add_task_screen.dart';
import '../presentation/tasks/all_tasks_screen.dart';
import '../presentation/tasks/edit_task_screen.dart';
import '../presentation/tasks/task_details_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String dashboard = '/dashboard';
  static const String allTasks = '/tasks';
  static const String addTask = '/add-task';
  static const String editTask = '/edit-task';
  static const String taskDetails = '/task-details';
  static const String profile = '/profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen());
      case allTasks:
        return MaterialPageRoute(builder: (_) => const AllTasksScreen());
      case addTask:
        return MaterialPageRoute(builder: (_) => const AddTaskScreen());
      case editTask:
        final task = settings.arguments as TaskEntity;
        return MaterialPageRoute(builder: (_) => EditTaskScreen(task: task));
      case taskDetails:
        final task = settings.arguments as TaskEntity;
        return MaterialPageRoute(builder: (_) => TaskDetailsScreen(task: task));
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
