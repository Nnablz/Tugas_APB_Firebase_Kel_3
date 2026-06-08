import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/shop_item.dart';
import '../services/auth_service.dart';

class ShopNotifier extends Notifier<List<ShopItem>> {
  String? _uid;

  @override
  List<ShopItem> build() {
    final user = ref.watch(authStateProvider).value;
    _uid = user?.uid;

    if (_uid == null) return [];

    var box = Hive.box<ShopItem>('shopItems_$_uid');
    return box.values.toList();
  }

  void addShopItem(ShopItem item) {
    if (_uid == null) return;
    state = [...state, item];
    var box = Hive.box<ShopItem>('shopItems_$_uid');
    box.add(item);
  }

  void removeShopItem(String id) {
    if (_uid == null) return;
    state = state.where((item) => item.id != id).toList();
    var box = Hive.box<ShopItem>('shopItems_$_uid');
    var key = box.keys.firstWhere((k) => box.get(k)?.id == id, orElse: () => null);
    if (key != null) {
      box.delete(key);
    }
  }
}

final shopProvider = NotifierProvider<ShopNotifier, List<ShopItem>>(() {
  return ShopNotifier();
});
