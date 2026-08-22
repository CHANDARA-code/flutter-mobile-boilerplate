/// Production-ready invocation snippets for all 54 Design System Showcase components across 7 layers.
abstract final class ComponentSnippets {
  // =========================================================================
  // Layer 1: Foundations & Layout (8 components)
  // =========================================================================

  /// Snippet for [AppResponsiveLayout]
  static const String appResponsiveLayout = '''
AppResponsiveLayout(
  mobile: MobileFeedView(),
  tablet: TabletFeedSplitView(),
  desktop: DesktopFeedMasterDetailView(),
)''';

  /// Snippet for [AppGrid]
  static const String appGrid = '''
AppGrid(
  crossAxisCount: 3,
  spacing: AppSpacing.md,
  runSpacing: AppSpacing.md,
  childAspectRatio: 1.5,
  children: const [
    GridTileCard(title: 'Item 1'),
    GridTileCard(title: 'Item 2'),
    GridTileCard(title: 'Item 3'),
  ],
)''';

  /// Snippet for [AppSpacer]
  static const String appSpacer = '''
Column(
  children: const [
    HeaderWidget(),
    AppSpacer.md(), // 12px vertical spacing
    ContentWidget(),
    AppSpacer.lg(), // 16px vertical spacing
    FooterWidget(),
  ],
)''';

  /// Snippet for [AppDivider]
  static const String appDivider = '''
// Horizontal labeled divider
AppDivider.withLabel('OR CONTINUE WITH')

// Vertical divider in Row
Row(
  children: const [
    Text('Left Section'),
    AppDivider.vertical(),
    Text('Right Section'),
  ],
)''';

  /// Snippet for [AppSafeAreaWrapper]
  static const String appSafeAreaWrapper = '''
AppSafeAreaWrapper(
  top: true,
  bottom: true,
  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
  child: ScaffoldContentWidget(),
)''';

  /// Snippet for [AppAspectRatioContainer]
  static const String appAspectRatioContainer = '''
AppAspectRatioContainer(
  aspectRatio: 16 / 9,
  borderRadius: AppRadius.radiusMd,
  child: Image.network('https://example.com/cover.png', fit: BoxFit.cover),
)''';

  /// Snippet for [AppStackBox]
  static const String appStackBox = '''
AppStackBox.glass(
  blurRadius: 10,
  borderRadius: AppRadius.radiusMd,
  children: [
    BackgroundImageWidget(),
    Center(child: Text('Frosted Overlay', style: AppTypography.titleMedium)),
  ],
)''';

  /// Snippet for [AppSection]
  static const String appSection = '''
AppSection.card(
  title: 'Repository Configuration',
  subtitle: 'Manage local caching and multi-tier network synchronization.',
  trailing: OutlinedButton(onPressed: () {}, child: const Text('Configure')),
  child: SectionBodyWidget(),
)''';

  // =========================================================================
  // Layer 2: Atoms & Elements (8 components)
  // =========================================================================

  /// Snippet for [AppButton]
  static const String appButton = '''
AppButton(
  label: 'Submit Post',
  icon: const Icon(Icons.send_rounded, size: 16),
  variant: AppButtonVariant.primary,
  size: AppButtonSize.md,
  isLoading: false,
  onPressed: () => handleSubmit(),
)''';

  /// Snippet for [AppIconButton]
  static const String appIconButton = '''
AppIconButton(
  icon: const Icon(Icons.favorite_rounded),
  variant: AppIconButtonVariant.filled,
  size: AppIconButtonSize.md,
  tooltip: 'Add to Favorites',
  onPressed: () => handleFavoriteToggle(),
)''';

  /// Snippet for [AppText]
  static const String appText = '''
AppText(
  'Enterprise Multi-Tier Architecture',
  variant: AppTextVariant.titleLarge,
  color: AppColors.primary500,
)''';

  /// Snippet for [AppBadge]
  static const String appBadge = '''
AppBadge(
  label: 'L1 RAM Cache',
  variant: AppBadgeVariant.ram,
)''';

  /// Snippet for [AppAvatar]
  static const String appAvatar = '''
AppAvatar(
  initials: 'AC',
  size: AppAvatarSize.md,
  imageUrl: 'https://example.com/avatar.jpg',
  onTap: () => viewUserProfile(),
)''';

  /// Snippet for [AppChip]
  static const String appChip = '''
AppChip(
  label: 'Flutter & Dart',
  variant: AppChipVariant.soft,
  selected: true,
  leadingIcon: const Icon(Icons.check, size: 14),
  onSelected: (selected) => handleChipToggle(selected),
  onDeleted: () => removeTag(),
)''';

