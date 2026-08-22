import 'package:flutter/material.dart';
import '../../../../core/design_system/components/forms/forms.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../../core/design_system/tokens/app_spacing.dart';
import '../../../../core/design_system/tokens/app_typography.dart';
import '../data/component_snippets.dart';
import '../widgets/component_preview_card.dart';

/// Layer 3 Showcase: Inputs & Forms controls (10 components).
class InputsSection extends StatefulWidget {
  const InputsSection({super.key});

  @override
  State<InputsSection> createState() => _InputsSectionState();
}

class _InputsSectionState extends State<InputsSection> {
  final _textCtrl = TextEditingController(text: 'John Doe');
  final _passwordCtrl = TextEditingController(text: 'SecretPass123!');
  final _textAreaCtrl = TextEditingController(text: 'Multi-line notes and annotations for repository pattern architecture.');
  final _searchCtrl = TextEditingController(text: 'Cache telemetry');

  bool _checkboxVal = true;
  String _radioVal = 'cache_l1';
  bool _switchVal = true;
  String? _dropdownVal = 'sqlite';
  double _sliderVal = 65.0;
  DateTime? _selectedDate = DateTime(2026, 8, 22);
  bool _hasError = false;
  bool _disabled = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    _passwordCtrl.dispose();
    _textAreaCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Layer 3: Inputs & Forms',
                style: AppTypography.titleLarge.copyWith(
                  color: theme.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '10 form controls, text fields, secure password inputs, multiline areas, switches, checkboxes, radios, dropdowns, sliders, date pickers, and search bars.',
                style: AppTypography.bodyMedium.copyWith(color: theme.subtleText),
              ),
            ],
          ),
        ),

        // Controls bar for Error / Disabled simulation
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.md,
            children: [
              ChoiceChip(
                key: const Key('btn_inputs_error_toggle'),
                label: const Text('Simulate Validation Error'),
                selected: _hasError,
                onSelected: (val) => setState(() => _hasError = val),
              ),
              ChoiceChip(
                key: const Key('btn_inputs_disabled_toggle'),
                label: const Text('Simulate Disabled State'),
                selected: _disabled,
                onSelected: (val) => setState(() => _disabled = val),
              ),
            ],
          ),
        ),

        // 1. AppTextField
        ComponentPreviewCard(
          title: 'AppTextField',
          badgeText: 'Text Input',
          description: 'Themed text field with label, hint, prefix/suffix icons, helper text, and validation error border.',
          codeSnippet: ComponentSnippets.appTextField,
          child: AppTextField(
            controller: _textCtrl,
            label: 'Full Name',
            hint: 'Enter your full name',
            prefixIcon: const Icon(Icons.person_outline),
            helperText: 'Required for author attribution',
            errorText: _hasError ? 'Name must be at least 3 characters' : null,
            enabled: !_disabled,
            onChanged: (val) {},
          ),
        ),

        // 2. AppPasswordField
        ComponentPreviewCard(
          title: 'AppPasswordField',
          badgeText: 'Secure Input',
          description: 'Password input field with built-in show/hide eye toggle button and obscure text state.',
          codeSnippet: ComponentSnippets.appPasswordField,
          child: AppPasswordField(
            controller: _passwordCtrl,
            label: 'Account Password',
            hint: 'Enter strong password',
            errorText: _hasError ? 'Password must contain at least 8 characters' : null,
            enabled: !_disabled,
            onChanged: (val) {},
          ),
        ),

        // 3. AppTextArea
        ComponentPreviewCard(
          title: 'AppTextArea',
          badgeText: 'Multiline Input',
          description: 'Expanding multiline text area supporting character limit counter and min/max line bounds.',
          codeSnippet: ComponentSnippets.appTextArea,
          child: AppTextArea(
            controller: _textAreaCtrl,
            label: 'Post Description',
            hint: 'Enter long-form article content...',
            maxLines: 4,
            minLines: 2,
            maxLength: 300,
            errorText: _hasError ? 'Description exceeds maximum allowed size' : null,
            enabled: !_disabled,
            onChanged: (val) {},
          ),
        ),

        // 4. AppCheckbox
        ComponentPreviewCard(
          title: 'AppCheckbox',
          badgeText: 'Checkbox Toggle',
          description: 'Semantic checkbox row with title label, descriptive subtitle, and accessible tap hit area.',
          codeSnippet: ComponentSnippets.appCheckbox,
          child: AppCheckbox(
            label: 'Enable Local SQLite Persistence (L2 Cache)',
            description: 'Persist fetched posts across app restarts for offline availability.',
            value: _checkboxVal,
            enabled: !_disabled,
            onChanged: (val) => setState(() => _checkboxVal = val ?? false),
          ),
        ),

        // 5. AppRadioGroup
        ComponentPreviewCard(
          title: 'AppRadioGroup',
          badgeText: 'Radio Options',
          description: 'Single-select radio group supporting vertical/horizontal layout and detailed item descriptions.',
          codeSnippet: ComponentSnippets.appRadioGroup,
          child: AppRadioGroup<String>(
            label: 'Select Primary Cache Tier Strategy:',
            groupValue: _radioVal,
            enabled: !_disabled,
            onChanged: (val) {
              if (val != null) setState(() => _radioVal = val);
            },
            options: const [
              AppRadioOption(
                value: 'cache_l1',
                label: 'L1 In-Memory RAM Cache',
                description: 'Fastest 30-second TTL in-memory transient cache.',
              ),
              AppRadioOption(
                value: 'cache_l2',
                label: 'L2 Local Disk Database',
                description: 'Durable offline SQLite storage.',
              ),
              AppRadioOption(
                value: 'cache_l3',
                label: 'L3 Remote Cloud Endpoint',
                description: 'Direct REST API synchronization with Dio.',
              ),
            ],
          ),
        ),

        // 6. AppSwitch
        ComponentPreviewCard(
          title: 'AppSwitch',
          badgeText: 'Toggle Switch',
          description: 'Adaptive boolean toggle switch with primary label and status description.',
          codeSnippet: ComponentSnippets.appSwitch,
          child: AppSwitch(
            label: 'Automatic Background Sync',
            description: 'Periodically refresh stale cache entries when network connection is restored.',
            value: _switchVal,
            enabled: !_disabled,
            onChanged: (val) => setState(() => _switchVal = val),
          ),
        ),

        // 7. AppDropdownSelect
        ComponentPreviewCard(
          title: 'AppDropdownSelect',
          badgeText: 'Dropdown Picker',
          description: 'Themed dropdown picker with item icons, floating label, and custom option builders.',
          codeSnippet: ComponentSnippets.appDropdownSelect,
          child: AppDropdownSelect<String>(
            label: 'Data Storage Backend',
            hint: 'Choose storage driver',
            value: _dropdownVal,
            enabled: !_disabled,
            errorText: _hasError ? 'Storage driver not supported in current environment' : null,
            onChanged: (val) => setState(() => _dropdownVal = val),
            items: const [
              AppDropdownItem(
                value: 'sqlite',
                label: 'SQLite Database',
                icon: Icon(Icons.storage_rounded),
              ),
              AppDropdownItem(
                value: 'hive',
                label: 'Hive Box Key-Value',
                icon: Icon(Icons.inventory_2_outlined),
              ),
              AppDropdownItem(
                value: 'memory',
                label: 'Transient RAM Buffer',
                icon: Icon(Icons.memory_rounded),
              ),
            ],
          ),
        ),

        // 8. AppSlider
        ComponentPreviewCard(
          title: 'AppSlider',
          badgeText: 'Value Slider',
          description: 'Continuous or stepped value slider with min/max labels, division ticks, and live readout badge.',
          codeSnippet: ComponentSnippets.appSlider,
          child: AppSlider(
            label: 'Cache Memory Limit (MB)',
            value: _sliderVal,
            min: 0,
            max: 200,
            divisions: 20,
            showValue: true,
            enabled: !_disabled,
            onChanged: (val) => setState(() => _sliderVal = val),
          ),
        ),

        // 9. AppDatePickerField
        ComponentPreviewCard(
          title: 'AppDatePickerField',
          badgeText: 'Date Picker',
          description: 'Read-only text field triggering Flutter showDatePicker with formatted ISO date string representation.',
          codeSnippet: ComponentSnippets.appDatePickerField,
          child: AppDatePickerField(
            label: 'Filter Posts By Date',
            hint: 'Select target date',
            selectedDate: _selectedDate,
            enabled: !_disabled,
            errorText: _hasError ? 'Selected date is in the past' : null,
            onDateSelected: (date) => setState(() => _selectedDate = date),
          ),
        ),

        // 10. AppSearchInput
        ComponentPreviewCard(
          title: 'AppSearchInput',
          badgeText: 'Search Bar',
          description: 'Search field with search icon prefix and dynamic clear button suffix when text is entered.',
          codeSnippet: ComponentSnippets.appSearchInput,
          child: AppSearchInput(
            controller: _searchCtrl,
            hint: 'Search repository entities by title or tag...',
            enabled: !_disabled,
            onChanged: (val) {},
            onSearch: (val) {},
          ),
        ),
      ],
    );
  }
}
