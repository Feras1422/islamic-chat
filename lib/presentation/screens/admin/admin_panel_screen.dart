import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/admin_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/auth_provider.dart';
import '../../navigation/app_router.dart';

class AdminPanelScreen extends ConsumerStatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  ConsumerState<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends ConsumerState<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminProvider);
    final locale = ref.watch(localeProvider);
    final isArabic = ref.watch(localeProvider.notifier).isArabic;
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final strings = AppStrings.of(context);

    // Check if user is admin
    if (authState.user?.role != 'admin') {
      return Scaffold(
        appBar: AppBar(
          title: Text(strings.adminPanel),
        ),
        body: Center(
          child: Text(
            strings.noPermission,
            style: theme.textTheme.bodyLarge,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, // Remove back arrow
        title: Text(
          strings.adminPanel,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Language Dropdown
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            tooltip: strings.selectLanguage,
            onSelected: (languageCode) {
              ref.read(localeProvider.notifier).setLocale(Locale(languageCode));
            },
            itemBuilder: (context) {
              return AppConstants.supportedLocales.map((loc) {
                final isSelected = locale.languageCode == loc.languageCode;
                return PopupMenuItem(
                  value: loc.languageCode,
                  child: Row(
                    children: [
                      Text(_getLanguageDisplayName(loc.languageCode)),
                      if (isSelected) ...[
                        const Spacer(),
                        Icon(Icons.check, color: AppTheme.primaryColor, size: 20),
                      ],
                    ],
                  ),
                );
              }).toList();
            },
          ),
          // Logout Button
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: strings.logout,
            onPressed: () async {
              // Show confirmation dialog
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) {
                  final dialogStrings = AppStrings.of(context);
                  return AlertDialog(
                    title: Text(dialogStrings.logout),
                    content: Text(dialogStrings.confirmLogout),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(dialogStrings.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                        child: Text(dialogStrings.logout),
                      ),
                    ],
                  );
                },
              );
              
              if (shouldLogout == true) {
                await ref.read(authProvider.notifier).logout();
                if (mounted) {
                  AppNavigation.goToLogin(context);
                }
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            Tab(text: strings.statistics),
            Tab(text: strings.users),
            Tab(text: strings.scholars),
            Tab(text: strings.pending),
          ],
        ),
      ),
      body: adminState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : adminState.error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
                      const SizedBox(height: 16),
                      Text(
                        adminState.error!,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.read(adminProvider.notifier).refresh(),
                        child: Text(strings.retry),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildStatisticsTab(adminState, theme, isArabic),
                    _buildUsersTab(adminState, theme, isArabic),
                    _buildScholarsTab(adminState, theme, isArabic),
                    _buildPendingQuestionsTab(adminState, theme, isArabic),
                  ],
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.read(adminProvider.notifier).refresh(),
        child: const Icon(Icons.refresh),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildStatisticsTab(AdminState state, ThemeData theme, bool isArabic) {
    final stats = state.statistics;
    final strings = AppStrings.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildStatCard(
            icon: Icons.people,
            title: strings.totalUsers,
            value: stats['totalUsers']?.toString() ?? '0',
            color: AppTheme.islamicGreen,
            theme: theme,
          ),
          const SizedBox(height: 12),
          _buildStatCard(
            icon: Icons.school,
            title: strings.totalScholars,
            value: stats['totalScholars']?.toString() ?? '0',
            color: AppTheme.islamicGold,
            theme: theme,
          ),
          const SizedBox(height: 12),
          _buildStatCard(
            icon: Icons.help_outline,
            title: strings.totalFAQs,
            value: stats['totalFAQs']?.toString() ?? '0',
            color: Colors.blue,
            theme: theme,
          ),
          const SizedBox(height: 12),
          _buildStatCard(
            icon: Icons.pending_actions,
            title: strings.pending,
            value: stats['pendingQuestions']?.toString() ?? '0',
            color: Colors.orange,
            theme: theme,
          ),
          const SizedBox(height: 12),
          _buildStatCard(
            icon: Icons.question_answer,
            title: strings.totalQuestions,
            value: stats['totalQuestions']?.toString() ?? '0',
            color: Colors.purple,
            theme: theme,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required ThemeData theme,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersTab(AdminState state, ThemeData theme, bool isArabic) {
    final users = _searchController.text.isEmpty
        ? state.users
        : ref.read(adminProvider.notifier).searchUsers(_searchController.text);
    final strings = AppStrings.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.brightness == Brightness.dark 
                  ? Colors.black  // Black text in dark mode
                  : theme.colorScheme.onBackground,
            ),
            decoration: InputDecoration(
              hintText: strings.searchUsers,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: users.isEmpty
              ? Center(
                  child: Text(
                    strings.noUsers,
                    style: theme.textTheme.bodyLarge,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.person,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        title: Text(user.fullName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.email),
                            Text(
                              '${strings.roleLabel} ${user.role}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                        trailing: Chip(
                          label: Text(user.role),
                          backgroundColor: user.role == 'admin'
                              ? Colors.red.withOpacity(0.2)
                              : user.role == 'scholar'
                                  ? Colors.blue.withOpacity(0.2)
                                  : Colors.grey.withOpacity(0.2),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildScholarsTab(AdminState state, ThemeData theme, bool isArabic) {
    final scholars = _searchController.text.isEmpty
        ? state.scholars
        : ref.read(adminProvider.notifier).searchScholars(_searchController.text);
    final strings = AppStrings.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.brightness == Brightness.dark 
                  ? Colors.black  // Black text in dark mode
                  : theme.colorScheme.onBackground,
            ),
            decoration: InputDecoration(
              hintText: strings.searchScholars,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: scholars.isEmpty
              ? Center(
                  child: Text(
                    strings.noScholars,
                    style: theme.textTheme.bodyLarge,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: scholars.length,
                  itemBuilder: (context, index) {
                    final scholar = scholars[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.islamicGold.withOpacity(0.1),
                          child: Icon(
                            Icons.school,
                            color: AppTheme.islamicGold,
                          ),
                        ),
                        title: Text(scholar.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (scholar.email != null) Text(scholar.email!),
                            if (scholar.bio != null)
                              Text(
                                scholar.bio!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPendingQuestionsTab(AdminState state, ThemeData theme, bool isArabic) {
    final questions = state.pendingQuestions;
    final strings = AppStrings.of(context);

    return questions.isEmpty
        ? Center(
            child: Text(
              strings.noPendingQuestions,
              style: theme.textTheme.bodyLarge,
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final question = questions[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.question_mark,
                            color: AppTheme.primaryColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              question.question,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${strings.statusLabel} ${question.status}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }
  
  String _getLanguageDisplayName(String langCode) {
    switch (langCode) {
      case 'ar':
        return 'العربية';
      case 'ur':
        return 'اردو';
      case 'de':
        return 'Deutsch';
      case 'fr':
        return 'Français';
      case 'es':
        return 'Español';
      case 'zh':
        return '中文';
      default:
        return 'English';
    }
  }
}