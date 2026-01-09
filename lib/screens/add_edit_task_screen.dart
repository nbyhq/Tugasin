import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

class AddEditTaskScreen extends StatefulWidget {
  final Task? task;

  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _memberController = TextEditingController();

  DateTime _selectedDeadline = DateTime.now().add(const Duration(days: 7));
  String _selectedStatus = 'belum';
  List<String> _members = [];

  @override
  void initState() {
    super.initState();
    if (widget.task != null) {
      _titleController.text = widget.task!.title;
      _descriptionController.text = widget.task!.description;
      _selectedDeadline = widget.task!.deadline;
      _selectedStatus = widget.task!.status;
      _members = List.from(widget.task!.members);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _memberController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF1DA1F2),
              surface: Color(0xFF16181C),
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDeadline),
        builder: (context, child) {
          return Theme(
            data: ThemeData.dark().copyWith(
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFF1DA1F2),
                surface: Color(0xFF16181C),
              ),
            ),
            child: child!,
          );
        },
      );

      if (time != null) {
        setState(() {
          _selectedDeadline = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  void _addMember() {
    if (_memberController.text.trim().isNotEmpty) {
      setState(() {
        _members.add(_memberController.text.trim());
        _memberController.clear();
      });
    }
  }

  void _removeMember(int index) {
    setState(() {
      _members.removeAt(index);
    });
  }

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate()) {
      if (_members.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tambahkan minimal 1 anggota'),
            backgroundColor: Color(0xFFF91880),
          ),
        );
        return;
      }

      final box = Hive.box<Task>('tasks');

      if (widget.task == null) {
        final task = Task(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text,
          description: _descriptionController.text,
          deadline: _selectedDeadline,
          status: _selectedStatus,
          members: _members,
          createdAt: DateTime.now(),
        );
        await box.add(task);
      } else {
        widget.task!.title = _titleController.text;
        widget.task!.description = _descriptionController.text;
        widget.task!.deadline = _selectedDeadline;
        widget.task!.status = _selectedStatus;
        widget.task!.members = _members;
        await widget.task!.save();
      }

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.task == null ? 'Tambah Tugas' : 'Edit Tugas',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _saveTask,
            child: const Text(
              'Simpan',
              style: TextStyle(
                color: Color(0xFF1DA1F2),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              style: const TextStyle(color: Color(0xFFE7E9EA)),
              decoration: const InputDecoration(
                labelText: 'Judul Tugas',
                labelStyle: TextStyle(color: Color(0xFF71767B)),
                prefixIcon: Icon(Icons.title, color: Color(0xFF71767B)),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Judul tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              style: const TextStyle(color: Color(0xFFE7E9EA)),
              decoration: const InputDecoration(
                labelText: 'Deskripsi',
                labelStyle: TextStyle(color: Color(0xFF71767B)),
                prefixIcon: Icon(Icons.description, color: Color(0xFF71767B)),
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Deskripsi tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading:
                    const Icon(Icons.calendar_today, color: Color(0xFF1DA1F2)),
                title: const Text(
                  'Deadline',
                  style: TextStyle(color: Color(0xFF71767B), fontSize: 14),
                ),
                subtitle: Text(
                  DateFormat('dd MMM yyyy, HH:mm').format(_selectedDeadline),
                  style:
                      const TextStyle(color: Color(0xFFE7E9EA), fontSize: 16),
                ),
                trailing: const Icon(Icons.edit, color: Color(0xFF1DA1F2)),
                onTap: _selectDateTime,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              dropdownColor: const Color(0xFF16181C),
              style: const TextStyle(color: Color(0xFFE7E9EA)),
              decoration: const InputDecoration(
                labelText: 'Status',
                labelStyle: TextStyle(color: Color(0xFF71767B)),
                prefixIcon: Icon(Icons.flag, color: Color(0xFF71767B)),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'belum',
                  child: Text('Belum Dikerjakan'),
                ),
                DropdownMenuItem(
                  value: 'sedang',
                  child: Text('Sedang Dikerjakan'),
                ),
                DropdownMenuItem(
                  value: 'selesai',
                  child: Text('Selesai'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value!;
                });
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Anggota Kelompok',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFE7E9EA),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _memberController,
                    style: const TextStyle(color: Color(0xFFE7E9EA)),
                    decoration: const InputDecoration(
                      hintText: 'Nama anggota',
                      hintStyle: TextStyle(color: Color(0xFF71767B)),
                      prefixIcon: Icon(Icons.person, color: Color(0xFF71767B)),
                    ),
                    onSubmitted: (_) => _addMember(),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF1DA1F2),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: _addMember,
                    icon: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_members.isNotEmpty)
              Card(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _members.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF1DA1F2),
                        child: Text(
                          _members[index][0].toUpperCase(),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      title: Text(
                        _members[index],
                        style: const TextStyle(color: Color(0xFFE7E9EA)),
                      ),
                      trailing: IconButton(
                        icon:
                            const Icon(Icons.delete, color: Color(0xFFF91880)),
                        onPressed: () => _removeMember(index),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
