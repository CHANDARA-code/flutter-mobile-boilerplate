import 'package:flutter/material.dart';
import '../views/design_system_showcase/models/showcase_category.dart';
import '../views/design_system_showcase/models/viewport_mode.dart';

/// State management controller for Design System Showcase and component playgrounds.
class ShowcaseViewModel extends ChangeNotifier {
  // Navigation & Category Selection
  ShowcaseCategory _selectedCategory = ShowcaseCategory.foundations;
  ViewportMode _viewportMode = ViewportMode.responsive;
  String _searchFilter = '';

  // Form Inputs Playground State
  String _textFieldValue = '';
  String _passwordValue = '';
  String _textAreaValue = '';
  bool _checkboxValue = true;
  String _radioValue = 'standard';
  bool _switchValue = true;
  String? _dropdownValue = 'Flutter';
  double _sliderValue = 45.0;
  DateTime? _selectedDate = DateTime(2026, 8, 22);
  String _searchInputValue = '';
  bool _formHasError = false;

  // Atoms Playground State
  bool _buttonLoading = false;
  bool _buttonDisabled = false;
  final Set<String> _selectedChips = {'Flutter', 'Dart'};
  String _statusDot = 'online';
  bool _pulseActive = true;

  // Navigation Playground State
  int _navigationRailIndex = 0;
  int _bottomNavIndex = 0;
  int _tabIndex = 0;
  int _segmentedIndex = 0;
  int _currentPage = 1;
  final int _totalPages = 10;
  final List<String> _breadcrumbTrail = ['Home', 'Components', 'Navigation'];

  // Feedback Playground State
  double _progressValue = 0.65;
  bool _isProgressIndeterminate = false;
  bool _skeletonLoading = true;
  bool _alertBannerVisible = true;
  String _lastToastMessage = '';
  String _lastActionLog = 'Ready';

  // Surfaces Playground State
  bool _accordionExpanded = false;
  double _cardElevation = 2.0;

  // Data Display Playground State
  int _sortColumnIndex = 0;
  bool _sortAscending = true;
  int _carouselIndex = 0;
  final Set<String> _expandedTreeNodes = {'root', 'components'};
  String _selectedTreeNode = 'app_button.dart';
  int _selectedTableRowIndex = -1;

  // Getters - Navigation
  ShowcaseCategory get selectedCategory => _selectedCategory;
  int get selectedCategoryIndex => _selectedCategory.index;
  ViewportMode get viewportMode => _viewportMode;
  String get searchFilter => _searchFilter;

  // Getters - Form Inputs
  String get textFieldValue => _textFieldValue;
  String get passwordValue => _passwordValue;
  String get textAreaValue => _textAreaValue;
  bool get checkboxValue => _checkboxValue;
  String get radioValue => _radioValue;
  bool get switchValue => _switchValue;
  String? get dropdownValue => _dropdownValue;
  double get sliderValue => _sliderValue;
  DateTime? get selectedDate => _selectedDate;
  String get searchInputValue => _searchInputValue;
  bool get formHasError => _formHasError;

  // Getters - Atoms
  bool get buttonLoading => _buttonLoading;
  bool get buttonDisabled => _buttonDisabled;
  Set<String> get selectedChips => Set.unmodifiable(_selectedChips);
  String get statusDot => _statusDot;
  bool get pulseActive => _pulseActive;

  // Getters - Navigation
  int get navigationRailIndex => _navigationRailIndex;
  int get bottomNavIndex => _bottomNavIndex;
  int get tabIndex => _tabIndex;
  int get segmentedIndex => _segmentedIndex;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  List<String> get breadcrumbTrail => List.unmodifiable(_breadcrumbTrail);

  // Getters - Feedback
  double get progressValue => _progressValue;
  bool get isProgressIndeterminate => _isProgressIndeterminate;
  bool get skeletonLoading => _skeletonLoading;
  bool get alertBannerVisible => _alertBannerVisible;
  String get lastToastMessage => _lastToastMessage;
  String get lastActionLog => _lastActionLog;

  // Getters - Surfaces
  bool get accordionExpanded => _accordionExpanded;
  double get cardElevation => _cardElevation;

  // Getters - Data Display
  int get sortColumnIndex => _sortColumnIndex;
  bool get sortAscending => _sortAscending;
  int get carouselIndex => _carouselIndex;
  Set<String> get expandedTreeNodes => Set.unmodifiable(_expandedTreeNodes);
  String get selectedTreeNode => _selectedTreeNode;
  int get selectedTableRowIndex => _selectedTableRowIndex;