  /// Snippet for [AppStatusDot]
  static const String appStatusDot = '''
AppStatusDot(
  status: AppStatus.online,
  showPulse: true,
  size: 10,
)''';

  /// Snippet for [AppIcon]
  static const String appIcon = '''
AppIcon(
  Icons.cloud_done_rounded,
  size: 24,
  color: AppColors.success,
  semanticsLabel: 'Cloud Synced Successfully',
)''';

  // =========================================================================
  // Layer 3: Inputs & Forms (10 components)
  // =========================================================================

  /// Snippet for [AppTextField]
  static const String appTextField = '''
AppTextField(
  controller: nameController,
  label: 'Full Name',
  hint: 'Enter your full name',
  prefixIcon: const Icon(Icons.person_outline),
  helperText: 'Required for author attribution',
  errorText: nameError,
  onChanged: (val) => validateName(val),
)''';

  /// Snippet for [AppPasswordField]
  static const String appPasswordField = '''
AppPasswordField(
  controller: passwordController,
  label: 'Account Password',
  hint: 'Enter secure password',
  errorText: passwordError,
  onChanged: (val) => validatePassword(val),
)''';

  /// Snippet for [AppTextArea]
  static const String appTextArea = '''
AppTextArea(
  controller: bodyController,
  label: 'Post Content',
  hint: 'Write long-form markdown post...',
  minLines: 3,
  maxLines: 6,
  maxLength: 500,
  onChanged: (val) => updateContent(val),
)''';

  /// Snippet for [AppCheckbox]
  static const String appCheckbox = '''
AppCheckbox(
  label: 'Enable Local SQLite Persistence (L2 Cache)',
  description: 'Persist fetched posts across app restarts for offline availability.',
  value: isCacheEnabled,
  onChanged: (val) => toggleCache(val ?? false),
)''';

  /// Snippet for [AppRadioGroup]
  static const String appRadioGroup = '''
AppRadioGroup<String>(
  label: 'Select Primary Cache Tier:',
  groupValue: selectedTier,
  onChanged: (tier) => setCacheTier(tier),
  options: const [
    AppRadioOption(
      value: 'cache_l1',
      label: 'L1 In-Memory RAM Cache',
      description: '30-second TTL transient cache.',
    ),
    AppRadioOption(
      value: 'cache_l2',
      label: 'L2 Local Disk Database',
      description: 'Durable SQLite offline storage.',
    ),
  ],
)''';

  /// Snippet for [AppSwitch]
  static const String appSwitch = '''
AppSwitch(
  label: 'Automatic Background Sync',
  description: 'Periodically refresh stale cache entries when online.',
  value: isAutoSyncEnabled,
  onChanged: (val) => toggleAutoSync(val),
)''';

  /// Snippet for [AppDropdownSelect]
  static const String appDropdownSelect = '''
AppDropdownSelect<String>(
  label: 'Storage Backend',
  hint: 'Choose driver',
  value: selectedDriver,
  onChanged: (driver) => setDriver(driver),
  items: const [
    AppDropdownItem(value: 'sqlite', label: 'SQLite Database', icon: Icon(Icons.storage_rounded)),
    AppDropdownItem(value: 'memory', label: 'Transient RAM Buffer', icon: Icon(Icons.memory_rounded)),
  ],
)''';

  /// Snippet for [AppSlider]
  static const String appSlider = '''
AppSlider(
  label: 'Cache Memory Limit (MB)',
  value: memoryLimitMb,
  min: 0,
  max: 200,
  divisions: 20,
  showValue: true,
  onChanged: (val) => updateMemoryLimit(val),
)''';

  /// Snippet for [AppDatePickerField]
  static const String appDatePickerField = '''
AppDatePickerField(
  label: 'Filter Posts By Date',
  hint: 'Select target date',
  selectedDate: filterDate,
  onDateSelected: (date) => setFilterDate(date),
)''';

  /// Snippet for [AppSearchInput]
  static const String appSearchInput = '''
AppSearchInput(
  controller: searchController,
  hint: 'Search posts by title or keyword...',
  onChanged: (query) => onSearchQueryChanged(query),
  onSearch: (query) => executeSearch(query),
)''';

  // =========================================================================
  // Layer 4: Navigation (7 components)
  // =========================================================================

