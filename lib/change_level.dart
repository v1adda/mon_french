import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_screen.dart'; // Добавляем импорт

class ChangeLevelScreen extends StatefulWidget {
  final bool isFirstTime;
  final String? userEmail;
  final String? userName;
  final String? userId;

  const ChangeLevelScreen({
    Key? key,
    required this.isFirstTime,
    this.userEmail,
    this.userName,
    this.userId,
  }) : super(key: key);

  @override
  _ChangeLevelScreenState createState() => _ChangeLevelScreenState();
}

class _ChangeLevelScreenState extends State<ChangeLevelScreen> {
  int? _selectedLevel;
  final SupabaseClient _supabase = Supabase.instance.client;
  bool _isLoading = false;
  bool _registrationComplete = false;

  final List<String> _levels = [
    'Новичок (впервые знакомлюсь с языком)',
    'Могу поддержать простейший диалог',
    'Я хорошо говорю на французском'
  ];

  Future<void> _saveLevel() async {
    if (_selectedLevel == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Если это регистрация, используем переданный userId
      // Если это изменение уровня из профиля, используем текущего пользователя
      final String userId;
      if (widget.userId != null) {
        userId = widget.userId!;
      } else {
        final user = _supabase.auth.currentUser;
        if (user == null) throw Exception('Пользователь не авторизован');
        userId = user.id;
      }

      // Обновляем уровень пользователя в базе данных
      await _supabase
          .from('users')
          .update({
        'level': _selectedLevel,
        'updated_at': DateTime.now().toIso8601String(),
      })
          .eq('id', userId);

      setState(() {
        _registrationComplete = true;
      });

    } catch (e) {
      print('Error saving level: $e');
      // Даже если ошибка, показываем сообщение о завершении
      setState(() {
        _registrationComplete = true;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToAuth() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => AuthScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_registrationComplete) {
      return _buildSuccessScreen();
    }

    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'MON FRENCH',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Привет ! Давай учиться вместе!',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 40),
              Text(
                widget.isFirstTime
                    ? 'Выбери свой уровень знания французского языка!'
                    : 'Измени свой уровень знания французского языка',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF55A8BF),
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 30),
              Expanded(
                child: ListView.builder(
                  itemCount: _levels.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Container(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _selectedLevel = index;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedLevel == index
                                ? Color(0xFFD1E6FF)
                                : Colors.white,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            _levels[index],
                            style: TextStyle(fontSize: 16),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 30),
              Container(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _selectedLevel != null && !_isLoading ? _saveLevel : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF55A8BF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : Text(
                    'СОХРАНИТЬ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessScreen() {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'MON FRENCH',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Привет ! Давай учиться вместе!',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 40),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 80,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Регистрация завершена!',
                      style: TextStyle(
                        fontSize: 20,
                        color: Color(0xFF55A8BF),
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'На вашу почту ${widget.userEmail ?? ''} отправлено письмо с подтверждением.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Подтвердите email, затем войдите в приложение.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 30),
                    Container(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _navigateToAuth,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF55A8BF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'ПЕРЕЙТИ К ВХОДУ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}