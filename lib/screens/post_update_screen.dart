import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../models/course_update.dart';
import '../providers/auth_provider.dart';
import '../providers/clock_provider.dart';
import '../providers/courses_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/post_update_validators.dart';
import '../widgets/async_value_view.dart';
import '../widgets/update_type_tag.dart';

// Screen 5 · Post update. Owner: Elshod.
// A professor posts a typed update to one course.
// Opened from the + button on the Today feed. When the form is valid, it
// closes with Navigator.pop(context, update) and the Today feed saves it.
// Figma: "5. Post update".

class PostUpdateScreen extends ConsumerStatefulWidget {
  const PostUpdateScreen({super.key});

  @override
  ConsumerState<PostUpdateScreen> createState() => _PostUpdateScreenState();
}

class _PostUpdateScreenState extends ConsumerState<PostUpdateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomController = TextEditingController();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  String? _courseId;
  UpdateType _type = UpdateType.roomChange;
  late DateTime _date;
  TimeOfDay _dueTime = const TimeOfDay(hour: 23, minute: 59);

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _date = DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _roomController.dispose();
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  bool get _needsDate => _type != UpdateType.note;

  Future<void> _pickDate() async {
    final today = ref.read(clockProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 180)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime,
    );
    if (picked != null) setState(() => _dueTime = picked);
  }

  void _post() {
    if (!_formKey.currentState!.validate()) return;
    final now = ref.read(clockProvider)();
    final room = _roomController.text.trim().toUpperCase();

    final update = CourseUpdate(
      id: 'u${now.microsecondsSinceEpoch}',
      courseId: _courseId!,
      type: _type,
      message: _messageController.text.trim(),
      postedAt: now,
      affectedDate:
          _type == UpdateType.roomChange || _type == UpdateType.cancellation
          ? _date
          : null,
      newRoom: _type == UpdateType.roomChange ? room : null,
      deadlineTitle: _type == UpdateType.deadline
          ? _titleController.text.trim()
          : null,
      dueAt: _type == UpdateType.deadline
          ? DateTime(
              _date.year,
              _date.month,
              _date.day,
              _dueTime.hour,
              _dueTime.minute,
            )
          : null,
    );
    Navigator.pop(context, update);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final courses = ref.watch(coursesByIdProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('New update'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: AsyncValueView(
          value: courses,
          onRetry: () => ref.invalidate(coursesProvider),
          builder: (byId) {
            final myCourses = [
              for (final id in user?.courseIds ?? const <String>[])
                if (byId[id] != null) byId[id]!,
            ];
            _courseId ??= myCourses.isEmpty ? null : myCourses.first.id;
            return _buildForm(myCourses);
          },
        ),
      ),
    );
  }

  Widget _buildForm(List<Course> myCourses) {
    final today = ref.read(clockProvider)();
    final selected = myCourses.where((c) => c.id == _courseId).firstOrNull;

    // A Column, not a ListView, so every field is built and validated even
    // when it is scrolled off screen.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Label('Course'),
            DropdownButtonFormField<String>(
              key: const Key('courseField'),
              initialValue: _courseId,
              isExpanded: true,
              items: [
                for (final course in myCourses)
                  DropdownMenuItem(
                    value: course.id,
                    child: Text('${course.code} · ${course.title}'),
                  ),
              ],
              onChanged: (id) => setState(() => _courseId = id),
              validator: validateCourse,
            ),
            const _Label('Type'),
            _TypePicker(
              selected: _type,
              onSelected: (type) => setState(() => _type = type),
            ),
            if (_type == UpdateType.roomChange) ...[
              const _Label('New room'),
              TextFormField(
                key: const Key('roomField'),
                controller: _roomController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(hintText: 'UCA205'),
                validator: validateRoom,
              ),
            ],
            if (_type == UpdateType.deadline) ...[
              const _Label('What is due'),
              TextFormField(
                key: const Key('titleField'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Lab 3 submission'),
                validator: validateDeadlineTitle,
              ),
            ],
            if (_needsDate) ...[
              _Label(_type == UpdateType.deadline ? 'Due date' : 'Date'),
              _PickerField(
                key: const Key('dateField'),
                text: formatShortDate(_date),
                icon: Icons.calendar_today_outlined,
                onTap: _pickDate,
                validator: (_) => validateDate(_date, today),
              ),
            ],
            if (_type == UpdateType.deadline) ...[
              const _Label('Due time'),
              _PickerField(
                key: const Key('timeField'),
                text: formatMinuteOfDay(_dueTime.hour * 60 + _dueTime.minute),
                icon: Icons.schedule,
                onTap: _pickTime,
              ),
            ],
            const _Label('Message'),
            TextFormField(
              key: const Key('messageField'),
              controller: _messageController,
              minLines: 3,
              maxLines: 5,
              maxLength: maxMessageLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Same time. Bring your laptops.',
              ),
              validator: validateMessage,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _post,
              child: Text(
                selected == null
                    ? 'Post'
                    : 'Post to ${selected.studentCount} students',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The four update types as chips, two per row, colored like their tags.
class _TypePicker extends StatelessWidget {
  const _TypePicker({required this.selected, required this.onSelected});

  final UpdateType selected;
  final ValueChanged<UpdateType> onSelected;

  static const _labels = {
    UpdateType.roomChange: 'Room change',
    UpdateType.cancellation: 'Cancellation',
    UpdateType.deadline: 'Deadline',
    UpdateType.note: 'Note',
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final chipWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final type in UpdateType.values)
              SizedBox(
                width: chipWidth,
                child: _typeChip(context.colors, type),
              ),
          ],
        );
      },
    );
  }

  Widget _typeChip(AppColors colors, UpdateType type) {
    final (color, background) = updateTypeColors(colors, type);
    final isSelected = type == selected;
    return ChoiceChip(
      label: SizedBox(
        width: double.infinity,
        child: Text(_labels[type]!, textAlign: TextAlign.center),
      ),
      selected: isSelected,
      onSelected: (_) => onSelected(type),
      selectedColor: background,
      side: BorderSide(
        color: isSelected ? color : colors.inputBorder,
        width: 1.5,
      ),
      labelStyle: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: isSelected ? color : colors.textMuted,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 10),
    );
  }
}

/// A field that opens a date or time picker instead of the keyboard.
class _PickerField extends StatelessWidget {
  const _PickerField({
    super.key,
    required this.text,
    required this.icon,
    required this.onTap,
    this.validator,
  });

  final String text;
  final IconData icon;
  final VoidCallback onTap;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      // The key makes the field rebuild with the new text after a pick.
      key: ValueKey(text),
      initialValue: text,
      readOnly: true,
      onTap: onTap,
      validator: validator,
      decoration: InputDecoration(
        suffixIcon: Icon(icon, color: context.colors.textMuted),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: context.colors.textMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