  /// Snippet for [AppSegmentedControl]
  static const String appSegmentedControl = '''
AppSegmentedControl(
  selectedIndex: currentSegmentIndex,
  onChanged: (idx) => setSegmentIndex(idx),
  segments: const [
    AppSegment(label: 'Day View', icon: Icon(Icons.calendar_view_day)),
    AppSegment(label: 'Week View', icon: Icon(Icons.calendar_view_week)),
    AppSegment(label: 'Month View', icon: Icon(Icons.calendar_month)),
  ],
)''';

  /// Snippet for [AppTabs]
  static const String appTabs = '''
AppTabs(
  controller: tabController,
  tabs: const [
    AppTab(label: 'Overview', icon: Icon(Icons.dashboard_outlined, size: 16)),
    AppTab(label: 'Telemetry', icon: Icon(Icons.analytics_outlined, size: 16)),
    AppTab(label: 'Settings', icon: Icon(Icons.settings_outlined, size: 16)),
  ],
  onTap: (idx) => onTabSelected(idx),
)''';

  /// Snippet for [AppBreadcrumb]
  static const String appBreadcrumb = '''
AppBreadcrumb(
  items: [
    AppBreadcrumbItem(label: 'Home', onTap: () => navigateHome()),
    AppBreadcrumbItem(label: 'Posts', onTap: () => navigatePosts()),
    AppBreadcrumbItem(label: 'Details'), // Current leaf node
  ],
)''';

  /// Snippet for [AppPagination]
  static const String appPagination = '''
AppPagination(
  currentPage: currentPage,
  totalPages: 10,
  onPageChanged: (page) => fetchPage(page),
)''';

  /// Snippet for [AppNavigationBar]
  static const String appNavigationBar = '''
AppNavigationBar(
  currentIndex: selectedIndex,
  items: const [
    AppNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Feed'),
    AppNavItem(icon: Icons.search_outlined, activeIcon: Icons.search_rounded, label: 'Explore'),
    AppNavItem(icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: 'Profile'),
  ],
  onTap: (idx) => onNavIndexChanged(idx),
)''';

  /// Snippet for [AppBottomNavigationBar]
  static const String appBottomNavigationBar = '''
AppBottomNavigationBar(
  currentIndex: bottomNavIndex,
  items: const [
    AppNavItem(icon: Icons.article_outlined, activeIcon: Icons.article, label: 'Posts'),
    AppNavItem(icon: Icons.analytics_outlined, activeIcon: Icons.analytics, label: 'Metrics'),
    AppNavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Settings'),
  ],
  onTap: (idx) => onBottomNavChanged(idx),
)''';

  /// Snippet for [AppNavigationRail]
  static const String appNavigationRail = '''
AppNavigationRail(
  selectedIndex: railIndex,
  extended: isDesktopViewport,
  items: const [
    AppNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Feed'),
    AppNavItem(icon: Icons.layers_outlined, activeIcon: Icons.layers, label: 'Showcase'),
  ],
  onDestinationSelected: (idx) => onRailDestinationSelected(idx),
)''';

  // =========================================================================
  // Layer 5: Feedback & Status (8 components)
  // =========================================================================

  /// Snippet for [AppToastSnackbar]
  static const String appToastSnackbar = '''
AppToastSnackbar.show(
  context,
  message: 'Entity successfully persisted to L2 SQLite cache!',
  type: AppToastType.success,
  duration: const Duration(seconds: 3),
  actionLabel: 'UNDO',
  onAction: () => handleUndo(),
)''';

  /// Snippet for [AppProgressBar]
  static const String appProgressBar = '''
AppProgressBar(
  label: 'Cache Synchronization',
  value: 0.75, // null for indeterminate
  showPercentage: true,
  height: 8,
)''';

  /// Snippet for [AppSpinner]
  static const String appSpinner = '''
AppSpinner(
  size: AppSpinnerSize.md,
  color: AppColors.primary500,
)''';

  /// Snippet for [AppAlertBanner]
  static const String appAlertBanner = '''
AppAlertBanner(
  type: AppAlertType.warning,
  title: 'Offline Mode Active',
  description: 'Displaying cached posts from local disk persistence.',
  onDismiss: () => dismissBanner(),
)''';

  /// Snippet for [AppSkeletonLoader]
  static const String appSkeletonLoader = '''
Row(
  children: const [
    AppSkeletonAvatar(size: 48),
    SizedBox(width: AppSpacing.md),
    Expanded(
      child: AppSkeletonText(lines: 2, lineHeight: 14, spacing: 6),
    ),
  ],
)''';