  // Mutators - Category & Viewport
  void setCategory(ShowcaseCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setCategoryIndex(int index) {
    if (index < 0 || index >= ShowcaseCategory.values.length) return;
    setCategory(ShowcaseCategory.values[index]);
  }

  void setViewportMode(ViewportMode mode) {
    if (_viewportMode == mode) return;
    _viewportMode = mode;
    notifyListeners();
  }

  void setSearchFilter(String query) {
    _searchFilter = query;
    notifyListeners();
  }

  // Mutators - Form Inputs
  void setTextFieldValue(String value) {
    _textFieldValue = value;
    notifyListeners();
  }

  void setPasswordValue(String value) {
    _passwordValue = value;
    notifyListeners();
  }

  void setTextAreaValue(String value) {
    _textAreaValue = value;
    notifyListeners();
  }

  void setCheckboxValue(bool? value) {
    _checkboxValue = value ?? false;
    notifyListeners();
  }

  void setRadioValue(String? value) {
    if (value == null) return;
    _radioValue = value;
    notifyListeners();
  }

  void setSwitchValue(bool value) {
    _switchValue = value;
    notifyListeners();
  }

  void setDropdownValue(String? value) {
    _dropdownValue = value;
    notifyListeners();
  }

  void setSliderValue(double value) {
    _sliderValue = value;
    notifyListeners();
  }

  void setSelectedDate(DateTime? date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setSearchInputValue(String value) {
    _searchInputValue = value;
    notifyListeners();
  }

  void toggleFormError() {
    _formHasError = !_formHasError;
    notifyListeners();
  }

  // Mutators - Atoms
  void toggleButtonLoading() {
    _buttonLoading = !_buttonLoading;
    notifyListeners();
  }

  void toggleButtonDisabled() {
    _buttonDisabled = !_buttonDisabled;
    notifyListeners();
  }

  void toggleChipSelection(String chipName, bool selected) {
    if (selected) {
      _selectedChips.add(chipName);
    } else {
      _selectedChips.remove(chipName);
    }
    notifyListeners();
  }

  void deleteChip(String chipName) {
    _selectedChips.remove(chipName);
    _lastActionLog = 'Deleted chip: $chipName';
    notifyListeners();
  }

  void setStatusDot(String status) {
    _statusDot = status;
    notifyListeners();
  }

  void togglePulse() {
    _pulseActive = !_pulseActive;
    notifyListeners();
  }

  // Mutators - Navigation
  void setNavigationRailIndex(int index) {
    _navigationRailIndex = index;
    notifyListeners();
  }

  void setBottomNavIndex(int index) {
    _bottomNavIndex = index;
    notifyListeners();
  }

  void setTabIndex(int index) {
    _tabIndex = index;
    notifyListeners();
  }

  void setSegmentedIndex(int index) {
    _segmentedIndex = index;
    notifyListeners();
  }

  void setCurrentPage(int page) {
    if (page < 1 || page > _totalPages) return;
    _currentPage = page;
    _lastActionLog = 'Page changed to $_currentPage';
    notifyListeners();
  }

  void addBreadcrumb(String item) {
    _breadcrumbTrail.add(item);
    notifyListeners();
  }

  void popBreadcrumbTo(int index) {
    if (index >= 0 && index < _breadcrumbTrail.length) {
      _breadcrumbTrail.removeRange(index + 1, _breadcrumbTrail.length);
      _lastActionLog = 'Navigated to ${_breadcrumbTrail[index]}';
      notifyListeners();
    }
  }

  // Mutators - Feedback
  void setProgressValue(double value) {
    _progressValue = value;
    notifyListeners();
  }

  void toggleProgressIndeterminate() {
    _isProgressIndeterminate = !_isProgressIndeterminate;
    notifyListeners();
  }

  void toggleSkeletonLoading() {
    _skeletonLoading = !_skeletonLoading;
    notifyListeners();
  }

  void setAlertBannerVisible(bool visible) {
    _alertBannerVisible = visible;
    notifyListeners();
  }

  void logToast(String message) {
    _lastToastMessage = message;
    _lastActionLog = 'Toast: $message';
    notifyListeners();
  }

  void logAction(String action) {
    _lastActionLog = action;
    notifyListeners();
  }

  // Mutators - Surfaces
  void setAccordionExpanded(bool expanded) {
    _accordionExpanded = expanded;
    notifyListeners();
  }

  void setCardElevation(double elevation) {
    _cardElevation = elevation;
    notifyListeners();
  }

  // Mutators - Data Display
  void setTableSorting(int columnIndex, bool ascending) {
    _sortColumnIndex = columnIndex;
    _sortAscending = ascending;
    _lastActionLog = 'Sorted column $columnIndex (${ascending ? 'ASC' : 'DESC'})';
    notifyListeners();
  }

  void setCarouselIndex(int index) {
    _carouselIndex = index;
    notifyListeners();
  }

  void toggleTreeNode(String nodeKey) {
    if (_expandedTreeNodes.contains(nodeKey)) {
      _expandedTreeNodes.remove(nodeKey);
    } else {
      _expandedTreeNodes.add(nodeKey);
    }
    notifyListeners();
  }

  void selectTreeNode(String nodeKey) {
    _selectedTreeNode = nodeKey;
    _lastActionLog = 'Selected tree node: $nodeKey';
    notifyListeners();
  }

  void selectTableRow(int index) {
    _selectedTableRowIndex = index;
    _lastActionLog = 'Selected table row #$index';
    notifyListeners();
  }
}
