import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../models/content.dart';
import 'category_select_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  List<Content> _contents = [];
  String _selectedCategory = 'all'; // 'all', 'movie', 'book'

  @override
  void initState() {
    super.initState();
    _loadContents();
  }

  // 콘텐츠 불러오기
  Future<void> _loadContents() async {
    final contents = await _dbHelper.getAllContents();
    setState(() {
      _contents = contents;
    });
  }

  // 필터링된 콘텐츠
  List<Content> get _filteredContents {
    if (_selectedCategory == 'all') {
      return _contents;
    }
    return _contents.where((c) => c.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Revu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // 설정 화면 (나중에 구현)
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 카테고리 필터
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                _buildCategoryChip('전체', 'all'),
                const SizedBox(width: 8),
                _buildCategoryChip('영화', 'movie'),
                const SizedBox(width: 8),
                _buildCategoryChip('책', 'book'),
              ],
            ),
          ),
          // 콘텐츠 목록
          Expanded(
            child: _filteredContents.isEmpty
                ? const Center(
              child: Text(
                '등록된 콘텐츠가 없습니다.\n+ 버튼을 눌러 추가해보세요!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            )
                : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _filteredContents.length,
              itemBuilder: (context, index) {
                final content = _filteredContents[index];
                return _buildContentCard(content);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // 콘텐츠 추가 화면으로 이동
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CategorySelectScreen(),
            ),
          );
          _loadContents(); // 돌아온 후 새로고침
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // 카테고리 칩 위젯
  Widget _buildCategoryChip(String label, String value) {
    final isSelected = _selectedCategory == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = value;
        });
      },
      child: Chip(
        label: Text(label),
        backgroundColor: isSelected ? Colors.blue : Colors.grey[200],
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
        ),
      ),
    );
  }

  // 콘텐츠 카드 위젯
  Widget _buildContentCard(Content content) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailScreen(content: content),
          ),
        );
        _loadContents();
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지 영역
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: content.imagePath != null
                    ? ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: Image.network(
                    content.imagePath!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(Icons.image, size: 50),
                      );
                    },
                  ),
                )
                    : const Center(
                  child: Icon(Icons.image, size: 50, color: Colors.grey),
                ),
              ),
            ),
            // 제목 및 카테고리
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    content.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    content.category == 'movie' ? '영화' : '책',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}