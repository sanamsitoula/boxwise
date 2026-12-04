import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../features/boxes/add_box_screen.dart';
import '../features/boxes/box_detail_screen.dart';
import '../features/checklist/checklist_screen.dart';
import '../features/move_day/move_day_screen.dart';
import '../features/moves/move_detail_screen.dart';
import '../features/moves/move_list_screen.dart';
import '../features/rooms/room_browser_screen.dart';
import '../features/search/search_screen.dart';
import '../providers/app_state.dart';

/// App navigation (strategy §6). The `/move` area requires a selected move;
/// otherwise we bounce back to the move list. Search is one tap away.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final app = context.read<AppState>();
    final loc = state.matchedLocation;
    final isMoveArea = loc == '/move' || loc.startsWith('/move/');
    if (isMoveArea && app.selectedMove == null) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, _) => const MoveListScreen()),
    GoRoute(path: '/move', builder: (_, _) => const MoveDetailScreen()),
    GoRoute(path: '/move/search', builder: (_, _) => const SearchScreen()),
    GoRoute(
      path: '/move/add-box',
      builder: (context, state) =>
          AddBoxScreen(roomId: state.uri.queryParameters['roomId']),
    ),
    GoRoute(
      path: '/move/box/:boxId',
      builder: (_, state) =>
          BoxDetailScreen(boxId: state.pathParameters['boxId']!),
    ),
    GoRoute(
      path: '/move/rooms/:roomId',
      builder: (_, state) =>
          RoomBrowserScreen(roomId: state.pathParameters['roomId']!),
    ),
    GoRoute(path: '/move/move-day', builder: (_, _) => const MoveDayScreen()),
    GoRoute(
      path: '/move/checklist',
      builder: (_, _) => const ChecklistScreen(),
    ),
  ],
);
