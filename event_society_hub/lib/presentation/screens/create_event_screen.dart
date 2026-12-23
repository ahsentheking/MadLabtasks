
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/sample_data.dart';
import '../../providers/events_provider.dart';

class CreateEventScreen extends ConsumerStatefulWidget {
  final EventSample? event;

  const CreateEventScreen({
    super.key,
    this.event,
  });

  @override
  ConsumerState<CreateEventScreen> createState() =>
      _CreateEventScreenState();
}

class _CreateEventScreenState
    extends ConsumerState<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _capacityController = TextEditingController();

  String selectedCategory = 'Technology';
  DateTime? selectedDate;

  Uint8List? posterBytes;

  bool get isEditing => widget.event != null;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final event = widget.event;

    if (event != null) {
      _titleController.text = event.title;
      _descriptionController.text = event.description;
      _locationController.text = event.location;
      _capacityController.text = event.availableSeats.toString();

      selectedCategory = event.category;
      selectedDate = _parseEventDate(event.date);
      posterBytes = event.posterBytes;
    }
  }

  DateTime? _parseEventDate(String date) {
    try {
      return DateTime.parse(date);
    } catch (_) {
      try {
        final parts = date.split(' ');

        if (parts.length == 3) {
          const months = [
            'January',
            'February',
            'March',
            'April',
            'May',
            'June',
            'July',
            'August',
            'September',
            'October',
            'November',
            'December',
          ];

          final month = months.indexOf(parts[1]) + 1;

          if (month > 0) {
            return DateTime(
              int.parse(parts[2]),
              month,
              int.parse(parts[0]),
            );
          }
        }
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _capacityController.dispose();

    super.dispose();
  }

  Future<void> _pickPoster() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      if (!mounted) return;

      setState(() {
        posterBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not select image: $e'),
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate != null &&
              selectedDate!.isBefore(now)
          ? now
          : selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(2030),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> _saveEvent() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an event date.'),
        ),
      );
      return;
    }

    final capacity = int.tryParse(
      _capacityController.text.trim(),
    );

    if (capacity == null || capacity <= 0) {
      return;
    }

    final oldEvent = widget.event;

    if (isEditing &&
        (oldEvent?.id == null || oldEvent!.id!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This event has no Firestore ID.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      // Get the logged-in Society Admin's society ID.
      final societyId =
          await ref.read(adminSocietyIdProvider.future);

      // Load society details from Firestore.
      final societyDoc = await FirebaseFirestore.instance
          .collection('societies')
          .doc(societyId)
          .get();

      if (!societyDoc.exists) {
        throw Exception('Society information not found.');
      }

      final societyName =
          societyDoc.data()?['name'] as String? ?? 'My Society';

      // Prepare event data.
      final event = EventSample(
        id: oldEvent?.id,
        societyId: oldEvent?.societyId ?? societyId,
        title: _titleController.text.trim(),
        date:
            '${selectedDate!.day} ${_monthName(selectedDate!.month)} ${selectedDate!.year}',
        time: oldEvent?.time ?? 'To be announced',
        society: oldEvent?.society ?? societyName,
        category: selectedCategory,
        location: _locationController.text.trim().isEmpty
            ? 'To be announced'
            : _locationController.text.trim(),
        description: _descriptionController.text.trim(),
        availableSeats: capacity,
        icon: _categoryIcon(selectedCategory),
        posterBytes: posterBytes,
      );

      final repository = ref.read(eventsRepositoryProvider);

      if (isEditing) {
        await repository.update(oldEvent!.id!, event);
      } else {
        await repository.add(event);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Event updated successfully!'
                : 'Event created successfully!',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save event: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Technology':
        return Icons.computer;
      case 'Sports':
        return Icons.sports;
      case 'Education':
        return Icons.school;
      case 'Entertainment':
        return Icons.music_note;
      case 'Arts':
        return Icons.palette;
      default:
        return Icons.event;
    }
  }

  Widget _buildPosterSection(
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Event Poster',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _pickPoster,
          child: Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.outlineVariant,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: posterBytes != null
                ? Image.memory(
                    posterBytes!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Text('Unable to display poster'),
                      );
                    },
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 42,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tap to select event poster',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose an image from your gallery',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
          ),
        ),
        if (posterBytes != null) ...[
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  posterBytes = null;
                });
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove Poster'),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Event' : 'Create New Event',
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    isEditing
                        ? 'Update Event Information'
                        : 'Event Information',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fill in the details below to ${isEditing ? 'update' : 'create'} your event.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Event poster
                  _buildPosterSection(theme, colors),

                  const SizedBox(height: 16),

                  // Event title
                  TextFormField(
                    controller: _titleController,
                    textCapitalization:
                        TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Event Title',
                      hintText: 'Enter event name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.event),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter event title';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    textCapitalization:
                        TextCapitalization.sentences,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Event Description',
                      hintText: 'Describe your event',
                      border: OutlineInputBorder(),
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter event description';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Category
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Event Category',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: [
                      'Technology',
                      'Sports',
                      'Education',
                      'Entertainment',
                      'Arts',
                    ].map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedCategory = value;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 16),

                  // Date selection
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      selectedDate == null
                          ? 'Select Event Date'
                          : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(
                        double.infinity,
                        48,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Location
                  TextFormField(
                    controller: _locationController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Event Location',
                      hintText: 'Enter venue',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Capacity
                  TextFormField(
                    controller: _capacityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Maximum Participants',
                      hintText: 'Enter participant limit',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.people_outline),
                    ),
                    validator: (value) {
                      final capacity = int.tryParse(
                        value?.trim() ?? '',
                      );

                      if (capacity == null || capacity <= 0) {
                        return 'Enter a valid number greater than zero';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isSaving ? null : _saveEvent,
                      icon: isSaving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              isEditing ? Icons.save : Icons.add,
                            ),
                      label: Text(
                        isSaving
                            ? 'Saving...'
                            : isEditing
                                ? 'Update Event'
                                : 'Create Event',
                      ),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(
                          double.infinity,
                          50,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
