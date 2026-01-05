import 'package:get/get.dart';
import '../modules/splash/views/splash_view.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/home/views/home_view.dart';
import '../modules/main/views/main_view.dart';
import '../modules/tasks/views/task_list_view.dart';
import '../modules/tasks/views/add_task_view.dart';
import '../modules/goals/views/goals_view.dart';
import '../modules/goals/views/add_goal_view.dart';
import '../modules/habits/views/habits_view.dart';
import '../modules/habits/views/add_habit_view.dart';
import '../modules/reflection/views/reflection_view.dart';
import '../modules/reflection/views/add_reflection_view.dart';
import '../modules/focus/views/focus_view.dart';
import '../modules/analytics/views/analytics_view.dart';

part 'app_routes.dart';

class AppPages {
  static const initial = Routes.splash;

  static final routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: Routes.onboarding,
      page: () => const OnboardingView(),
    ),
    GetPage(
      name: Routes.main,
      page: () => const MainView(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
    ),
    GetPage(
      name: Routes.tasks,
      page: () => const TaskListView(),
    ),
    GetPage(
      name: Routes.addTask,
      page: () => const AddTaskView(),
    ),
    GetPage(
      name: Routes.goals,
      page: () => const GoalsView(),
    ),
    GetPage(
      name: Routes.addGoal,
      page: () => const AddGoalView(),
    ),
    GetPage(
      name: Routes.habits,
      page: () => const HabitsView(),
    ),
    GetPage(
      name: Routes.addHabit,
      page: () => const AddHabitView(),
    ),
    GetPage(
      name: Routes.reflection,
      page: () => const ReflectionView(),
    ),
    GetPage(
      name: Routes.addReflection,
      page: () => const AddReflectionView(),
    ),
    GetPage(
      name: Routes.focus,
      page: () => const FocusView(),
    ),
    GetPage(
      name: Routes.analytics,
      page: () => const AnalyticsView(),
    ),
  ];
}