  /// Snippet for [AppPulseIndicator]
  static const String appPulseIndicator = '''
AppPulseIndicator(
  color: AppColors.success,
  size: 14,
)''';

  /// Snippet for [AppEmptyStateView]
  static const String appEmptyStateView = '''
AppEmptyStateView(
  icon: Icons.inbox_outlined,
  title: 'No Posts Found',
  description: 'The cache is empty. Tap refresh to load posts from cloud.',
  action: ElevatedButton.icon(
    onPressed: () => refreshPosts(),
    icon: const Icon(Icons.refresh),
    label: const Text('Refresh Feed'),
  ),
)''';

  /// Snippet for [AppErrorStateView]
  static const String appErrorStateView = '''
AppErrorStateView(
  title: 'Failed to Load Feed',
  description: 'Network timeout occurred while fetching remote records.',
  onRetry: () => retryFetch(),
)''';

  // =========================================================================
  // Layer 6: Surfaces & Overlays (7 components)
  // =========================================================================

  /// Snippet for [AppCard]
  static const String appCard = '''
AppCard(
  elevation: 2.0,
  header: Text('Post #101', style: AppTypography.titleMedium),
  footer: Row(
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      TextButton(onPressed: () {}, child: const Text('Details')),
    ],
  ),
  child: Text('Clean Architecture with Repository Pattern in Flutter.', style: AppTypography.bodyMedium),
)''';

  /// Snippet for [AppModalDialog]
  static const String appModalDialog = '''
AppModalDialog.show<void>(
  context,
  title: 'Evict Memory Cache?',
  content: const Text('This will clear all 50 in-memory post models.'),
  actions: [
    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
    ElevatedButton(onPressed: () => evictCache(), child: const Text('Confirm')),
  ],
)''';

  /// Snippet for [AppBottomSheet]
  static const String appBottomSheet = '''
AppBottomSheet.show<void>(
  context,
  title: 'Filter Options',
  child: FilterOptionsListWidget(),
)''';

  /// Snippet for [AppDrawerModal]
  static const String appDrawerModal = '''
AppDrawerModal.show(
  context,
  title: 'Navigation Drawer',
  anchor: AppDrawerAnchor.start,
  child: NavigationMenuListWidget(),
)''';

  /// Snippet for [AppAccordionCollapse]
  static const String appAccordionCollapse = '''
AppAccordionCollapse(
  title: 'Cache Policy Details',
  subtitle: 'L1 RAM -> L2 SQLite -> L3 Dio',
  initiallyExpanded: false,
  child: Text('Cascade explanation and synchronization interval details...'),
)''';

  /// Snippet for [AppPopoverMenu]
  static const String appPopoverMenu = '''
AppPopoverMenu(
  tooltip: 'Post Actions',
  items: [
    AppPopoverMenuItem(
      label: 'Edit Post',
      icon: Icons.edit_outlined,
      onTap: () => editPost(),
    ),
    AppPopoverMenuItem(
      label: 'Delete Post',
      icon: Icons.delete_outline,
      isDestructive: true,
      onTap: () => deletePost(),
    ),
  ],
  child: const Icon(Icons.more_vert),
)''';

  /// Snippet for [AppStickyHeader]
  static const String appStickyHeader = r'''
AppStickyHeader(
  header: Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    color: Theme.of(context).colorScheme.surface,
    child: Text('Pinned Category Header', style: AppTypography.titleMedium),
  ),
  body: ListView.builder(
    shrinkWrap: true,
    itemCount: 20,
    itemBuilder: (ctx, i) => ListTile(title: Text('Item #$i')),
  ),
)''';

  // =========================================================================
  // Layer 7: Data Display & Metrics (6 components)
  // =========================================================================

  /// Snippet for [AppStatTile]
  static const String appStatTile = '''
AppStatTile(
  label: 'RAM Cache Hits',
  value: '94.8%',
  trend: AppStatTrend.up,
  trendLabel: '+4.2%',
  subtitle: 'vs previous hour',
  icon: Icons.memory_rounded,
  accentColor: AppColors.ramCacheColor,
  onTap: () => viewCacheMetrics(),
)''';

  /// Snippet for [AppDataTable]
  static const String appDataTable = r'''
AppDataTable<PostRowModel>(
  sortColumnIndex: sortColIndex,
  sortAscending: isAscending,
  onSort: (colIdx, asc) => handleSort(colIdx, asc),
  columns: [
    AppDataColumn<PostRowModel>(label: 'ID', sortable: true, cellBuilder: (r) => Text('#${r.id}')),
    AppDataColumn<PostRowModel>(label: 'Title', sortable: true, cellBuilder: (r) => Text(r.title)),
  ],
  rows: postRowsList,
)''';

