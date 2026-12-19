# lib/models/

Plain Dart data classes for the things the app shows. No Flutter widgets and no state live here.

## Files

- `app_user.dart`: `AppUser` (id, name, email, role, course ids) and the `UserRole` enum (`student`, `professor`). `isProfessor` decides whether the Post update button is shown, and `initials` gives the letters in the avatar.
- `course.dart`: `Course` (code, title, professor, number of students). The student count is used for "Seen by 41 of 46 students" and "Post to 46 students".
- `course_update.dart`: `CourseUpdate`, one update a professor posted, and the `UpdateType` enum (room change, cancellation, deadline, note). `headline` and `details` give the two lines of an update card, and `affectsDay` tells if a room change or cancellation is for a given day.
- `room.dart`: `Room` (name, building, seats)
- `timetable_slot.dart`: `TimetableSlot`, one weekly class (course, room, weekday, start and end in minutes after midnight). `isBusyAt` tells if the class is running at a time.
- `scheduled_class.dart`: `ScheduledClass`, a timetable slot on one day after that day's room change or cancellation is applied. Today's classes, Free rooms and Room schedule all use it.

## Logic

Classes are immutable: every field is `final` and constructors are `const`. A field that only some records use is nullable. Every class that travels over the REST API has `fromJson` and `toJson`.

## Dependencies

Uses no other app folder. Used by every other folder in `lib/`, by `backend/` and by `test/`.