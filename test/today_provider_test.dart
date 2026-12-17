import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/providers/today_provider.dart';

import 'helpers.dart';

// Owner: Istamjon.

void main() {
  group('todayFeedProvider', () {
    test("has the student's classes today with 2 changes", () async {
      final container = makeContainer(user: SampleData.student);

      final feed = await container.read(todayFeedProvider.future);

      expect(feed.classes.map((c) => c.courseId), [
        'CS301',
        'PHYS110',
        'MATH201',
      ]);
      expect(feed.changeCount, 2);
    });

    test(
      "has this week's updates of the student's courses, newest first",
      () async {
        final container = makeContainer(user: SampleData.student);

        final feed = await container.read(todayFeedProvider.future);

        expect(feed.updates.map((u) => u.id), [
          'u2',
          'u1',
          'u3',
          'u8',
          'u7',
          'u4',
          'u6',
        ]);
      },
    );

    test('recentUpdates leaves out other courses and old updates', () {
      final updates = SampleData(testNow).updates;

      final recent = recentUpdates(updates, ['CS210'], testNow);

      expect(recent.map((u) => u.id), ['u11', 'u5']);
    });
  });
}
