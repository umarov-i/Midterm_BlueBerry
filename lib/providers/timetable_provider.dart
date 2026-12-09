import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/room.dart';
import '../models/timetable_slot.dart';
import 'repository_provider.dart';

// Owner: Mardon.

/// Every weekly class on campus.
final timetableProvider = FutureProvider<List<TimetableSlot>>(
  (ref) => ref.watch(campusRepositoryProvider).fetchTimetable(),
);

/// Every classroom, with its building and seats.
final roomsProvider = FutureProvider<List<Room>>(
  (ref) => ref.watch(campusRepositoryProvider).fetchRooms(),
);
