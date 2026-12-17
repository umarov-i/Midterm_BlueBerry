import '../models/course.dart';
import '../models/course_update.dart';
import '../models/room.dart';
import '../models/timetable_slot.dart';
import '../services/api_client.dart';
import 'campus_repository.dart';

// Owner: Mardon.

/// Loads campus data from the REST API in backend/ and saves new updates
/// there, so every phone sees the same posts.
class ApiCampusRepository implements CampusRepository {
  ApiCampusRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Course>> fetchCourses() => _api.fetchCourses();

  @override
  Future<List<Room>> fetchRooms() => _api.fetchRooms();

  @override
  Future<List<TimetableSlot>> fetchTimetable() => _api.fetchTimetable();

  @override
  Future<List<CourseUpdate>> fetchUpdates() => _api.fetchUpdates();

  @override
  Future<CourseUpdate> postUpdate(CourseUpdate update) {
    return _api.postUpdate(update);
  }
}