  /// Snippet for [AppCarouselSlider]
  static const String appCarouselSlider = '''
AppCarouselSlider(
  height: 160,
  showIndicators: true,
  showArrows: true,
  items: [
    SlideCard(title: 'Tier 1: RAM'),
    SlideCard(title: 'Tier 2: Disk'),
    SlideCard(title: 'Tier 3: Cloud'),
  ],
  onPageChanged: (idx) => onSlideChanged(idx),
)''';

  /// Snippet for [AppTreeView]
  static const String appTreeView = '''
AppTreeView<String>(
  selectedValue: selectedNodeId,
  onNodeTap: (node) => onTreeNodeTapped(node),
  nodes: const [
    AppTreeNode<String>(
      label: 'lib/core/design_system',
      value: 'ds_root',
      icon: Icons.folder_open,
      isExpanded: true,
      children: [
        AppTreeNode<String>(label: 'components', value: 'ds_components', icon: Icons.widgets),
      ],
    ),
  ],
)''';

  /// Snippet for [AppTooltip]
  static const String appTooltip = '''
AppTooltip(
  message: 'Evicts expired cache entries older than 30s',
  triggerMode: TooltipTriggerMode.tap,
  child: const Icon(Icons.info_outline),
)''';

  /// Snippet for [AppVirtualList]
  static const String appVirtualList = '''
AppVirtualList<PostModel>(
  items: postsList,
  itemBuilder: (ctx, post, index) {
    return PostListTile(post: post);
  },
  separatorBuilder: (_, __) => const Divider(height: 1),
)''';

  /// Map of all 54 component snippets indexed by component name.
  static const Map<String, String> allSnippets = {
    // Layer 1
    'AppResponsiveLayout': appResponsiveLayout,
    'AppGrid': appGrid,
    'AppSpacer': appSpacer,
    'AppDivider': appDivider,
    'AppSafeAreaWrapper': appSafeAreaWrapper,
    'AppAspectRatioContainer': appAspectRatioContainer,
    'AppStackBox': appStackBox,
    'AppSection': appSection,

    // Layer 2
    'AppButton': appButton,
    'AppIconButton': appIconButton,
    'AppText': appText,
    'AppBadge': appBadge,
    'AppAvatar': appAvatar,
    'AppChip': appChip,
    'AppStatusDot': appStatusDot,
    'AppIcon': appIcon,

    // Layer 3
    'AppTextField': appTextField,
    'AppPasswordField': appPasswordField,
    'AppTextArea': appTextArea,
    'AppCheckbox': appCheckbox,
    'AppRadioGroup': appRadioGroup,
    'AppSwitch': appSwitch,
    'AppDropdownSelect': appDropdownSelect,
    'AppSlider': appSlider,
    'AppDatePickerField': appDatePickerField,
    'AppSearchInput': appSearchInput,

    // Layer 4
    'AppSegmentedControl': appSegmentedControl,
    'AppTabs': appTabs,
    'AppBreadcrumb': appBreadcrumb,
    'AppPagination': appPagination,
    'AppNavigationBar': appNavigationBar,
    'AppBottomNavigationBar': appBottomNavigationBar,
    'AppNavigationRail': appNavigationRail,

    // Layer 5
    'AppToastSnackbar': appToastSnackbar,
    'AppProgressBar': appProgressBar,
    'AppSpinner': appSpinner,
    'AppAlertBanner': appAlertBanner,
    'AppSkeletonLoader': appSkeletonLoader,
    'AppPulseIndicator': appPulseIndicator,
    'AppEmptyStateView': appEmptyStateView,
    'AppErrorStateView': appErrorStateView,

    // Layer 6
    'AppCard': appCard,
    'AppModalDialog': appModalDialog,
    'AppBottomSheet': appBottomSheet,
    'AppDrawerModal': appDrawerModal,
    'AppAccordionCollapse': appAccordionCollapse,
    'AppPopoverMenu': appPopoverMenu,
    'AppStickyHeader': appStickyHeader,

    // Layer 7
    'AppStatTile': appStatTile,
    'AppDataTable': appDataTable,
    'AppCarouselSlider': appCarouselSlider,
    'AppTreeView': appTreeView,
    'AppTooltip': appTooltip,
    'AppVirtualList': appVirtualList,
  };
}
