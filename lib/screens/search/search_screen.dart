import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../models/enums.dart';
import '../../providers/providers.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/projects/project_card.dart';

/// Search and filter projects.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.isSupervisor = false});

  final bool isSupervisor;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null) return const Scaffold(body: Center(child: Text('Sign in required')));

    final projectsAsync = widget.isSupervisor
        ? ref.watch(supervisorProjectsProvider(user.id))
        : ref.watch(studentProjectsProvider(user.id));

    final query = ref.watch(projectSearchQueryProvider);
    final statusFilter = ref.watch(projectStatusFilterProvider);
    final sort = ref.watch(projectSortProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Search Projects')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by title, tech...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(projectSearchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
              ),
              onChanged: (v) => ref.read(projectSearchQueryProvider.notifier).state = v,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                ...ProgressStatus.values.map((s) {
                  final selected = statusFilter == s;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(s.label),
                      selected: selected,
                      onSelected: (_) {
                        ref.read(projectStatusFilterProvider.notifier).state =
                            selected ? null : s;
                      },
                    ),
                  );
                }),
                const SizedBox(width: 8),
                PopupMenuButton<ProjectSortOption>(
                  initialValue: sort,
                  onSelected: (v) => ref.read(projectSortProvider.notifier).state = v,
                  itemBuilder: (_) => ProjectSortOption.values
                      .map((o) => PopupMenuItem(value: o, child: Text(o.label)))
                      .toList(),
                  child: Chip(
                    avatar: const Icon(Icons.sort, size: 18),
                    label: Text(sort.label),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: projectsAsync.when(
              data: (projects) {
                final filtered = ref.read(projectRepositoryProvider).filterAndSort(
                      projects,
                      query: query,
                      statusFilter: statusFilter,
                      sort: sort,
                    );
                if (filtered.isEmpty) {
                  return const EmptyStateWidget(
                    title: 'No results',
                    message: 'Try adjusting your search or filters.',
                    icon: Icons.search_off,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ProjectCard(project: filtered[i]),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(e.toString(), style: TextStyle(color: AppColors.error))),
            ),
          ),
        ],
      ),
    );
  }
}
