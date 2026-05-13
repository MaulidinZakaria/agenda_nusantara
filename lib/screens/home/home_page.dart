// lib/screens/home_page.dart
import 'package:agenda_nusantara/models/user.dart';
import 'package:agenda_nusantara/screens/setting/settings_page.dart';
import 'package:agenda_nusantara/services/task_service.dart';
import 'package:agenda_nusantara/utils/app_colors.dart';
import 'package:agenda_nusantara/widgets/buttons/grid_menu_button.dart';
import 'package:agenda_nusantara/widgets/cards/stat_card.dart';
import 'package:agenda_nusantara/widgets/charts/weekly_task_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../task/add_important_task_page.dart';
import '../task/add_regular_task_page.dart';
import '../task/task_list_page.dart';

class HomePage extends StatefulWidget {
  final User user;
  const HomePage({
    super.key,
    required this.user,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _taskService = TaskService();
  int _completed = 0;
  int _incomplete = 0;
  Map<String, int> _completedByDay = {};
  final today = DateFormat(
    'EEEE, d MMMM yyyy',
    'id_ID',
  ).format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final tasks = await _taskService.getAllTasksByUser(widget.user.id!);
    int completed = 0;
    int incomplete = 0;

    final Map<String, int> completedByDay = {
      'Sen': 0,
      'Sel': 0,
      'Rab': 0,
      'Kam': 0,
      'Jum': 0,
      'Sab': 0,
      'Min': 0,
    };

    for (var task in tasks) {
      if (task.isCompleted == 1) {
        completed++;

        final date = DateTime.parse(
          task.completedDate!,
        );

        final day = DateFormat(
          'EEE',
          'id_ID',
        ).format(date);

        completedByDay.update(
          day,
          (v) => v + 1,
        );
      } else {
        incomplete++;
      }
    }

    setState(() {
      _completed = completed;
      _incomplete = incomplete;

      _completedByDay = completedByDay;
    });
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
        centerTitle: true,
        leading: Icon(Icons.home_rounded, color: AppColors.primary),
        title: Text(
          'Beranda',
          style: GoogleFonts.inter(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadStats,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Halo, ${widget.user.username[0].toUpperCase()}${widget.user.username.substring(1)}! 👋",
                style: GoogleFonts.inter(
                  color: Colors.black,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                today,
                style: GoogleFonts.inter(
                  color: Colors.black54,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 16),
              // Statistics cards
              Row(
                children: [
                  Expanded(
                      child: StatCard(
                    title: 'Tugas Selesai',
                    count: _completed,
                    color: AppColors.secondary,
                  )),
                  const SizedBox(width: 16),
                  Expanded(
                      child: StatCard(
                    title: 'Belum Selesai',
                    count: _incomplete,
                    color: AppColors.danger,
                  )),
                ],
              ),
              const SizedBox(height: 16),
              // Bar chart
              WeeklyTaskChart(completedByDay: _completedByDay),
              const SizedBox(height: 16),
              // Grid menu buttons
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 1.45,
                children: [
                  GridMenuButton(
                    label: 'Tugas Penting',
                    icon: Icons.priority_high_rounded,
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddImportantTaskPage(
                            user: widget.user,
                          ),
                        ),
                      );

                      if (result == true && mounted) {
                        _loadStats();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            content: const Text(
                              'Tugas berhasil dibuat',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  GridMenuButton(
                    label: 'Tugas Biasa',
                    icon: Icons.format_list_bulleted_add,
                    onTap: () async {
                      final result = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AddRegularTaskPage(
                            user: widget.user,
                          ),
                        ),
                      );

                      if (result == true && mounted) {
                        _loadStats();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            content: const Text(
                              'Tugas berhasil dibuat',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  GridMenuButton(
                    label: 'Daftar Tugas',
                    icon: Icons.list,
                    onTap: () async {
                      final result = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TaskListPage(
                            user: widget.user,
                          ),
                        ),
                      );

                      if (result == true && mounted) {
                        _loadStats();
                      }
                    },
                  ),
                  GridMenuButton(
                    label: 'Pengaturan',
                    icon: Icons.settings,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => SettingsPage(
                            user: widget.user,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
