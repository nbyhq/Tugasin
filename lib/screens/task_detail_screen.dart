import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import 'add_edit_task_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  Color getStatusColor() {
    switch (task.status) {
      case 'belum':
        return const Color(0xFFF91880);
      case 'sedang':
        return const Color(0xFFFFD400);
      case 'selesai':
        return const Color(0xFF00BA7C);
      default:
        return const Color(0xFF71767B);
    }
  }

  String getStatusText() {
    switch (task.status) {
      case 'belum':
        return 'Belum Dikerjakan';
      case 'sedang':
        return 'Sedang Dikerjakan';
      case 'selesai':
        return 'Selesai';
      default:
        return 'Unknown';
    }
  }

  void _deleteTask(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16181C),
        title: const Text(
          'Hapus Tugas',
          style: TextStyle(color: Color(0xFFE7E9EA)),
        ),
        content: const Text(
          'Yakin ingin menghapus tugas ini?',
          style: TextStyle(color: Color(0xFF71767B)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF71767B)),
            ),
          ),
          TextButton(
            onPressed: () {
              task.delete();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: Color(0xFFF91880)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOverdue =
        task.deadline.isBefore(DateTime.now()) && task.status != 'selesai';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Tugas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddEditTaskScreen(task: task),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            color: const Color(0xFFF91880),
            onPressed: () => _deleteTask(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF16181C),
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xFF2F3336),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE7E9EA),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: getStatusColor().withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: getStatusColor().withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      getStatusText(),
                      style: TextStyle(
                        color: getStatusColor(),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE7E9EA),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    task.description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: Color(0xFF71767B),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: isOverdue
                                ? const Color(0xFFF91880)
                                : const Color(0xFF1DA1F2),
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Deadline',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF71767B),
                                  ),
                                ),
                                Text(
                                  DateFormat('EEEE, dd MMMM yyyy')
                                      .format(task.deadline),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isOverdue
                                        ? const Color(0xFFF91880)
                                        : const Color(0xFFE7E9EA),
                                  ),
                                ),
                                Text(
                                  DateFormat('HH:mm').format(task.deadline),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isOverdue
                                        ? const Color(0xFFF91880)
                                        : const Color(0xFF71767B),
                                  ),
                                ),
                                if (isOverdue)
                                  Container(
                                    margin: const EdgeInsets.only(top: 8),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF91880)
                                          .withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'TERLAMBAT!',
                                      style: TextStyle(
                                        color: Color(0xFFF91880),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Anggota Kelompok',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFE7E9EA),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: task.members.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF1DA1F2),
                            child: Text(
                              task.members[index][0].toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Text(
                            task.members[index],
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFFE7E9EA),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    color: const Color(0xFF16181C),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Color(0xFF71767B),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Dibuat pada',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF71767B),
                                  ),
                                ),
                                Text(
                                  DateFormat('dd MMM yyyy, HH:mm')
                                      .format(task.createdAt),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFFE7E9EA),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
