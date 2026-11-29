import 'package:flutter_test/flutter_test.dart';
import 'package:taskmate/core/utils/date_formatter.dart';
import 'package:taskmate/core/utils/validators.dart';
import 'package:taskmate/domain/entities/task_entity.dart';
import 'package:taskmate/data/models/task_model.dart';

void main() {
  group('Validators Unit Tests', () {
    test('Email validation returns null for valid emails', () {
      expect(Validators.validateEmail('user@example.com'), isNull);
      expect(Validators.validateEmail('freelancer.alex@whatbytes.org'), isNull);
    });

    test('Email validation fails for invalid emails', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('invalid-email'), isNotNull);
      expect(Validators.validateEmail('missing@domain'), isNotNull);
    });

    test('Password validation requires at least 6 characters', () {
      expect(Validators.validatePassword('12345'), isNotNull);
      expect(Validators.validatePassword('123456'), isNull);
      expect(Validators.validatePassword('securePassword!'), isNull);
    });

    test('Confirm password must match original password', () {
      expect(Validators.validateConfirmPassword('pass1', 'pass2'), isNotNull);
      expect(Validators.validateConfirmPassword('secret', 'secret'), isNull);
    });

    test('Title validation checks for minimum length', () {
      expect(Validators.validateTitle(''), isNotNull);
      expect(Validators.validateTitle('ab'), isNotNull);
      expect(Validators.validateTitle('Valid Task Title'), isNull);
    });
  });

  group('DateFormatter Unit Tests', () {
    test('isToday returns true for current date', () {
      final now = DateTime.now();
      expect(DateFormatter.isToday(now), isTrue);
    });

    test('isUpcoming returns true for future dates', () {
      final future = DateTime.now().add(const Duration(days: 3));
      expect(DateFormatter.isUpcoming(future), isTrue);
    });

    test('isOverdue returns true for past dates', () {
      final past = DateTime.now().subtract(const Duration(days: 2));
      expect(DateFormatter.isOverdue(past), isTrue);
    });
  });

  group('TaskPriority & TaskModel Tests', () {
    test('Priority parsing from string works accurately', () {
      expect(TaskPriority.fromString('high'), equals(TaskPriority.high));
      expect(TaskPriority.fromString('medium'), equals(TaskPriority.medium));
      expect(TaskPriority.fromString('low'), equals(TaskPriority.low));
      expect(TaskPriority.fromString('unknown'), equals(TaskPriority.low));
    });

    test('TaskModel serializes and deserializes correctly', () {
      final now = DateTime.now();
      final model = TaskModel(
        id: 't-100',
        userId: 'u-1',
        title: 'Complete Gig Milestone',
        description: 'Test description',
        dueDate: now,
        priority: TaskPriority.high,
        isCompleted: false,
        createdAt: now,
        updatedAt: now,
      );

      final map = model.toMap();
      expect(map['title'], equals('Complete Gig Milestone'));
      expect(map['priority'], equals('high'));
      expect(map['isCompleted'], isFalse);

      final fromMap = TaskModel.fromMap(map, 't-100');
      expect(fromMap.title, equals('Complete Gig Milestone'));
      expect(fromMap.priority, equals(TaskPriority.high));
      expect(fromMap.isCompleted, isFalse);
    });
  });
}
