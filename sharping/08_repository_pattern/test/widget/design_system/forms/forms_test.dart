import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repository_pattern/core/design_system/components/forms/forms.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme_extension.dart';

Widget buildWidget(Widget child) => MaterialApp(
      theme: ThemeData.light().copyWith(
        extensions: [AppThemeExtension.light()],
      ),
      home: Scaffold(body: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),),),
    );

void main() {
  group('AppTextField', () {
    testWidgets('renders with default props', (tester) async {
      await tester.pumpWidget(buildWidget(const AppTextField()));
      expect(find.byType(AppTextField), findsOneWidget);
    });

    testWidgets('shows label', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppTextField(label: 'Username'),
      ),);
      expect(find.text('Username'), findsWidgets);
    });

    testWidgets('shows hint', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppTextField(hint: 'Enter text'),
      ),);
      expect(find.text('Enter text'), findsOneWidget);
    });

    testWidgets('shows errorText', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppTextField(errorText: 'Required field'),
      ),);
      expect(find.text('Required field'), findsOneWidget);
    });

    testWidgets('disabled state does not accept input', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppTextField(label: 'Name', enabled: false),
      ),);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enabled, isFalse);
    });

    testWidgets('onChanged fires', (tester) async {
      String? changed;
      await tester.pumpWidget(buildWidget(
        AppTextField(onChanged: (v) => changed = v),
      ),);
      await tester.enterText(find.byType(TextField), 'hello');
      expect(changed, 'hello');
    });
  });

  group('AppPasswordField', () {
    testWidgets('renders with default label', (tester) async {
      await tester.pumpWidget(buildWidget(const AppPasswordField()));
      expect(find.text('Password'), findsWidgets);
    });

    testWidgets('text is obscured by default', (tester) async {
      await tester.pumpWidget(buildWidget(const AppPasswordField()));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.obscureText, isTrue);
    });

    testWidgets('eye toggle shows visibility icon', (tester) async {
      await tester.pumpWidget(buildWidget(const AppPasswordField()));
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      await tester.tap(find.byType(IconButton));
      await tester.pump();
      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('shows error text', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppPasswordField(errorText: 'Too short'),
      ),);
      expect(find.text('Too short'), findsOneWidget);
    });
  });

  group('AppTextArea', () {
    testWidgets('renders multiline field', (tester) async {
      await tester.pumpWidget(buildWidget(const AppTextArea()));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.maxLines, greaterThan(1));
    });

    testWidgets('shows label', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppTextArea(label: 'Notes'),
      ),);
      expect(find.text('Notes'), findsWidgets);
    });

    testWidgets('shows hint', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppTextArea(hint: 'Write something'),
      ),);
      expect(find.text('Write something'), findsOneWidget);
    });
  });

  group('AppCheckbox', () {
    testWidgets('renders label', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppCheckbox(value: false, onChanged: (_) {}, label: 'Accept terms'),
      ),);
      expect(find.text('Accept terms'), findsOneWidget);
    });

    testWidgets('shows description when provided', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppCheckbox(
          value: false,
          onChanged: (_) {},
          label: 'Newsletter',
          description: 'Receive weekly updates',
        ),
      ),);
      expect(find.text('Receive weekly updates'), findsOneWidget);
    });

    testWidgets('onChanged fires when tapped', (tester) async {
      bool? result;
      await tester.pumpWidget(buildWidget(
        AppCheckbox(
          value: false,
          onChanged: (v) => result = v,
          label: 'Agree',
        ),
      ),);
      await tester.tap(find.byType(Checkbox));
      expect(result, isNotNull);
    });

    testWidgets('onChanged fires when tapping label text or row space (opaque hit testing)', (tester) async {
      bool? result;
      await tester.pumpWidget(buildWidget(
        AppCheckbox(
          value: false,
          onChanged: (v) => result = v,
          label: 'Agree to terms and conditions',
        ),
      ),);
      await tester.tap(find.text('Agree to terms and conditions'));
      expect(result, isTrue);
    });

    testWidgets('disabled checkbox does not fire', (tester) async {
      bool called = false;
      await tester.pumpWidget(buildWidget(
        AppCheckbox(
          value: false,
          onChanged: (_) => called = true,
          label: 'Disabled',
          enabled: false,
        ),
      ),);
      await tester.tap(find.byType(GestureDetector).first);
      expect(called, isFalse);
    });
  });

  group('AppRadioGroup', () {
    final options = [
      const AppRadioOption(value: 'a', label: 'Option A'),
      const AppRadioOption(value: 'b', label: 'Option B'),
    ];

    testWidgets('renders all options', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppRadioGroup(
          options: options,
          groupValue: 'a',
          onChanged: (_) {},
        ),
      ),);
      expect(find.text('Option A'), findsOneWidget);
      expect(find.text('Option B'), findsOneWidget);
    });

    testWidgets('shows group label', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppRadioGroup(
          options: options,
          groupValue: null,
          onChanged: (_) {},
          label: 'Choose one',
        ),
      ),);
      expect(find.text('Choose one'), findsOneWidget);
    });

    testWidgets('onChanged fires on tap', (tester) async {
      String? selected;
      await tester.pumpWidget(buildWidget(
        AppRadioGroup(
          options: options,
          groupValue: null,
          onChanged: (v) => selected = v,
        ),
      ),);
      await tester.tap(find.text('Option B'));
      expect(selected, 'b');
    });
  });

  group('AppSwitch', () {
    testWidgets('renders label', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppSwitch(value: false, onChanged: (_) {}, label: 'Dark mode'),
      ),);
      expect(find.text('Dark mode'), findsOneWidget);
    });

    testWidgets('shows description', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppSwitch(
          value: true,
          onChanged: (_) {},
          label: 'Notifications',
          description: 'Enable push notifications',
        ),
      ),);
      expect(find.text('Enable push notifications'), findsOneWidget);
    });

    testWidgets('onChanged fires on tap', (tester) async {
      bool? toggled;
      await tester.pumpWidget(buildWidget(
        AppSwitch(value: false, onChanged: (v) => toggled = v, label: 'Toggle'),
      ),);
      await tester.tap(find.byType(Switch));
      expect(toggled, isTrue);
    });

    testWidgets('onChanged fires when tapping label text or row space (opaque hit testing)', (tester) async {
      bool? toggled;
      await tester.pumpWidget(buildWidget(
        AppSwitch(value: false, onChanged: (v) => toggled = v, label: 'Dark mode option'),
      ),);
      await tester.tap(find.text('Dark mode option'));
      expect(toggled, isTrue);
    });
  });

  group('AppSlider', () {
    testWidgets('renders slider', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppSlider(value: 50.0, onChanged: (_) {}),
      ),);
      expect(find.byType(Slider), findsOneWidget);
    });

    testWidgets('shows label', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppSlider(value: 50.0, onChanged: (_) {}, label: 'Volume'),
      ),);
      expect(find.text('Volume'), findsOneWidget);
    });

    testWidgets('shows value when showValue=true', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppSlider(value: 50.0, onChanged: (_) {}, showValue: true),
      ),);
      expect(find.text('50'), findsOneWidget);
    });

    testWidgets('disabled slider does not fire', (tester) async {
      bool called = false;
      await tester.pumpWidget(buildWidget(
        AppSlider(value: 50.0, onChanged: (_) => called = true, enabled: false),
      ),);
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.onChanged, isNull);
      expect(called, isFalse);
    });
  });

  group('AppDropdownSelect', () {
    final items = [
      const AppDropdownItem(value: 'en', label: 'English'),
      const AppDropdownItem(value: 'km', label: 'Khmer'),
    ];

    testWidgets('renders dropdown', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppDropdownSelect(items: items, value: 'en', onChanged: (_) {}),
      ),);
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    });

    testWidgets('shows label', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppDropdownSelect(items: items, label: 'Language', onChanged: (_) {}),
      ),);
      expect(find.text('Language'), findsWidgets);
    });
  });

  group('AppDatePickerField', () {
    testWidgets('shows calendar icon', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppDatePickerField(onDateSelected: (_) {}),
      ),);
      expect(find.byIcon(Icons.calendar_today_outlined), findsOneWidget);
    });

    testWidgets('shows hint text', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppDatePickerField(onDateSelected: (_) {}, hint: 'Pick a date'),
      ),);
      expect(find.text('Pick a date'), findsOneWidget);
    });

    testWidgets('shows formatted date when selectedDate provided', (tester) async {
      await tester.pumpWidget(buildWidget(
        AppDatePickerField(
          onDateSelected: (_) {},
          selectedDate: DateTime(2024, 6, 15),
        ),
      ),);
      expect(find.text('2024-06-15'), findsOneWidget);
    });
  });

  group('AppSearchInput', () {
    testWidgets('shows search icon', (tester) async {
      await tester.pumpWidget(buildWidget(const AppSearchInput()));
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('shows hint', (tester) async {
      await tester.pumpWidget(buildWidget(
        const AppSearchInput(hint: 'Find anything'),
      ),);
      expect(find.text('Find anything'), findsOneWidget);
    });

    testWidgets('clear button appears when text entered', (tester) async {
      await tester.pumpWidget(buildWidget(const AppSearchInput()));
      expect(find.byIcon(Icons.close), findsNothing);
      await tester.enterText(find.byType(TextField), 'flutter');
      await tester.pump();
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('clear button clears text', (tester) async {
      await tester.pumpWidget(buildWidget(const AppSearchInput()));
      await tester.enterText(find.byType(TextField), 'flutter');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(find.byIcon(Icons.close), findsNothing);
    });
  });
}
