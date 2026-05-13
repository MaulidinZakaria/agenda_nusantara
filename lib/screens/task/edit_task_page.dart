import 'package:agenda_nusantara/models/user.dart';
import 'package:agenda_nusantara/services/notification_service.dart';
import 'package:agenda_nusantara/services/task_service.dart';
import 'package:agenda_nusantara/utils/app_colors.dart';
import 'package:agenda_nusantara/widgets/buttons/primary_button.dart';
import 'package:agenda_nusantara/widgets/cards/custom_card.dart';
import 'package:agenda_nusantara/widgets/textfields/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/task.dart';

class EditTaskPage extends StatefulWidget {
  final User user;
  final Task task;
  const EditTaskPage({
    super.key,
    required this.user,
    required this.task,
  });

  @override
  State<EditTaskPage> createState() => EditTaskPageState();
}

class EditTaskPageState extends State<EditTaskPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _dateController = TextEditingController();
  final _taskService = TaskService();

  bool _isLoading = false;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();

    _selectedDate = DateTime.parse(
      widget.task.dueDate,
    );

    _titleController.text = widget.task.title;

    _descController.text = widget.task.description;

    _dateController.text = DateFormat(
      'dd MMMM yyyy',
      'id_ID',
    ).format(_selectedDate);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: DateTime(now.year + 5),
      locale: const Locale('id', 'ID'),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;

        _dateController.text = DateFormat(
          'dd MMMM yyyy',
          'id_ID',
        ).format(picked);
      });
    }
  }

  Future<void> _updateTask() async {
    setState(() => _isLoading = true);

    try {
      final title = _titleController.text.trim();
      final desc = _descController.text.trim();

      if (title.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            content: const Text('Judul wajib diisi'),
          ),
        );
        return;
      }

      final task = Task(
          id: widget.task.id,
          userId: widget.user.id!,
          title: title,
          description: desc,
          dueDate: _selectedDate.toIso8601String(),
          completedDate: widget.task.completedDate,
          category: widget.task.category,
          isCompleted: widget.task.isCompleted);

      final result = await _taskService.updateTask(
        task,
      );

      if (!mounted) return;

      if (result.isSuccess) {
        await NotificationService().cancelNotification(
          task.id!,
        );

        await NotificationService().scheduleTaskReminder(
          id: result.data!,
          title: task.title,
          dueDate: DateTime.parse(task.dueDate),
        );

        Navigator.pop(
          context,
          true,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                10,
              ),
            ),
            content: const Text(
              'Gagal memperbarui tugas',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Edit Tugas',
          style: GoogleFonts.inter(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border(
                    bottom: BorderSide(
                      color: widget.task.category == 'Penting'
                          ? AppColors.danger
                          : AppColors.secondary,
                      width: 3,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: widget.task.category == 'Penting'
                              ? AppColors.dangerLight
                              : AppColors.secondaryLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Icon(
                          widget.task.category == 'Penting'
                              ? Icons.priority_high_rounded
                              : Icons.low_priority_rounded,
                          size: 20,
                          color: widget.task.category == 'Penting'
                              ? AppColors.danger
                              : AppColors.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.task.category == 'Penting'
                                ? 'Prioritas'
                                : 'Normal',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: widget.task.category == 'Penting'
                                  ? AppColors.danger
                                  : AppColors.secondary,
                            ),
                          ),
                          Text(
                            'Tugas ${widget.task.category}',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Tanggal Jatuh Tempo',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickDate,
                      child: AbsorbPointer(
                        child: CustomTextField(
                          controller: _dateController,
                          readOnly: true,
                          prefixIcon: Icons.calendar_today,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Judul Tugas',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _titleController,
                      hintText: 'Contoh: Submit laporan',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Deskripsi (Opsional)',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _descController,
                      hintText: 'Jelaskan tugas...',
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      text: 'Simpan',
                      onPressed: _updateTask,
                      isLoading: _isLoading,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
