import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Eventos
abstract class TaskEvent {}

class LoadTasksEvent extends TaskEvent {}

class AddTaskEvent extends TaskEvent {
  final String task;
  AddTaskEvent(this.task);
}

class DeleteTaskEvent extends TaskEvent {
  final String task;
  DeleteTaskEvent(this.task);
}

class EditTaskEvent extends TaskEvent {
  final String oldTask;
  final String newTask;
  EditTaskEvent(this.oldTask, this.newTask);
}

// Estado
class TaskState {
  final List<String> tasks;
  TaskState(this.tasks);
}

// Bloc
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final SharedPreferences prefs;

  TaskBloc(this.prefs) : super(TaskState([])) {
    on<LoadTasksEvent>((event, emit) {
      final storedTasks = prefs.getStringList('tasks') ?? [];
      emit(TaskState(storedTasks));
    });

    on<AddTaskEvent>((event, emit) {
      final updatedTasks = List<String>.from(state.tasks)..add(event.task);
      prefs.setStringList('tasks', updatedTasks);
      emit(TaskState(updatedTasks));
    });

    on<DeleteTaskEvent>((event, emit) {
      final updatedTasks = List<String>.from(state.tasks)..remove(event.task);
      prefs.setStringList('tasks', updatedTasks);
      emit(TaskState(updatedTasks));
    });

    on<EditTaskEvent>((event, emit) {
      final updatedTasks = List<String>.from(state.tasks);
      final index = updatedTasks.indexOf(event.oldTask);
      if (index != -1) {
        updatedTasks[index] = event.newTask;
        prefs.setStringList('tasks', updatedTasks);
        emit(TaskState(updatedTasks));
      }
    });
  }
}
