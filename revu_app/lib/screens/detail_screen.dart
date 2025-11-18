import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'dart:io';
import '../models/content.dart';
import '../models/review.dart';
import '../services/database_helper.dart';
import 'package:intl/intl.dart';

class DetailScreen extends StatefulWidget {
  final Content content;

  const DetailScreen({Key? key, required this.content}) : super(key: key);

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  Review? _review;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReview();
  }

  Future<void> _loadReview() async {
    final review = await _dbHelper.getReviewByContentId(widget.content.id!);
    setState(() {
      _review = review;
      _isLoading = false;
    });
  }

  // 삭제 확인 다이얼로그
  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('삭제 확인'),
        content: const Text('이 콘텐츠와 리뷰를 삭제하시겠습니까?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('삭제'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _dbHelper.deleteContent(widget.content.id!);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('삭제되었습니다')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('상세보기'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 포스터 이미지
            Container(
              height: 400,
              color: Colors.grey[300],
              child: widget.content.imagePath != null
                  ? Image.file(
                File(widget.content.imagePath!),
                fit: BoxFit.cover,
              )
                  : const Center(
                child: Icon(Icons.image, size: 100, color: Colors.grey),
              ),
            ),
            // 콘텐츠 정보
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 제목
                  Text(
                    widget.content.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // 카테고리
                  Chip(
                    label: Text(
                      widget.content.category == 'movie' ? '영화' : '책',
                    ),
                    backgroundColor: widget.content.category == 'movie'
                        ? Colors.blue[100]
                        : Colors.green[100],
                  ),
                  const SizedBox(height: 24),
                  // 리뷰 정보
                  if (_review != null) ...[
                    // 별점
                    Row(
                      children: [
                        const Text(
                          '별점',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 16),
                        RatingBarIndicator(
                          rating: _review!.rating,
                          itemBuilder: (context, index) => const Icon(
                            Icons.star,
                            color: Colors.amber,
                          ),
                          itemCount: 5,
                          itemSize: 30.0,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_review!.rating.toStringAsFixed(1)}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // 관람일
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('yyyy년 MM월 dd일')
                              .format(_review!.watchedAt),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 40),
                    // 감상평
                    const Text(
                      '감상평',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _review!.comment,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),
                    // 인상 깊은 문장
                    if (_review!.memorableQuote != null &&
                        _review!.memorableQuote!.isNotEmpty) ...[
                      const Divider(height: 40),
                      const Text(
                        '인상 깊은 문장',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue[200]!),
                        ),
                        child: Text(
                          '"${_review!.memorableQuote}"',
                          style: TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: Colors.blue[900],
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ] else
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text(
                          '리뷰가 없습니다',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 16,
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
    );
  }
}