import 'package:flutter_test/flutter_test.dart';

import 'package:blueberry/data/sample_data.dart';
import 'package:blueberry/providers/deadlines_provider.dart';

import 'helpers.dart';

// Owner: Asadxon.

void main() {
  test(
    "deadlinesProvider has the student's deadlines, soonest first",
    () async {
      final container = makeContainer(user: SampleData.student);

      final deadlines = await container.read(deadlinesProvider(null).future);

      expect(deadlines.map((d) => d.headline), [
        'Lab 3 submission',
        'Problem set 4',
        'Lab report 2',
        'Assignment 2',
        'Midterm project demo',
        'Quiz 3',
      ]);
    },
  );

  test('deadlinesProvider filters by course', () async {
    final container = makeContainer(user: SampleData.student);

    final deadlines = await container.read(deadlinesProvider('CS331').future);

    expect(deadlines.map((d) => d.headline), ['Problem set 4', 'Quiz 3']);
  });

  test('upcomingDeadlines leaves out deadlines that are already due', () {
    final updates = SampleData(testNow).updates;
    final later = testNow.add(const Duration(days: 2));

    final deadlines = upcomingDeadlines(updates, ['SE202', 'CS331'], later);

    expect(deadlines.map((d) => d.headline), [
      'Midterm project demo',
      'Quiz 3',
    ]);
  });

  test('groupByWeek splits deadlines into this week, next week and later', () {
    final updates = SampleData(testNow).updates;
    final deadlines = upcomingDeadlines(updates, ['SE202', 'CS302'], testNow);

    final groups = groupByWeek(deadlines, testNow);

    expect(groups.map((g) => g.label), ['This week', 'Next week']);
    expect(groups.first.deadlines.length, 2);
    expect(groups.last.deadlines.single.headline, 'Midterm project demo');
  });

  test('urgency and days left follow the time to the deadline', () {
    final in31Hours = testNow.add(const Duration(hours: 31));
    final in37Hours = testNow.add(const Duration(hours: 37));
    final in7Days = testNow.add(const Duration(days: 7));

    expect(urgencyOf(in31Hours, testNow), Urgency.urgent);
    expect(urgencyOf(in37Hours, testNow), Urgency.soon);
    expect(urgencyOf(in7Days, testNow), Urgency.later);
    expect(
      daysLeftLabel(testNow.add(const Duration(hours: 2)), testNow),
      'Due today',
    );
    expect(daysLeftLabel(in31Hours, testNow), '1 day left');
    expect(daysLeftLabel(in7Days, testNow), '7 days');
  });
}
