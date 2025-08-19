import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/subtask.dart';

class CreateTaskBottomSheet extends StatefulWidget {
  final String projectId;
  final List<User> users;
  final void Function(Task task, List<Subtask> subtasks) onCreate;

  const CreateTaskBottomSheet({
    Key? key,
    required this.projectId,
    required this.users,
    required this.onCreate,
  }) : super(key: key);

  @override
  State<CreateTaskBottomSheet> createState() => _CreateTaskBottomSheetState();
}

class _SubtaskEntry {
  final TextEditingController controller = TextEditingController();
  String? assigneeId;
  String status = 'todo';

  void dispose() {
    controller.dispose();
  }
}

class _CreateTaskBottomSheetState extends State<CreateTaskBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _estimateController = TextEditingController();
  final _labelsController = TextEditingController();

  String _status = 'todo';
  String _priority = 'medium';
  DateTime? _startDate;
  DateTime? _dueDate;
  List<String> _selectedAssignees = [];

  final List<_SubtaskEntry> _subtasks = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _estimateController.dispose();
    _labelsController.dispose();
    for (final s in _subtasks) {
      s.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).canvasColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Create Task',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Please enter a title';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _status,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                              border: OutlineInputBorder(),
                            ),
                            items:
                                AppConstants.taskStatuses
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(
                                          AppConstants.statusLabels[s]!,
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (v) => setState(() => _status = v!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _priority,
                            decoration: const InputDecoration(
                              labelText: 'Priority',
                              border: OutlineInputBorder(),
                            ),
                            items:
                                AppConstants.priorities
                                    .map(
                                      (p) => DropdownMenuItem(
                                        value: p,
                                        child: Text(
                                          AppConstants.priorityLabels[p]!,
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (v) => setState(() => _priority = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, true),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Start Date',
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(Icons.calendar_today),
                              ),
                              child: Text(
                                _startDate != null
                                    ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                                    : 'Select date',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(context, false),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Due Date',
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(Icons.calendar_today),
                              ),
                              child: Text(
                                _dueDate != null
                                    ? '${_dueDate!.day}/${_dueDate!.month}/${_dueDate!.year}'
                                    : 'Select date',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _estimateController,
                      decoration: const InputDecoration(
                        labelText: 'Estimate (hours)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _labelsController,
                      decoration: const InputDecoration(
                        labelText: 'Labels (comma separated)',
                        border: OutlineInputBorder(),
                        hintText: 'bug, feature',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Assignees'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children:
                          widget.users.map((user) {
                            final isSelected = _selectedAssignees.contains(
                              user.id,
                            );
                            return FilterChip(
                              label: Text(user.name),
                              selected: isSelected,
                              onSelected: (sel) {
                                setState(() {
                                  if (sel) {
                                    _selectedAssignees.add(user.id);
                                  } else {
                                    _selectedAssignees.remove(user.id);
                                  }
                                });
                              },
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Subtasks',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextButton.icon(
                          onPressed: _addSubtask,
                          icon: const Icon(Icons.add),
                          label: const Text('Add Subtask'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ..._buildSubtaskFields(),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _createTask,
                          child: const Text('Create Task'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildSubtaskFields() {
    final widgets = <Widget>[];
    for (var i = 0; i < _subtasks.length; i++) {
      final s = _subtasks[i];
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: s.controller,
                  decoration: InputDecoration(
                    labelText: 'Subtask ${i + 1}',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) {
                    // allow empty, will be ignored
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 140,
                child: DropdownButtonFormField<String>(
                  value: s.assigneeId,
                  decoration: const InputDecoration(
                    labelText: 'Assignee',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('None')),
                    ...widget.users
                        .map(
                          (u) => DropdownMenuItem(
                            value: u.id,
                            child: Text(u.name),
                          ),
                        )
                        .toList(),
                  ],
                  onChanged: (v) => setState(() => s.assigneeId = v),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _removeSubtask(i),
              ),
            ],
          ),
        ),
      );
    }
    return widgets;
  }

  void _addSubtask() {
    setState(() {
      _subtasks.add(_SubtaskEntry());
    });
  }

  void _removeSubtask(int index) {
    setState(() {
      _subtasks[index].dispose();
      _subtasks.removeAt(index);
    });
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate)
          _startDate = picked;
        else
          _dueDate = picked;
      });
    }
  }

  void _createTask() {
    if (!_formKey.currentState!.validate()) return;

    final labels =
        _labelsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

    final task = Task(
      id: '',
      projectId: widget.projectId,
      title: _titleController.text,
      description: _descriptionController.text,
      status: _status,
      priority: _priority,
      startDate: _startDate,
      dueDate: _dueDate,
      estimateHours: double.tryParse(_estimateController.text) ?? 0,
      timeSpentHours: 0,
      labels: labels,
      assigneeIds: _selectedAssignees,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final subtasks =
        _subtasks.where((s) => s.controller.text.trim().isNotEmpty).map((s) {
          return Subtask(
            id: '',
            taskId: '',
            title: s.controller.text.trim(),
            status: 'todo',
            assigneeId: s.assigneeId,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
        }).toList();

    widget.onCreate(task, subtasks);
    Navigator.of(context).pop();
  }
}
