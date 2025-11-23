import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'blocks.dart';
import 'lesson_screen.dart';
import 'profile.dart';

class ListLessonsScreen extends StatefulWidget {
  final String moduleTitle;
  final int? completedLesson;

  const ListLessonsScreen({
    Key? key,
    required this.moduleTitle,
    this.completedLesson
  }) : super(key: key);

  @override
  State<ListLessonsScreen> createState() => _ListLessonsScreenState();
}

class _ListLessonsScreenState extends State<ListLessonsScreen> {
  int _currentIndex = 0;
  final SupabaseClient _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _lessons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Получаем модуль
      final moduleResponse = await _supabase
          .from('modules')
          .select('id')
          .eq('title', widget.moduleTitle)
          .single();

      if (moduleResponse == null) return;

      final moduleId = moduleResponse['id'] as String;

      // Получаем все уроки модуля
      final lessonsResponse = await _supabase
          .from('lessons')
          .select('*')
          .eq('module_id', moduleId)
          .order('lesson_number');

      // Получаем прогресс пользователя
      final progressResponse = await _supabase
          .from('user_progress')
          .select('lesson_id, completed')
          .eq('user_id', user.id);

      // Формируем список уроков с учетом прогресса
      List<Map<String, dynamic>> lessons = [];
      for (final lesson in lessonsResponse) {
        final lessonId = lesson['id'] as String;
        final lessonNumber = lesson['lesson_number'] as int;

        // Ищем прогресс для этого урока
        final userProgress = progressResponse.firstWhere(
              (progress) => progress['lesson_id'] == lessonId,
          orElse: () => {},
        );

        bool isCompleted = userProgress.isNotEmpty ? userProgress['completed'] == true : false;

        // Определяем блокировку
        bool isLocked = lessonNumber > 1;

        if (isLocked) {
          // Ищем предыдущий урок
          final previousLesson = lessonsResponse.firstWhere(
                (l) => l['lesson_number'] == lessonNumber - 1,
            orElse: () => {},
          );

          if (previousLesson.isNotEmpty) {
            final previousLessonId = previousLesson['id'] as String;
            final previousProgress = progressResponse.firstWhere(
                  (progress) => progress['lesson_id'] == previousLessonId,
              orElse: () => {},
            );

            // Разблокируем если предыдущий урок завершен
            isLocked = previousProgress.isEmpty || previousProgress['completed'] != true;
          }
        }

        // Если передан completedLesson, разблокируем следующий урок
        if (widget.completedLesson != null &&
            lessonNumber == widget.completedLesson! + 1) {
          isLocked = false;
        }

        lessons.add({
          'id': lessonId,
          'number': lessonNumber.toString(),
          'title': lesson['title'],
          'completed': isCompleted,
          'locked': isLocked,
        });
      }

      // Сортируем уроки по номеру (первый - сверху)
      lessons.sort((a, b) => int.parse(a['number']).compareTo(int.parse(b['number'])));

      setState(() {
        _lessons = lessons;
        _isLoading = false;
      });

    } catch (e) {
      print('Error loading lessons: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveLessonProgress(String lessonId) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      await _supabase
          .from('user_progress')
          .upsert({
        'user_id': user.id,
        'lesson_id': lessonId,
        'completed': true,
        'completed_at': DateTime.now().toIso8601String(),
        'score': 100,
      });

      // После сохранения прогресса перезагружаем список уроков
      _loadLessons();

    } catch (e) {
      print('Error saving lesson progress: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF55A8BF),
        title: Text(
          widget.moduleTitle,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: _lessons.map((lesson) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: _buildLessonCard(
                      lesson['number']!,
                      lesson['title']!,
                      lesson['completed']!,
                      lesson['locked']!,
                      lesson['id']!,
                      context,
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 0) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const BlocksScreen(level: 0)),
                  (route) => false,
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ProfileScreen()),
            );
          }
        },
        selectedItemColor: const Color(0xFF55A8BF),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Главная',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }

  Widget _buildLessonCard(String number, String title, bool completed, bool locked, String lessonId, BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: completed ? Colors.green : (locked ? Colors.grey : const Color(0xFF55A8BF)),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: completed
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : locked
                ? const Icon(Icons.lock, color: Colors.white, size: 16)
                : Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        title: Text(
          'Урок №$number',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          title,
          style: const TextStyle(fontSize: 14),
        ),
        trailing: locked
            ? const Icon(Icons.lock, color: Colors.grey)
            : completed
            ? const Icon(Icons.check_circle, color: Colors.green)
            : const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: locked ? null : () async {
          // Сохраняем прогресс перед началом урока (если еще не сохранен)
          if (!completed) {
            await _saveLessonProgress(lessonId);
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LessonScreen(
                moduleTitle: widget.moduleTitle,
                lessonNumber: number,
                lessonTitle: title,
              ),
            ),
          );
        },
      ),
    );
  }
}