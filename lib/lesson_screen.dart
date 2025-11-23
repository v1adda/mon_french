import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'list_lessons.dart';

class LessonScreen extends StatefulWidget {
  final String moduleTitle;
  final String lessonNumber;
  final String lessonTitle;

  const LessonScreen({
    Key? key,
    required this.moduleTitle,
    required this.lessonNumber,
    required this.lessonTitle,
  }) : super(key: key);

  @override
  _LessonScreenState createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int? _selectedAnswer;
  bool _showResult = false;
  bool _isCorrect = false;
  int _currentQuestionIndex = 0;
  List<bool> _completedQuestions = [false, false, false, false];
  List<int?> _userAnswers = [null, null, null, null];
  List<Map<String, String>> _correctWords = [];
  final SupabaseClient _supabase = Supabase.instance.client;

  // Вопросы для разных уроков
  List<Map<String, dynamic>> get _questions {
    if (widget.lessonNumber == '1') {
      return [
        {
          'question': 'Mortisha et Gomez sont les ___ de Wednesday',
          'options': ['parents', 'bien', 'frere', 'mon'],
          'correctAnswer': 0,
          'translation': 'Мортиша и Гомес - родители Венсдей',
          'image': 'assets/images/wednesday_family.png',
          'correctWord': 'parents',
          'correctWordTranslation': 'родители'
        },
        {
          'question': 'Wednesday a un ___ nommé Thing',
          'options': ['ami', 'main', 'frere', 'soeur'],
          'correctAnswer': 1,
          'translation': 'У Венсдей есть рука по имени Тинг',
          'correctWord': 'main',
          'correctWordTranslation': 'рука'
        },
        {
          'question': 'La famille Addams est très ___',
          'options': ['heureuse', 'étrange', 'normale', 'boring'],
          'correctAnswer': 1,
          'translation': 'Семья Аддамс очень странная',
          'correctWord': 'étrange',
          'correctWordTranslation': 'странный'
        },
        {
          'question': 'Wednesday ___ jouer du violon',
          'options': ['déteste', 'aime', 'ne sait pas', 'oublie'],
          'correctAnswer': 1,
          'translation': 'Венсдей любит играть на скрипке',
          'correctWord': 'aime',
          'correctWordTranslation': 'любит'
        },
      ];
    } else if (widget.lessonNumber == '2') {
      return [
        {
          'question': 'Wednesday ____ à l\'école Nevermore',
          'options': ['étudie', 'mange', 'dort', 'joue'],
          'correctAnswer': 0,
          'translation': 'Венсдей учится в школе Невермор',
          'correctWord': 'étudie',
          'correctWordTranslation': 'учится'
        },
        {
          'question': 'Elle ____ avec son ami Eugene',
          'options': ['parle', 'court', 'lit', 'écrit'],
          'correctAnswer': 0,
          'translation': 'Она разговаривает со своим другом Юджином',
          'correctWord': 'parle',
          'correctWordTranslation': 'разговаривает'
        },
        {
          'question': 'Wednesday ____ la vérité sur les mystères',
          'options': ['cherche', 'trouve', 'cache', 'oublie'],
          'correctAnswer': 0,
          'translation': 'Венсдей ищет правду о загадках',
          'correctWord': 'cherche',
          'correctWordTranslation': 'ищет'
        },
        {
          'question': 'Elle ____ des poèmes sombres',
          'options': ['écrit', 'lit', 'chante', 'dit'],
          'correctAnswer': 0,
          'translation': 'Она пишет мрачные стихи',
          'correctWord': 'écrit',
          'correctWordTranslation': 'пишет'
        },
      ];
    } else if (widget.lessonNumber == '3') {
      return [
        {
          'question': 'Wednesday a les cheveux longs et ___',
          'options': ['courts', 'blonds', 'noirs', 'roux'],
          'correctAnswer': 2,
          'translation': 'У Венсдей длинные и черные волосы',
          'correctWord': 'noirs',
          'correctWordTranslation': 'черные'
        },
        {
          'question': 'Elle porte toujours des vêtements ___',
          'options': ['colorés', 'sombres', 'blancs', 'jeans'],
          'correctAnswer': 1,
          'translation': 'Она всегда носит темную одежду',
          'correctWord': 'sombres',
          'correctWordTranslation': 'темные'
        },
        {
          'question': 'Ses yeux sont très ___ et expressifs',
          'options': ['petits', 'grands', 'bleus', 'verts'],
          'correctAnswer': 1,
          'translation': 'Ее глаза очень большие и выразительные',
          'correctWord': 'grands',
          'correctWordTranslation': 'большие'
        },
        {
          'question': 'Wednesday a le teint ___',
          'options': ['bronzé', 'pâle', 'rosé', 'foncé'],
          'correctAnswer': 1,
          'translation': 'У Венсдей бледный цвет лица',
          'correctWord': 'pâle',
          'correctWordTranslation': 'бледный'
        },
      ];
    } else {
      // Заглушка для других уроков
      return [
        {
          'question': 'Question 1',
          'options': ['Option 1', 'Option 2', 'Option 3', 'Option 4'],
          'correctAnswer': 0,
          'translation': 'Перевод вопроса 1',
          'correctWord': 'word1',
          'correctWordTranslation': 'перевод1'
        },
        {
          'question': 'Question 2',
          'options': ['Option 1', 'Option 2', 'Option 3', 'Option 4'],
          'correctAnswer': 1,
          'translation': 'Перевод вопроса 2',
          'correctWord': 'word2',
          'correctWordTranslation': 'перевод2'
        },
        {
          'question': 'Question 3',
          'options': ['Option 1', 'Option 2', 'Option 3', 'Option 4'],
          'correctAnswer': 2,
          'translation': 'Перевод вопроса 3',
          'correctWord': 'word3',
          'correctWordTranslation': 'перевод3'
        },
        {
          'question': 'Question 4',
          'options': ['Option 1', 'Option 2', 'Option 3', 'Option 4'],
          'correctAnswer': 3,
          'translation': 'Перевод вопроса 4',
          'correctWord': 'word4',
          'correctWordTranslation': 'перевод4'
        },
      ];
    }
  }

