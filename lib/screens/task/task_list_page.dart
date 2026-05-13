import 'package:agenda_nusantara/models/user.dart';
import 'package:agenda_nusantara/screens/task/add_important_task_page.dart';
import 'package:agenda_nusantara/screens/task/add_regular_task_page.dart';
import 'package:agenda_nusantara/screens/task/detail_task_page.dart';
import 'package:agenda_nusantara/screens/task/edit_task_page.dart';
import 'package:agenda_nusantara/services/notification_service.dart';
import 'package:agenda_nusantara/services/task_service.dart';
import 'package:agenda_nusantara/utils/app_colors.dart';
import 'package:agenda_nusantara/widgets/dialogs/confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/task.dart';

class TaskListPage extends StatefulWidget {
  final User user;
  const TaskListPage({
    super.key,
    required this.user,
  });

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final _taskService = TaskService();
  List<Task> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final tasks = await _taskService.getAllTasksByUser(widget.user.id!);
    setState(() {
      _tasks = tasks;
      _loading = false;
    });
  }

  Future<void> _toggleCompleted(Task task) async {
    final isNowCompleted = task.isCompleted == 0;

    final updated = Task(
      id: task.id,
      userId: widget.user.id!,
      title: task.title,
      description: task.description,
      dueDate: task.dueDate,
      category: task.category,
      isCompleted: isNowCompleted ? 1 : 0,
      completedDate: isNowCompleted ? DateTime.now().toIso8601String() : null,
    );

    await _taskService.updateTask(updated);

    await _loadTasks();
  }

  Future<void> _detailTask(Task task) async {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailTaskPage(
          user: widget.user,
          task: task,
        ),
      ),
    );
  }

  Future<void> _editTask(Task task) async {
    Navigator.pop(context);

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditTaskPage(
          user: widget.user,
          task: task,
        ),
      ),
    );

    if (result == true) {
      await _loadTasks();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              10,
            ),
          ),
          content: const Text(
            'Tugas berhasil diperbarui',
          ),
        ),
      );
    }
  }

  Future<void> _deleteTask(Task task) async {
    final confirm = await showConfirmDialog(
        context: context,
        title: 'Hapus Tugas',
        message: 'Apakah Anda yakin ingin menghapus tugas ini?',
        icon: Icons.delete_outline_rounded,
        confirmText: 'Hapus',
        cancelText: 'Batal');

    if (confirm != true) return;

    final result = await _taskService.deleteTask(
      task.id!,
    );

    if (!mounted) return;

    Navigator.pop(context);

    if (result.isSuccess) {
      await _loadTasks();

      await NotificationService().cancelNotification(
        task.id!,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: const Text(
            'Tugas berhasil dihapus',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: const Text(
            'Gagal menghapus tugas',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 4,
        shadowColor: Colors.black26,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primary),
          onPressed: () => Navigator.of(context).pop(true),
        ),
        title: Text(
          'Daftar Tugas',
          style: GoogleFonts.inter(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTasks,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _tasks.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.task_alt_rounded,
                                  size: 64,
                                  color: AppColors.primary,
                                ),
                              ),

                              const SizedBox(height: 24),

                              Text(
                                'Belum ada tugas',
                                style: GoogleFonts.inter(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                'Yuk tambahkan tugas pertama kamu 🚀',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black54,
                                  height: 1.5,
                                ),
                              ),

                              const SizedBox(height: 32),

                              // BUTTON TUGAS PENTING
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.danger,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddImportantTaskPage(
                                          user: widget.user,
                                        ),
                                      ),
                                    );

                                    if (result == true) {
                                      await _loadTasks();

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          content: const Text(
                                            'Tugas berhasil dibuat',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.priority_high_rounded,
                                  ),
                                  label: Text(
                                    'Tambah Tugas Penting',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // BUTTON TUGAS BIASA
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.secondary,
                                    side: const BorderSide(
                                      color: AppColors.secondary,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AddRegularTaskPage(
                                          user: widget.user,
                                        ),
                                      ),
                                    );

                                    if (result == true) {
                                      await _loadTasks();

                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          content: const Text(
                                            'Tugas berhasil dibuat',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.low_priority_rounded,
                                  ),
                                  label: Text(
                                    'Tambah Tugas Biasa',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _tasks.length,
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          return Container(
                            margin: const EdgeInsets.only(
                              bottom: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border(
                                bottom: BorderSide(
                                  color: task.category == 'Penting'
                                      ? AppColors.danger
                                      : AppColors.secondary,
                                  width: 3,
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(
                                    0.05,
                                  ),
                                  blurRadius: 6,
                                  offset: const Offset(
                                    0,
                                    4,
                                  ),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                splashColor: Colors.grey.withOpacity(
                                  0.08,
                                ),
                                highlightColor: Colors.grey.withOpacity(
                                  0.05,
                                ),
                                onTap: () => _toggleCompleted(task),
                                onLongPress: () {
                                  showModalBottomSheet(
                                    context: context,
                                    backgroundColor: Colors.white,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(
                                          24,
                                        ),
                                      ),
                                    ),
                                    builder: (_) {
                                      return Padding(
                                        padding: const EdgeInsets.all(
                                          20,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // HANDLE
                                            Container(
                                              width: 40,
                                              height: 4,
                                              margin: const EdgeInsets.only(
                                                bottom: 20,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.grey.shade300,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  20,
                                                ),
                                              ),
                                            ),

                                            ListTile(
                                              leading: const Icon(
                                                Icons.info_outline_rounded,
                                              ),
                                              title: Text(
                                                'Detail',
                                                style: GoogleFonts.inter(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              onTap: () => _detailTask(task),
                                            ),

                                            ListTile(
                                              leading: const Icon(
                                                Icons.edit_rounded,
                                              ),
                                              title: Text(
                                                'Edit',
                                                style: GoogleFonts.inter(
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              onTap: () => _editTask(task),
                                            ),

                                            ListTile(
                                              leading: const Icon(
                                                Icons.delete_rounded,
                                                color: AppColors.danger,
                                              ),
                                              title: Text(
                                                'Hapus',
                                                style: GoogleFonts.inter(
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.danger,
                                                ),
                                              ),
                                              onTap: () => _deleteTask(task),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 6,
                                  ),
                                  leading: Checkbox(
                                    value: task.isCompleted == 1,
                                    onChanged: (_) => _toggleCompleted(task),
                                  ),
                                  title: Text(
                                    task.title,
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: task.isCompleted == 1
                                          ? Colors.grey.shade500
                                          : Colors.black,
                                      decoration: task.isCompleted == 1
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                  subtitle: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: task.category == 'Penting'
                                              ? AppColors.danger
                                              : AppColors.secondary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 4,
                                      ),
                                      Text(
                                        task.category,
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: task.category == 'Penting'
                                              ? AppColors.danger
                                              : AppColors.secondary,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 12,
                                      ),
                                      Text(
                                        DateFormat(
                                          'dd MMMM yyyy',
                                          'id_ID',
                                        ).format(
                                          DateTime.parse(
                                            task.dueDate,
                                          ),
                                        ),
                                        style: GoogleFonts.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w400,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: Icon(
                                    Icons.play_arrow_rounded,
                                    color: task.category == 'Penting'
                                        ? AppColors.danger
                                        : AppColors.secondary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
    );
  }
}
