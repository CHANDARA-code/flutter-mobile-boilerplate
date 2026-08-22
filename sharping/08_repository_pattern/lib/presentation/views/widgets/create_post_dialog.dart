import 'package:flutter/material.dart';
import '../../../core/design_system/components/app_dialog.dart';
import '../../../core/design_system/components/app_text_field.dart';
import '../../../core/design_system/tokens/app_spacing.dart';

/// Modal dialog for creating new posts using Design System components
class CreatePostDialog extends StatefulWidget {
  final Future<bool> Function(String title, String body, String author) onSubmit;

  const CreatePostDialog({super.key, required this.onSubmit});

  static Future<void> show(
    BuildContext context, {
    required Future<bool> Function(String title, String body, String author) onSubmit,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => CreatePostDialog(onSubmit: onSubmit),
    );
  }

  @override
  State<CreatePostDialog> createState() => _CreatePostDialogState();
}

class _CreatePostDialogState extends State<CreatePostDialog> {
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleController.text.trim().isEmpty || _bodyController.text.trim().isEmpty) {
      setState(() => _error = 'Please fill in both title and content.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final success = await widget.onSubmit(
      _titleController.text,
      _bodyController.text,
      _authorController.text,
    );

    if (mounted) {
      if (success) {
        Navigator.pop(context);
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      title: 'Create New Post',
      confirmLabel: 'Publish',
      isConfirmLoading: _isLoading,
      onConfirm: _submit,
      onCancel: () => Navigator.pop(context),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              Container(
                padding: AppSpacing.paddingSm,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            AppTextField(
              controller: _titleController,
              label: 'Title',
              hintText: 'e.g. Scaling Flutter Applications',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _authorController,
              label: 'Author',
              hintText: 'e.g. Jane Doe (or Anonymous)',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _bodyController,
              label: 'Content',
              hintText: 'Write the post content...',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}