  void _checkAnswer(int index) {
    setState(() {
      _selectedAnswer = index;
      _userAnswers[_currentQuestionIndex] = index;
      _isCorrect = index == _questions[_currentQuestionIndex]['correctAnswer'];
      _showResult = true;

      if (_isCorrect) {
        _completedQuestions[_currentQuestionIndex] = true;
        final correctWord = _questions[_currentQuestionIndex]['correctWord'] as String;
        final translation = _questions[_currentQuestionIndex]['correctWordTranslation'] as String;

        bool wordExists = _correctWords.any((word) => word['word'] == correctWord);
        if (!wordExists) {
          _correctWords.add({
            'word': correctWord,
            'translation': translation
          });
        }
      }
    });
  }

  Future<void> _saveWordsToDictionary() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        print('User is null, cannot save words');
        return;
      }

      if (_correctWords.isEmpty) {
        print('No correct words to save');
        return;
      }

      print('Saving ${_correctWords.length} words to dictionary for user: ${user.id}');

      // Получаем ID урока из базы данных
      final moduleResponse = await _supabase
          .from('modules')
          .select('id')
          .eq('title', widget.moduleTitle)
          .single();

      if (moduleResponse == null) {
        print('Module not found for title: ${widget.moduleTitle}');
        return;
      }

      final moduleId = moduleResponse['id'] as String;

      final lessonResponse = await _supabase
          .from('lessons')
          .select('id')
          .eq('module_id', moduleId)
          .eq('lesson_number', int.parse(widget.lessonNumber))
          .single();

      if (lessonResponse == null) {
        print('Lesson not found for module: $moduleId, number: ${widget.lessonNumber}');
        return;
      }

      final lessonId = lessonResponse['id'] as String;

      // Сохраняем каждое правильное слово в словарь пользователя
      for (final wordData in _correctWords) {
        final word = wordData['word']!;
        final translation = wordData['translation']!;

        // Проверяем, нет ли уже этого слова в словаре пользователя
        final existingWord = await _supabase
            .from('user_dictionary')
            .select()
            .eq('user_id', user.id)
            .eq('foreign_word', word)
            .eq('lesson_id', lessonId)
            .maybeSingle();

        if (existingWord == null) {
          print('Saving word: $word - $translation');
          await _supabase
              .from('user_dictionary')
              .insert({
            'user_id': user.id,
            'foreign_word': word,
            'translation': translation,
            'lesson_id': lessonId,
            'added_at': DateTime.now().toIso8601String(),
          });
        } else {
          print('Word already exists: $word');
        }
      }

      print('All words saved successfully');

    } catch (e) {
      print('Error saving words to dictionary: $e');
    }
  }

  Future<void> _saveLessonProgress() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Получаем ID урока
      final moduleResponse = await _supabase
          .from('modules')
          .select('id')
          .eq('title', widget.moduleTitle)
          .single();

      if (moduleResponse == null) return;

      final moduleId = moduleResponse['id'] as String;

      final lessonResponse = await _supabase
          .from('lessons')
          .select('id')
          .eq('module_id', moduleId)
          .eq('lesson_number', int.parse(widget.lessonNumber))
          .single();

      if (lessonResponse == null) return;

      final lessonId = lessonResponse['id'] as String;

      // Сохраняем прогресс
      await _supabase
          .from('user_progress')
          .upsert({
        'user_id': user.id,
        'lesson_id': lessonId,
        'completed': true,
        'completed_at': DateTime.now().toIso8601String(),
        'score': 100,
      });

    } catch (e) {
      print('Error saving lesson progress: $e');
    }
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedAnswer = _userAnswers[_currentQuestionIndex];
        _showResult = _selectedAnswer != null;
        if (_showResult) {
          _isCorrect = _selectedAnswer == _questions[_currentQuestionIndex]['correctAnswer'];
        } else {
          _isCorrect = false;
        }
      });
    }
  }

  void _selectQuestion(int index) {
    setState(() {
      _currentQuestionIndex = index;
      _selectedAnswer = _userAnswers[index];
      _showResult = _selectedAnswer != null;
      if (_showResult) {
        _isCorrect = _selectedAnswer == _questions[index]['correctAnswer'];
      } else {
        _isCorrect = false;
      }
    });
  }

  Future<void> _completeLesson() async {
    print('Completing lesson, correct words: ${_correctWords.length}');

    // Сохраняем слова в словарь перед завершением урока
    if (_correctWords.isNotEmpty) {
      await _saveWordsToDictionary();
    } else {
      print('No correct words to save');
    }

    // Сохраняем прогресс урока
    await _saveLessonProgress();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => ListLessonsScreen(
          moduleTitle: widget.moduleTitle,
          completedLesson: int.parse(widget.lessonNumber),
        ),
      ),
          (route) => route.isFirst,
    );
  }

  bool get _allQuestionsCompleted {
    return _completedQuestions.every((completed) => completed);
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = _questions[_currentQuestionIndex];
    final bool hasImage = currentQuestion.containsKey('image') && currentQuestion['image'] != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => ListLessonsScreen(moduleTitle: widget.moduleTitle),
              ),
                  (route) => route.isFirst,
            );
          },
        ),
        title: Text(
          'Урок №${widget.lessonNumber}',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                widget.lessonTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF55A8BF),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_questions.length, (index) {
                bool isCompleted = _completedQuestions[index];
                bool isCurrent = index == _currentQuestionIndex;
                bool hasAnswer = _userAnswers[index] != null;

                return GestureDetector(
                  onTap: () => _selectQuestion(index),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Colors.green
                          : (hasAnswer || isCurrent)
                          ? const Color(0xFF55A8BF)
                          : Colors.grey[300],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isCompleted
                            ? Colors.green
                            : (hasAnswer || isCurrent)
                            ? const Color(0xFF55A8BF)
                            : Colors.grey[400]!,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(Icons.check, color: Colors.white, size: 20)
                          : Text(
                        (index + 1).toString(),
                        style: TextStyle(
                          color: (hasAnswer || isCurrent) ? Colors.white : Colors.grey[600],
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),

            if (hasImage)
              Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        currentQuestion['image'],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Center(
                              child: Icon(Icons.photo, size: 50, color: Colors.grey),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),

            const Text(
              'Вставь подходящее по смыслу слово:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),

            Text(
              currentQuestion['question'],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),

            Column(
              children: _buildAnswerOptions(currentQuestion['options']),
            ),
            const SizedBox(height: 20),

            if (_showResult)
              Center(
                child: _buildResultSection(),
              ),

            const Spacer(),

            if (_showResult && _isCorrect)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Center(
                  child: Container(
                    width: _currentQuestionIndex == _questions.length - 1 ? 150 : 120,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: _currentQuestionIndex == _questions.length - 1
                          ? (_allQuestionsCompleted ? _completeLesson : null)
                          : _nextQuestion,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF55A8BF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        _currentQuestionIndex == _questions.length - 1 ? 'Завершить' : 'далее',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAnswerOptions(List<String> options) {
    List<Widget> optionWidgets = [];

    for (int i = 0; i < options.length; i += 2) {
      if (i + 1 < options.length) {
        // Две кнопки в строке
        optionWidgets.add(
          Row(
            children: [
              Expanded(
                child: _buildAnswerOption(options[i], i),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildAnswerOption(options[i + 1], i + 1),
              ),
            ],
          ),
        );
      } else {
        // Одна кнопка в строке (если нечетное количество)
        optionWidgets.add(
          _buildAnswerOption(options[i], i),
        );
      }

      // Добавляем отступ между строками, кроме последней
      if (i + 2 < options.length) {
        optionWidgets.add(const SizedBox(height: 10));
      }
    }

    return optionWidgets;
  }

  Widget _buildAnswerOption(String text, int index) {
    bool isSelected = _selectedAnswer == index;
    bool isCorrectAnswer = index == _questions[_currentQuestionIndex]['correctAnswer'];
    bool showAsCorrect = isSelected && _isCorrect;
    bool showAsIncorrect = isSelected && !_isCorrect;
    bool isButtonEnabled = !(_showResult && _isCorrect);

    Color backgroundColor;
    Color textColor;
    Color borderColor;

    if (showAsCorrect) {
      backgroundColor = Colors.green;
      textColor = Colors.white;
      borderColor = Colors.transparent;
    } else if (showAsIncorrect) {
      backgroundColor = Colors.red;
      textColor = Colors.white;
      borderColor = Colors.transparent;
    } else {
      backgroundColor = Colors.white;
      textColor = Colors.black;
      borderColor = Colors.grey[300]!;
    }

    return GestureDetector(
      onTap: isButtonEnabled ? () => _checkAnswer(index) : null,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultSection() {
    return Column(
      children: [
        Text(
          _isCorrect ? 'Верно!' : 'Неверно!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _isCorrect ? Colors.green : Colors.red,
          ),
        ),
        const SizedBox(height: 10),
        if (_isCorrect)
          Text(
            _questions[_currentQuestionIndex]['translation'],
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: 10),
      ],
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}