import '../models/course.dart';
import '../models/course_update.dart';
import '../models/room.dart';
import '../models/timetable_slot.dart';
import 'sample_data.dart';

// Owner: Mardon.

/// Where the app gets campus data from. Screens never use it directly: the
/// providers in lib/providers/ do, so the source can change (sample data now,
/// the REST API later) without touching any screen.
abstract interface class CampusRepository {
  Future<List<Course>> fetchCourses();
  Future<List<Room>> fetchRooms();
  Future<List<TimetableSlot>> fetchTimetable();

  /// Newest first.
  Future<List<CourseUpdate>> fetchUpdates();

  /// Saves a new update and returns it as stored.
  Future<CourseUpdate> postUpdate(CourseUpdate update);
}

/// Serves [SampleData] from memory. Tests use it, and so does the app until
/// the REST API is ready.
class SampleCampusRepository implements CampusRepository {
  SampleCampusRepository(DateTime now) : _data = SampleData(now) {
    _updates.addAll(_data.updates);
  }

  final SampleData _data;
  final List<CourseUpdate> _updates = [];

  @override
  Future<List<Course>> fetchCourses() async => SampleData.courses;

  @override
  Future<List<Room>> fetchRooms() async => SampleData.rooms;

  @override
  Future<List<TimetableSlot>> fetchTimetable() async => _data.timetable;

  @override
  Future<List<CourseUpdate>> fetchUpdates() async => List.of(_updates);

  @override
  Future<CourseUpdate> postUpdate(CourseUpdate update) async {
    _updates.insert(0, update);
    return update;
  }
}
