

import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/user.dart';

class TaskFilters extends StatelessWidget {
  final TextEditingController searchController;
  final String? statusFilter;
  final String? priorityFilter;
  final String? assigneeFilter;
  final List<User> users;
  final Function(String) onSearchChanged;
  final Function(String?) onStatusChanged;
  final Function(String?) onPriorityChanged;
  final Function(String?) onAssigneeChanged;

  const TaskFilters({
    Key? key,
    required this.searchController,
    required this.statusFilter,
    required this.priorityFilter,
    required this.assigneeFilter,
    required this.users,
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onPriorityChanged,
    required this.onAssigneeChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: onSearchChanged,
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterDropdown(
                  context: context,
                  label: 'Status',
                  value: statusFilter,
                  items: AppConstants.taskStatuses,
                  itemLabels: AppConstants.statusLabels,
                  onChanged: onStatusChanged,
                ),
                const SizedBox(width: 8),
                _buildFilterDropdown(
                  context: context,
                  label: 'Priority',
                  value: priorityFilter,
                  items: AppConstants.priorities,
                  itemLabels: AppConstants.priorityLabels,
                  onChanged: onPriorityChanged,
                ),
                const SizedBox(width: 8),
                _buildAssigneeFilter(context),
                const SizedBox(width: 8),
                if (statusFilter != null || priorityFilter != null || assigneeFilter != null)
                  ActionChip(
                    label: const Text('Clear filters'),
                    onPressed: () {
                      onStatusChanged(null);
                      onPriorityChanged(null);
                      onAssigneeChanged(null);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown({
    required BuildContext context,
    required String label,
    required String? value,
    required List<String> items,
    required Map<String, String> itemLabels,
    required Function(String?) onChanged,
  }) {
    return DropdownButton<String?>(
      value: value,
      hint: Text(label),
      items: [
        DropdownMenuItem(
          value: null,
          child: Text('All $label'),
        ),
        ...items.map((item) => DropdownMenuItem(
          value: item,
          child: Text(itemLabels[item]!),
        )),
      ],
      onChanged: onChanged,
    );
  }

  Widget _buildAssigneeFilter(BuildContext context) {
    return DropdownButton<String?>(
      value: assigneeFilter,
      hint: const Text('Assignee'),
      items: [
        const DropdownMenuItem(
          value: null,
          child: Text('All Assignees'),
        ),
        ...users.map((user) => DropdownMenuItem(
          value: user.id,
          child: Text(user.name),
        )),
      ],
      onChanged: onAssigneeChanged,
    );
  }
}