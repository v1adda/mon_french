import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile.dart';
import 'list_lessons.dart';

class BlocksScreen extends StatefulWidget {
  final int level;

  const BlocksScreen({Key? key, required this.level}) : super(key: key);

  @override
  State<BlocksScreen> createState() => _BlocksScreenState();
}

class _BlocksScreenState extends State<BlocksScreen> {
  int _currentIndex = 0;
  final SupabaseClient _supabase = Supabase.instance.client;
  Map<String, dynamic>? _userData;

  // Массив с данными модулей
  final List<Map<String, dynamic>> _modules = [
    {
      'title': 'WEDNESDAY',
      'image': 'assets/images/wednesday.png',
    },
    {
      'title': 'СУМЕРКИ',
      'image': 'assets/images/twilight.png',
    },
    {
      'title': 'ШРЕК',
      'image': 'assets/images/shrek.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final response = await _supabase
            .from('users')
            .select()
            .eq('id', user.id)
            .single();

        setState(() {
          _userData = response;
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
    }
  }

  String _getLevelText(int level) {
    switch (level) {
      case 0:
        return 'Новичок';
      case 1:
        return 'Средний уровень';
      case 2:
        return 'Продвинутый';
      default:
        return 'Не выбран';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text(
                'Отлично!',
                style: TextStyle(
                  fontSize: 24,
                  color: Color(0xFF55A8BF),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Ваш уровень: ${_getLevelText(widget.level)}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Теперь выбирай модуль по своему любимому фильму или сериалу!',
                style: TextStyle(
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Expanded(
                child: ListView(
                  children: _modules.map((module) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _buildModuleButton(
                        module['title'],
                        module['image'],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 0) {
            // Уже на главной, ничего не делаем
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

  Widget _buildModuleButton(String title, String imagePath) {
    bool isWednesday = title == 'WEDNESDAY';

    return Container(
      width: double.infinity,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(70),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Полупрозрачная картинка на фоне
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(70),
              child: Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: _getFallbackColor(title),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.movie,
                          size: 50,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          // Затемнение для картинки
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(70),
                color: Colors.black.withOpacity(0.3),
              ),
            ),
          ),
          // Текст поверх картинки
          Positioned.fill(
            child: Center(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 8,
                      color: Colors.black,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Кнопка поверх всего
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(70),
              child: InkWell(
                borderRadius: BorderRadius.circular(70),
                onTap: isWednesday ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ListLessonsScreen(
                        moduleTitle: title,
                      ),
                    ),
                  );
                } : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Метод для получения цвета заглушки в зависимости от названия
  Color _getFallbackColor(String title) {
    switch (title) {
      case 'WEDNESDAY':
        return Colors.purple.withOpacity(0.7);
      case 'СУМЕРКИ':
        return Colors.blue.withOpacity(0.7);
      case 'ШРЕК':
        return Colors.green.withOpacity(0.7);
      default:
        return Colors.grey.withOpacity(0.7);
    }
  }
}