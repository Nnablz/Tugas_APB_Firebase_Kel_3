import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/quest.dart';
import '../models/user_stats.dart';
import '../models/shop_item.dart';

class HiveInitWrapper extends StatefulWidget {
  final User user;
  final Widget child;

  const HiveInitWrapper({super.key, required this.user, required this.child});

  @override
  State<HiveInitWrapper> createState() => _HiveInitWrapperState();
}

class _HiveInitWrapperState extends State<HiveInitWrapper> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initHiveBoxes();
  }

  Future<void> _initHiveBoxes() async {
    final uid = widget.user.uid;
    
    await Hive.openBox<UserStats>('userStats_$uid');
    await Hive.openBox<Quest>('quests_$uid');
    await Hive.openBox<ShopItem>('shopItems_$uid');
    
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  void didUpdateWidget(covariant HiveInitWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      setState(() {
        _isInitialized = false;
      });
      _initHiveBoxes();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        backgroundColor: const Color(0xFF121212),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(color: Colors.tealAccent),
              SizedBox(height: 24),
              Text('Unlocking your archives...', style: TextStyle(color: Colors.white70, fontSize: 16)),
            ],
          ),
        ),
      );
    }
    
    return widget.child;
  }
}
