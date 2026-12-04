import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../providers/app_state.dart';
import '../../widgets/box_card.dart';

/// The single prominent search bar (strategy §6 flow 4). Searches run locally
/// and instantly across every box in the current move, with fuzzy/partial
/// matching.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'What are you looking for?',
            border: InputBorder.none,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
      ),
      body: _body(context, app),
    );
  }

  Widget _body(BuildContext context, AppState app) {
    if (_query.trim().isEmpty) {
      return _suggestions(context, app);
    }

    return Consumer<AppState>(
      builder: (context, a, _) {
        final results = a.search(_query);
        if (results.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(BoxWiseSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.search_off,
                    size: 48,
                    color: BrandColors.muted,
                  ),
                  const SizedBox(height: BoxWiseSpacing.lg),
                  Text(
                    'No matches for "${_query.trim()}"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: BoxWiseSpacing.sm),
                  Text(
                    'Try a shorter or different word — search matches box '
                    'contents, notes, rooms and box numbers.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: results.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final r = results[i];
            return BoxCard(
              box: r.box,
              roomName: r.room?.name,
              compact: true,
              onTap: () => context.go('/move/box/${r.box.id}'),
            );
          },
        );
      },
    );
  }

  Widget _suggestions(BuildContext context, AppState app) {
    // surface the most common contents across the move as quick chips
    final freq = <String, int>{};
    for (final b in app.boxes) {
      for (final c in b.contents) {
        final key = c.toLowerCase();
        freq[key] = (freq[key] ?? 0) + 1;
      }
    }
    final popular = freq.keys.toList()
      ..sort((a, b) => freq[b]!.compareTo(freq[a]!));
    final chips = popular.take(12).toList();

    return Padding(
      padding: const EdgeInsets.all(BoxWiseSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Find anything in seconds',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: BoxWiseSpacing.md),
          if (chips.isEmpty)
            Text(
              'Type something like "coffee machine" or a box number to search '
              'across all your boxes.',
              style: TextStyle(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: chips
                  .map(
                    (c) => ActionChip(
                      label: Text(c),
                      onPressed: () {
                        _controller.text = c;
                        setState(() => _query = c);
                      },
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}
