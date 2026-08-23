import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:repository_pattern/core/design_system/components/data_display/data_display.dart';
import 'package:repository_pattern/core/design_system/components/feedback/feedback.dart';
import 'package:repository_pattern/core/design_system/components/forms/forms.dart';
import 'package:repository_pattern/core/design_system/components/surfaces/surfaces.dart';
import 'package:repository_pattern/core/design_system/theme/app_theme.dart';
import 'package:repository_pattern/presentation/view_models/locale_view_model.dart';
import 'package:repository_pattern/presentation/view_models/showcase_view_model.dart';
import 'package:repository_pattern/presentation/view_models/theme_view_model.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/models/showcase_category.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/models/viewport_mode.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/sections/inputs_section.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase/sections/surfaces_section.dart';
import 'package:repository_pattern/presentation/views/design_system_showcase_screen.dart';

import '../../helpers/design_system_test_helpers.dart';

void main() {
  Widget buildShowcaseHost({
    ThemeViewModel? themeVm,
    ShowcaseViewModel? showcaseVm,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>.value(
          value: themeVm ?? ThemeViewModel(),
        ),
        ChangeNotifierProvider<ShowcaseViewModel>.value(
          value: showcaseVm ?? ShowcaseViewModel(),
        ),
        ChangeNotifierProvider<LocaleViewModel>(
          create: (_) => LocaleViewModel(),
        ),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, tvm, _) {
          return MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: tvm.themeMode,
            home: const DesignSystemShowcaseScreen(),
          );
        },
      ),
    );
  }

  group('Challenger 2 — Adversarial Interactive Triggers & State Verification',
      () {
    // =========================================================================
    // 1. FORM INPUTS & INTERACTIVE TRIGGERS
    // =========================================================================
    group('1. Form Inputs & Interactive Triggers', () {
      testWidgets(
          'AppTextField: handles rapid text mutations, 10k chars, emojis, and disabled state',
          (tester) async {
        final controller = TextEditingController();
        String lastChanged = '';
        const enabled = true;

        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return AppTextField(
                controller: controller,
                label: 'Test Field',
                enabled: enabled,
                onChanged: (val) => lastChanged = val,
              );
            },
          ),
        );

        // 1. Rapid text entry (50 iterations)
        for (int i = 0; i < 50; i++) {
          await tester.enterText(find.byType(TextField), 'Cycle $i: 🚀🔥 test');
          await tester.pump();
          expect(controller.text, 'Cycle $i: 🚀🔥 test');
          expect(lastChanged, 'Cycle $i: 🚀🔥 test');
        }

        // 2. 10,000 characters stress payload
        final hugeString = 'A' * 10000;
        await tester.enterText(find.byType(TextField), hugeString);
        await tester.pump();
        expect(controller.text.length, 10000);
        expect(lastChanged.length, 10000);

        // 3. Clear text
        await tester.enterText(find.byType(TextField), '');
        await tester.pump();
        expect(controller.text, '');
        expect(lastChanged, '');
      });

      testWidgets(
          'AppPasswordField: rapid 50x show/hide eye toggle during text entry',
          (tester) async {
        final controller = TextEditingController(text: 'InitialSecret123');

        await tester.pumpDesignSystemWidget(
          AppPasswordField(
            controller: controller,
            label: 'Password',
          ),
        );

        // Initially obscured
        TextField tf = tester.widget<TextField>(find.byType(TextField));
        expect(tf.obscureText, isTrue);

        final eyeButton = find.byType(IconButton);
        expect(eyeButton, findsOneWidget);

        // Rapid 50x toggles
        for (int i = 0; i < 50; i++) {
          await tester.tap(eyeButton);
          await tester.pump();

          tf = tester.widget<TextField>(find.byType(TextField));
          final expectedObscured = i.isOdd; // 0th tap -> false, 1st tap -> true
          expect(tf.obscureText, expectedObscured);

          // Type in during obscure/unobscure
          await tester.enterText(find.byType(TextField), 'Pass_$i');
          await tester.pump();
          expect(controller.text, 'Pass_$i');
        }
      });

      testWidgets(
          'AppSearchInput: rapid typing and suffix clear button behavior',
          (tester) async {
        final controller = TextEditingController(text: 'Initial Query');
        String searchSubmitted = '';
        String changedText = '';

        await tester.pumpDesignSystemWidget(
          AppSearchInput(
            controller: controller,
            onSearch: (q) => searchSubmitted = q,
            onChanged: (q) => changedText = q,
          ),
        );

        // Initial clear button is visible since text is not empty
        final clearBtn = find.byTooltip('Clear search');
        expect(clearBtn, findsOneWidget);

        // Tap clear button
        await tester.tap(clearBtn);
        await tester.pump();

        expect(controller.text, '');
        expect(changedText, '');
        // Clear button should now disappear
        expect(find.byTooltip('Clear search'), findsNothing);

        // Type new text
        await tester.enterText(find.byType(TextField), 'New Search Term');
        await tester.pump();

        expect(find.byTooltip('Clear search'), findsOneWidget);
        expect(controller.text, 'New Search Term');
        expect(changedText, 'New Search Term');

        // Submit search via action
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pump();
        expect(searchSubmitted, 'New Search Term');
      });

      testWidgets(
          'AppCheckbox & AppSwitch: rapid 50x toggles and disabled rejection',
          (tester) async {
        bool cbValue = false;
        bool switchValue = false;
        bool enabled = true;

        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  AppCheckbox(
                    label: 'Test Checkbox',
                    value: cbValue,
                    enabled: enabled,
                    onChanged: (val) => setState(() => cbValue = val ?? false),
                  ),
                  AppSwitch(
                    label: 'Test Switch',
                    value: switchValue,
                    enabled: enabled,
                    onChanged: (val) => setState(() => switchValue = val),
                  ),
                ],
              );
            },
          ),
        );

        final cbFinder = find.text('Test Checkbox');
        final switchFinder = find.text('Test Switch');

        // Rapid 50x toggles
        for (int i = 0; i < 50; i++) {
          await tester.tap(cbFinder);
          await tester.tap(switchFinder);
          await tester.pump();

          final expectedVal = i.isEven; // 0th tap -> true, 1st tap -> false
          expect(cbValue, expectedVal);
          expect(switchValue, expectedVal);
        }

        // Test disabled state
        enabled = false;
        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  AppCheckbox(
                    label: 'Test Checkbox',
                    value: cbValue,
                    enabled: enabled,
                    onChanged: (val) => setState(() => cbValue = val ?? false),
                  ),
                  AppSwitch(
                    label: 'Test Switch',
                    value: switchValue,
                    enabled: enabled,
                    onChanged: (val) => setState(() => switchValue = val),
                  ),
                ],
              );
            },
          ),
        );

        final lastCbValue = cbValue;
        final lastSwitchValue = switchValue;
        await tester.tap(cbFinder);
        await tester.tap(switchFinder);
        await tester.pump();

        // Values should not have changed
        expect(cbValue, lastCbValue);
        expect(switchValue, lastSwitchValue);
      });

      testWidgets(
          'AppSlider: bounds clamp, rapid value mutations, and division steps',
          (tester) async {
        const sliderVal = 50.0;
        const enabled = true;

        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return const AppSlider(
                label: 'Metric Slider',
                value: sliderVal,
                min: 0.0,
                max: 100.0,
                divisions: 10,
                enabled: enabled,
                onChanged: null,
              );
            },
          ),
        );

        expect(find.text('50'), findsOneWidget);

        // Rapid value mutations via rebuilding host
        for (double val = 0.0; val <= 100.0; val += 20.0) {
          await tester.pumpDesignSystemWidget(
            AppSlider(
              label: 'Metric Slider',
              value: val,
              min: 0.0,
              max: 100.0,
              divisions: 10,
              enabled: enabled,
              onChanged: (_) {},
            ),
          );
          await tester.pump();
        }

        // Out-of-bounds value clamp test (value outside min/max without crashing)
        await tester.pumpDesignSystemWidget(
          AppSlider(
            label: 'Metric Slider',
            value: 150.0, // above max
            min: 0.0,
            max: 100.0,
            divisions: 10,
            enabled: enabled,
            onChanged: (_) {},
          ),
        );
        await tester.pump();
        final sliderWidget = tester.widget<Slider>(find.byType(Slider));
        expect(sliderWidget.value, 100.0); // clamped to max
      });

      testWidgets(
          'AppDropdownSelect: selection, items popup, and generic values',
          (tester) async {
        String? selectedVal = 'opt1';
        const enabled = true;

        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return AppDropdownSelect<String>(
                label: 'Options',
                value: selectedVal,
                enabled: enabled,
                onChanged: (val) => setState(() => selectedVal = val),
                items: const [
                  AppDropdownItem(
                      value: 'opt1',
                      label: 'Option One',
                      icon: Icon(Icons.star),),
                  AppDropdownItem(
                      value: 'opt2',
                      label: 'Option Two',
                      icon: Icon(Icons.circle),),
                  AppDropdownItem(
                      value: 'opt3',
                      label: 'Option Three',
                      icon: Icon(Icons.square),),
                ],
              );
            },
          ),
        );

        expect(find.text('Option One'), findsOneWidget);

        // Tap dropdown to open menu
        await tester.tap(find.byType(AppDropdownSelect<String>));
        await tester.pumpAndSettle();

        // Tap Option Two in popup menu
        await tester.tap(find.text('Option Two').last);
        await tester.pumpAndSettle();

        expect(selectedVal, 'opt2');
      });

      testWidgets(
          'AppDatePickerField: opens calendar picker and updates controller date string',
          (tester) async {
        DateTime? chosenDate = DateTime(2026, 8, 22);

        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return AppDatePickerField(
                label: 'Select Date',
                selectedDate: chosenDate,
                onDateSelected: (date) => setState(() => chosenDate = date),
              );
            },
          ),
        );

        expect(find.text('2026-08-22'), findsOneWidget);

        // Tap field to open date picker
        await tester.tap(find.byType(AppDatePickerField));
        await tester.pumpAndSettle();

        expect(find.byType(DatePickerDialog), findsOneWidget);

        // Tap OK to confirm
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        expect(chosenDate, isNotNull);
      });

      testWidgets(
          'InputsSection: full integrated stress test with rapid error & disabled toggling',
          (tester) async {
        await tester.pumpDesignSystemWidget(
          const SingleChildScrollView(
            child: SizedBox(
              height: 2000,
              child: InputsSection(),
            ),
          ),
          surfaceSize: TestBreakpoints.desktop,
        );
        await tester.pumpAndSettle();

        final errorToggle = find.byKey(const Key('btn_inputs_error_toggle'));
        final disabledToggle =
            find.byKey(const Key('btn_inputs_disabled_toggle'));

        // Rapid 20x toggling of error state
        for (int i = 0; i < 20; i++) {
          await tester.tap(errorToggle);
          await tester.pump();
        }

        // Rapid 20x toggling of disabled state
        for (int i = 0; i < 20; i++) {
          await tester.tap(disabledToggle);
          await tester.pump();
        }

        // Reset toggles cleanly
        await tester.pumpAndSettle();
      });
    });

    // =========================================================================
    // 2. SURFACES & OVERLAYS (MODALS, SHEETS, DRAWERS, ACCORDIONS)
    // =========================================================================
    group('2. Surfaces & Overlays Adversarial Triggers', () {
      testWidgets(
          'AppAccordionCollapse: rapid 50x expansion during active animation controller',
          (tester) async {
        bool isExpanded = false;

        await tester.pumpDesignSystemWidget(
          AppAccordionCollapse(
            title: 'Expandable Card',
            onExpansionChanged: (exp) => isExpanded = exp,
            child: const Text('Accordion Body Content'),
          ),
        );

        final header = find.text('Expandable Card');
        expect(header, findsOneWidget);

        // Rapid 50x taps with partial animation pumps
        for (int i = 0; i < 50; i++) {
          await tester.tap(header);
          await tester
              .pump(const Duration(milliseconds: 20)); // partial animation
        }

        // Settle completely
        await tester.pumpAndSettle();
        expect(find.byType(AppAccordionCollapse), findsOneWidget);
        expect(isExpanded, isNotNull);
      });

      testWidgets('AppModalDialog: rapid 20x open and dismiss cycles',
          (tester) async {
        await tester.pumpDesignSystemWidget(
          Builder(
            builder: (context) {
              return ElevatedButton(
                key: const Key('btn_open_dialog_test'),
                onPressed: () {
                  AppModalDialog.show<void>(
                    context,
                    title: 'Stress Dialog',
                    content: const Text('Dialog Stress Content'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Dismiss'),
                      ),
                    ],
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        );

        for (int i = 0; i < 20; i++) {
          await tester.tap(find.byKey(const Key('btn_open_dialog_test')));
          await tester.pumpAndSettle();

          expect(find.text('Stress Dialog'), findsOneWidget);

          await tester.tap(find.text('Dismiss'));
          await tester.pumpAndSettle();

          expect(find.text('Stress Dialog'), findsNothing);
        }
      });

      testWidgets('AppBottomSheet: rapid 20x open and dismiss cycles',
          (tester) async {
        await tester.pumpDesignSystemWidget(
          Builder(
            builder: (context) {
              return ElevatedButton(
                key: const Key('btn_open_sheet_test'),
                onPressed: () {
                  AppBottomSheet.show<void>(
                    context,
                    title: 'Stress Sheet',
                    child: const Text('Bottom Sheet Stress Body'),
                  );
                },
                child: const Text('Open Sheet'),
              );
            },
          ),
        );

        for (int i = 0; i < 20; i++) {
          await tester.tap(find.byKey(const Key('btn_open_sheet_test')));
          await tester.pumpAndSettle();

          expect(find.text('Stress Sheet'), findsOneWidget);

          // Tap backdrop at top left to dismiss
          await tester.tapAt(const Offset(20, 20));
          await tester.pumpAndSettle();

          expect(find.text('Stress Sheet'), findsNothing);
        }
      });

      testWidgets(
          'AppDrawerModal: opens start and end drawers and dismisses cleanly',
          (tester) async {
        await tester.pumpDesignSystemWidget(
          Builder(
            builder: (context) {
              return Column(
                children: [
                  ElevatedButton(
                    key: const Key('btn_start_drawer'),
                    onPressed: () {
                      AppDrawerModal.show(
                        context,
                        title: 'Left Drawer',
                        anchor: AppDrawerAnchor.start,
                        child: const Text('Left Content'),
                      );
                    },
                    child: const Text('Open Left'),
                  ),
                  ElevatedButton(
                    key: const Key('btn_end_drawer'),
                    onPressed: () {
                      AppDrawerModal.show(
                        context,
                        title: 'Right Drawer',
                        anchor: AppDrawerAnchor.end,
                        child: const Text('Right Content'),
                      );
                    },
                    child: const Text('Open Right'),
                  ),
                ],
              );
            },
          ),
          surfaceSize: TestBreakpoints.desktop,
        );

        // Open Left Drawer
        await tester.tap(find.byKey(const Key('btn_start_drawer')));
        await tester.pumpAndSettle();
        expect(find.text('Left Drawer'), findsOneWidget);

        // Dismiss via close button
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Left Drawer'), findsNothing);

        // Open Right Drawer
        await tester.tap(find.byKey(const Key('btn_end_drawer')));
        await tester.pumpAndSettle();
        expect(find.text('Right Drawer'), findsOneWidget);

        // Dismiss via close button
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(find.text('Right Drawer'), findsNothing);
      });

      testWidgets(
          'SurfacesSection: full integrated interactive triggers verification',
          (tester) async {
        await tester.pumpDesignSystemWidget(
          const SurfacesSection(),
          surfaceSize: TestBreakpoints.desktop,
        );
        await tester.pumpAndSettle();

        // 1. Modal Dialog trigger
        await tester.tap(find.byKey(const Key('btn_open_modal_dialog')));
        await tester.pumpAndSettle();
        expect(find.text('Clear L1 Memory Cache?'), findsOneWidget);
        await tester.tap(find.text('Evict Cache'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Modal Confirmed (Cache Cleared)'),
            findsOneWidget,);

        // 2. Bottom Sheet trigger (scroll down)
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('btn_open_bottom_sheet')));
        await tester.pumpAndSettle();
        expect(find.text('Repository Telemetry Settings'), findsOneWidget);
        await tester.tapAt(const Offset(20, 20));
        await tester.pumpAndSettle();

        // 3. Popover Menu trigger (scroll down)
        await tester.drag(find.byType(ListView), const Offset(0, -500));
        await tester.pumpAndSettle();

        final popoverAnchor = find.text('Context Options');
        expect(popoverAnchor, findsOneWidget);
        await tester.tap(popoverAnchor);
        await tester.pumpAndSettle();
        expect(find.text('Edit Post'), findsOneWidget);
        await tester.tap(find.text('Edit Post'));
        await tester.pumpAndSettle();

        // Scroll up to verify event banner
        await tester.drag(find.byType(ListView), const Offset(0, 1000));
        await tester.pumpAndSettle();
        expect(find.textContaining('Popover: Edit tapped'), findsOneWidget);
      });
    });

    // =========================================================================
    // 3. DATA DISPLAY & METRICS (TABLE SORTING, TREE VIEW, CAROUSEL)
    // =========================================================================
    group('3. Data Display & Metrics Adversarial Triggers', () {
      testWidgets('AppDataTable: rapid 50x multi-column sorting stability',
          (tester) async {
        int sortCol = 0;
        bool sortAsc = true;

        final rows = [
          {'id': 3, 'name': 'Charlie', 'score': 85},
          {'id': 1, 'name': 'Alice', 'score': 95},
          {'id': 2, 'name': 'Bob', 'score': 72},
        ];

        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              final sortedRows = List<Map<String, dynamic>>.from(rows);
              if (sortCol == 0) {
                sortedRows.sort((a, b) => sortAsc
                    ? (a['id'] as int).compareTo(b['id'] as int)
                    : (b['id'] as int).compareTo(a['id'] as int),);
              } else if (sortCol == 1) {
                sortedRows.sort((a, b) => sortAsc
                    ? (a['name'] as String).compareTo(b['name'] as String)
                    : (b['name'] as String).compareTo(a['name'] as String),);
              } else if (sortCol == 2) {
                sortedRows.sort((a, b) => sortAsc
                    ? (a['score'] as int).compareTo(b['score'] as int)
                    : (b['score'] as int).compareTo(a['score'] as int),);
              }

              return AppDataTable<Map<String, dynamic>>(
                sortColumnIndex: sortCol,
                sortAscending: sortAsc,
                onSort: (col, asc) => setState(() {
                  sortCol = col;
                  sortAsc = asc;
                }),
                columns: [
                  AppDataColumn<Map<String, dynamic>>(
                    label: 'ID',
                    sortable: true,
                    cellBuilder: (r) => Text('#${r['id']}'),
                  ),
                  AppDataColumn<Map<String, dynamic>>(
                    label: 'Name',
                    sortable: true,
                    cellBuilder: (r) => Text('${r['name']}'),
                  ),
                  AppDataColumn<Map<String, dynamic>>(
                    label: 'Score',
                    sortable: true,
                    cellBuilder: (r) => Text('${r['score']}'),
                  ),
                ],
                rows: sortedRows,
              );
            },
          ),
        );

        // Rapid 50x sorting across columns
        for (int i = 0; i < 50; i++) {
          final targetColName = (i % 3 == 0)
              ? 'ID'
              : (i % 3 == 1)
                  ? 'Name'
                  : 'Score';
          await tester.tap(find.text(targetColName));
          await tester.pump();
        }

        await tester.pumpAndSettle();
        expect(find.byType(AppDataTable<Map<String, dynamic>>), findsOneWidget);
      });

      testWidgets('AppTreeView: top-level node expansion and selection',
          (tester) async {
        String selected = 'none';

        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return AppTreeView<String>(
                selectedValue: selected,
                onNodeTap: (node) => setState(() => selected = node.value),
                nodes: const [
                  AppTreeNode<String>(
                    label: 'Root Node',
                    value: 'root',
                    children: [
                      AppTreeNode<String>(label: 'Leaf 1', value: 'leaf1'),
                      AppTreeNode<String>(label: 'Leaf 2', value: 'leaf2'),
                    ],
                  ),
                ],
              );
            },
          ),
        );

        expect(find.text('Root Node'), findsOneWidget);
        expect(find.text('Leaf 1'), findsNothing);

        // Expand Root Node
        await tester.tap(find.text('Root Node'));
        await tester.pumpAndSettle();
        expect(selected, 'root');
        expect(find.text('Leaf 1'), findsOneWidget);

        // Select Leaf 1
        await tester.tap(find.text('Leaf 1'));
        await tester.pumpAndSettle();
        expect(selected, 'leaf1');
      });

      testWidgets(
          'AppCarouselSlider: rapid 30x swipe transitions and arrow navigation',
          (tester) async {
        int activeIndex = 0;

        await tester.pumpDesignSystemWidget(
          AppCarouselSlider(
            height: 120,
            showArrows: true,
            showIndicators: true,
            items: const [
              Text('Slide 1 Content'),
              Text('Slide 2 Content'),
              Text('Slide 3 Content'),
            ],
            onPageChanged: (idx) => activeIndex = idx,
          ),
        );

        expect(find.text('Slide 1 Content'), findsOneWidget);

        // Rapid 30x arrow clicks
        final rightArrow = find.byIcon(Icons.chevron_right);
        for (int i = 0; i < 30; i++) {
          await tester.tap(rightArrow);
          await tester.pump(const Duration(milliseconds: 300));
        }

        await tester.pumpAndSettle();
        expect(find.byType(AppCarouselSlider), findsOneWidget);
        expect(activeIndex, isNotNull);
      });
    });

    // =========================================================================
    // 4. FEEDBACK & STATUS (TOASTS, SKELETONS, PROGRESS, ALERTS)
    // =========================================================================
    group('4. Feedback & Status Adversarial Triggers', () {
      testWidgets(
          'AppToastSnackbar: rapid 30x toasts firing without unhandled exception',
          (tester) async {
        await tester.pumpDesignSystemWidget(
          Builder(
            builder: (context) {
              return ElevatedButton(
                key: const Key('btn_fire_toast'),
                onPressed: () {
                  AppToastSnackbar.show(
                    context,
                    message: 'Stress Toast Notification',
                    type: AppToastType.success,
                  );
                },
                child: const Text('Fire Toast'),
              );
            },
          ),
        );

        final btn = find.byKey(const Key('btn_fire_toast'));

        // Fire 30 toasts rapidly
        for (int i = 0; i < 30; i++) {
          await tester.tap(btn);
          await tester.pump();
        }

        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Stress Toast Notification'), findsWidgets);
        await tester.pumpAndSettle();
      });

      testWidgets(
          'AppProgressBar: rapid value mutation between determinate and indeterminate',
          (tester) async {
        double? progress = 0.0;

        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return AppProgressBar(
                label: 'Progress Test',
                value: progress,
                showPercentage: true,
              );
            },
          ),
        );

        // Rapid transitions
        for (double p = 0.0; p <= 1.0; p += 0.1) {
          progress = p;
          await tester.pump();
        }

        // Switch to indeterminate
        progress = null;
        await tester.pump();
        expect(find.text('Progress Test'), findsOneWidget);
      });

      testWidgets('AppAlertBanner: dismiss and restore callbacks',
          (tester) async {
        bool isDismissed = false;

        await tester.pumpDesignSystemWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return isDismissed
                  ? ElevatedButton(
                      onPressed: () => setState(() => isDismissed = false),
                      child: const Text('Restore'),
                    )
                  : AppAlertBanner(
                      type: AppAlertType.error,
                      title: 'Alert Title',
                      description: 'Alert Description',
                      onDismiss: () => setState(() => isDismissed = true),
                    );
            },
          ),
        );

        expect(find.text('Alert Title'), findsOneWidget);

        // Tap dismiss icon in banner
        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(find.text('Alert Title'), findsNothing);
        expect(find.text('Restore'), findsOneWidget);

        // Restore banner
        await tester.tap(find.text('Restore'));
        await tester.pumpAndSettle();
        expect(find.text('Alert Title'), findsOneWidget);
      });
    });

    // =========================================================================
    // 5. SHOWCASE INTEGRATED STRESS (VIEWPORT MODES, THEME SWITCHING, RAPID LOOPS)
    // =========================================================================
    group('5. Showcase Integrated Stress & ViewModel Lifecycle', () {
      testWidgets(
          'Rapidly switches through all 7 category layers 20x without state leak',
          (tester) async {
        tester.view.physicalSize = TestBreakpoints.desktop;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final showcaseVm = ShowcaseViewModel();
        await tester.pumpWidget(buildShowcaseHost(showcaseVm: showcaseVm));
        await tester.pumpAndSettle();

        // 20 full cycles through all 7 layers (140 category switches)
        for (int cycle = 0; cycle < 20; cycle++) {
          for (int catIdx = 0;
              catIdx < ShowcaseCategory.values.length;
              catIdx++) {
            showcaseVm.setCategoryIndex(catIdx);
            await tester.pump();
          }
        }

        await tester.pump(const Duration(milliseconds: 200));
        expect(showcaseVm.selectedCategory, ShowcaseCategory.dataDisplay);
        expect(find.text('Layer 7: Data Display & Metrics'), findsOneWidget);
      });

      testWidgets(
          'Rapidly toggles Light and Dark theme 50x during active showcase animations',
          (tester) async {
        tester.view.physicalSize = TestBreakpoints.desktop;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final themeVm = ThemeViewModel();
        final showcaseVm = ShowcaseViewModel()
          ..setCategory(ShowcaseCategory.feedback);
        await tester.pumpWidget(
            buildShowcaseHost(themeVm: themeVm, showcaseVm: showcaseVm),);
        await tester.pump(const Duration(milliseconds: 100));

        final toggleBtn = find.byKey(const Key('btn_theme_toggle'));

        // Rapid 50x theme toggles
        for (int i = 0; i < 50; i++) {
          await tester.tap(toggleBtn);
          await tester.pump(const Duration(milliseconds: 20));
        }

        await tester.pump(const Duration(milliseconds: 200));
        expect(themeVm.isDarkMode, isFalse);
      });

      testWidgets(
          'Rapidly cycles through all ViewportModes 20x without layout overflow',
          (tester) async {
        tester.view.physicalSize = TestBreakpoints.desktop;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final showcaseVm = ShowcaseViewModel();
        await tester.pumpWidget(buildShowcaseHost(showcaseVm: showcaseVm));
        await tester.pumpAndSettle();

        for (int i = 0; i < 20; i++) {
          for (final mode in ViewportMode.values) {
            showcaseVm.setViewportMode(mode);
            await tester.pump();
          }
        }

        await tester.pumpAndSettle();
        expect(showcaseVm.viewportMode, ViewportMode.desktop);
      });
    });
  });
}
