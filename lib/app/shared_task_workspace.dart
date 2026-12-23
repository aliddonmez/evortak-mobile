import '../features/tasks/application/task_view_model.dart';
import '../features/tasks/domain/home_task.dart';
import 'household_record_workspace.dart';

// P-EV-18.4: a distinct task model for each authenticated home scope.
class SharedTaskWorkspace
    extends HouseholdRecordWorkspace<HomeTask, TaskViewModel> {
  SharedTaskWorkspace(
    super.account,
    super.households,
    super.factory, {
    super.startHousehold,
  });
}
