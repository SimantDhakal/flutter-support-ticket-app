// Flutter Support Ticket App
// Portfolio project by Simant Dhakal (December 2026).
// A single-file Flutter UI for tracking support tickets.
// State is managed with setState for simplicity.

import 'package:flutter/material.dart';

void main() {
  runApp(const SupportTicketApp());
}

/// Possible ticket statuses.
enum TicketStatus { open, inProgress, resolved }

/// Human-readable label for a [TicketStatus].
extension TicketStatusLabel on TicketStatus {
  String get label {
    switch (this) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
    }
  }
}

/// Possible ticket priorities.
enum TicketPriority { low, medium, high }

/// Human-readable label for a [TicketPriority].
extension TicketPriorityLabel on TicketPriority {
  String get label {
    switch (this) {
      case TicketPriority.low:
        return 'Low';
      case TicketPriority.medium:
        return 'Medium';
      case TicketPriority.high:
        return 'High';
    }
  }
}

/// A single support ticket.
class Ticket {
  Ticket({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    this.status = TicketStatus.open,
  });

  final int id;
  final String title;
  final String description;
  final TicketPriority priority;
  TicketStatus status;
}

class SupportTicketApp extends StatelessWidget {
  const SupportTicketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Support Tickets',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const TicketListPage(),
    );
  }
}

class TicketListPage extends StatefulWidget {
  const TicketListPage({super.key});

  @override
  State<TicketListPage> createState() => _TicketListPageState();
}

class _TicketListPageState extends State<TicketListPage> {
  // Sample tickets so the list is not empty on first launch.
  final List<Ticket> _tickets = <Ticket>[
    Ticket(
      id: 1,
      title: 'Checkout total not updating after discount',
      description: 'Customer reports the total stays the same after a valid discount code is applied.',
      priority: TicketPriority.high,
      status: TicketStatus.open,
    ),
    Ticket(
      id: 2,
      title: 'Receipt printer not connecting',
      description: 'POS tablet cannot connect to the receipt printer after the last update.',
      priority: TicketPriority.medium,
      status: TicketStatus.inProgress,
    ),
    Ticket(
      id: 3,
      title: 'Password reset email delayed',
      description: 'Reset email arrived after 30 minutes. Confirmed delivery and closed with the user.',
      priority: TicketPriority.low,
      status: TicketStatus.resolved,
    ),
  ];

  // Null means "show all statuses".
  TicketStatus? _filter;

  List<Ticket> get _visibleTickets {
    if (_filter == null) return _tickets;
    return _tickets.where((ticket) => ticket.status == _filter).toList();
  }

  Future<void> _addTicket() async {
    final Ticket? newTicket = await showDialog<Ticket>(
      context: context,
      builder: (context) => AddTicketDialog(nextId: _tickets.length + 1),
    );
    if (newTicket != null) {
      setState(() => _tickets.insert(0, newTicket));
    }
  }

  Color _priorityColor(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.high:
        return Colors.red;
      case TicketPriority.medium:
        return Colors.orange;
      case TicketPriority.low:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Ticket> visible = _visibleTickets;
    return Scaffold(
      appBar: AppBar(title: const Text('Support Tickets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTicket,
        icon: const Icon(Icons.add),
        label: const Text('New ticket'),
      ),
      body: Column(
        children: <Widget>[
          // Filter chips: All, Open, In Progress, Resolved.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: <Widget>[
                ChoiceChip(
                  label: const Text('All'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                const SizedBox(width: 8),
                for (final TicketStatus status in TicketStatus.values) ...<Widget>[
                  ChoiceChip(
                    label: Text(status.label),
                    selected: _filter == status,
                    onSelected: (_) => setState(() => _filter = status),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('No tickets with this status.'))
                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final Ticket ticket = visible[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text('#${ticket.id} ${ticket.title}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const SizedBox(height: 4),
                              Text(ticket.description),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: <Widget>[
                                  Chip(
                                    label: Text('${ticket.priority.label} priority'),
                                    backgroundColor: _priorityColor(ticket.priority).withOpacity(0.15),
                                    side: BorderSide(color: _priorityColor(ticket.priority)),
                                  ),
                                  Chip(label: Text(ticket.status.label)),
                                ],
                              ),
                            ],
                          ),
                          // Change the ticket status from a menu.
                          trailing: PopupMenuButton<TicketStatus>(
                            tooltip: 'Change status',
                            onSelected: (status) => setState(() => ticket.status = status),
                            itemBuilder: (context) => TicketStatus.values
                                .map(
                                  (status) => PopupMenuItem<TicketStatus>(
                                    value: status,
                                    child: Text('Mark ${status.label}'),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Dialog with a validated form for creating a ticket.
class AddTicketDialog extends StatefulWidget {
  const AddTicketDialog({super.key, required this.nextId});

  final int nextId;

  @override
  State<AddTicketDialog> createState() => _AddTicketDialogState();
}

class _AddTicketDialogState extends State<AddTicketDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  TicketPriority _priority = TicketPriority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      Ticket(
        id: widget.nextId,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _priority,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create ticket'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value == null || value.trim().length < 3) {
                    return 'Enter a title (at least 3 characters).';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a short description.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TicketPriority>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: TicketPriority.values
                    .map(
                      (priority) => DropdownMenuItem<TicketPriority>(
                        value: priority,
                        child: Text(priority.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _priority = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Create')),
      ],
    );
  }
}
