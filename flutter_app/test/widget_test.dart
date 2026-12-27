import 'package:ermanower_jee_app/data/repositories/tutor_repository.dart';
import 'package:ermanower_jee_app/data/services/local_storage_service.dart';
import 'package:ermanower_jee_app/data/services/tutor_api_service.dart';
import 'package:ermanower_jee_app/domain/models/tutor_models.dart';
import 'package:ermanower_jee_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Domain models', () {
    test('ChatMessage round-trips through JSON', () {
      final msg = ChatMessage(
        id: 'm1',
        text: 'What is Newton second law?',
        isUser: true,
        timestamp: DateTime.utc(2026, 12, 26),
        mode: TutorMode.formula,
        exam: ExamType.jeeMain,
        subject: SubjectType.physics,
      );

      final decoded = ChatMessage.fromJson(msg.toJson());
      expect(decoded.id, 'm1');
      expect(decoded.text, 'What is Newton second law?');
      expect(decoded.isUser, isTrue);
      expect(decoded.mode, TutorMode.formula);
      expect(decoded.exam, ExamType.jeeMain);
      expect(decoded.subject, SubjectType.physics);
    });

    test('KnowledgeItem parses backend metadata shape', () {
      final item = KnowledgeItem.fromJson({
        'content': 'F = ma',
        'score': 0.95,
        'metadata': {
          'subject': 'Physics',
          'exam': 'JEE_MAIN',
          'topic': 'Laws of Motion',
          'source': 'NCERT',
        },
      });
      expect(item.subject, 'Physics');
      expect(item.exam, 'JEE_MAIN');
      expect(item.topic, 'Laws of Motion');
      expect(item.score, 0.95);
    });

    test('QuizStats tracks accuracy and streak properly', () {
      var stats = const QuizStats();
      stats = stats.recordAnswer(isCorrect: true);
      stats = stats.recordAnswer(isCorrect: true);
      expect(stats.currentStreak, 2);
      expect(stats.bestStreak, 2);
      expect(stats.accuracyPercent, 100.0);

      stats = stats.recordAnswer(isCorrect: false);
      expect(stats.currentStreak, 0);
      expect(stats.bestStreak, 2);
      expect(stats.attempted, 3);
      expect(stats.correct, 2);
    });
  });

  group('Adaptive UI', () {
    testWidgets('uses NavigationBar on mobile viewport', (tester) async {
      tester.view.physicalSize = const Size(420, 840);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = TutorRepository(
        apiService: TutorApiService(),
        storageService: LocalStorageService(),
      );

      await tester.pumpWidget(ErManowerApp(repository: repo));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('ErManower AI Tutor'), findsOneWidget);
      expect(find.text('Quiz'), findsOneWidget);
    });

    testWidgets('uses NavigationRail on desktop viewport and opens Quiz tab',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = TutorRepository(
        apiService: TutorApiService(),
        storageService: LocalStorageService(),
      );

      await tester.pumpWidget(ErManowerApp(repository: repo));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Navigate to Quiz tab
      await tester.tap(find.text('Quiz'));
      await tester.pumpAndSettle();

      expect(find.text('Adaptive Quiz & Streak'), findsOneWidget);
      expect(find.text('Streak'), findsOneWidget);
      expect(find.text('Show Hint'), findsOneWidget);
    });
  });
}
