import 'package:get/get.dart';
import '../services/storage_service.dart';
import '../../modules/home/controllers/home_controller.dart';
import '../../modules/tasks/controllers/task_controller.dart';
import '../../modules/goals/controllers/goal_controller.dart';
import '../../modules/habits/controllers/habit_controller.dart';
import '../../modules/reflection/controllers/reflection_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // Core services
    Get.putAsync<StorageService>(() async {
      final service = StorageService();
      return await service.init();
    }, permanent: true);

    // Controllers - lazy loaded
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<TaskController>(() => TaskController(), fenix: true);
    Get.lazyPut<GoalController>(() => GoalController(), fenix: true);
    Get.lazyPut<HabitController>(() => HabitController(), fenix: true);
    Get.lazyPut<ReflectionController>(() => ReflectionController(), fenix: true);
  }
}
