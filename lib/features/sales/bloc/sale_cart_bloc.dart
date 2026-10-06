import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cache/cache_helper.dart';
import '../../../core/cache/pref_keys.dart';
import '../../../core/utils/common_methods.dart';
import '../models/sale_models.dart';

abstract class CartEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddToCart extends CartEvent {
  final SaleProduct product;
  AddToCart(this.product);
  @override
  List<Object?> get props => [product.id];
}

class RemoveFromCart extends CartEvent {
  final String productId;
  RemoveFromCart(this.productId);
  @override
  List<Object?> get props => [productId];
}

class IncrementQty extends CartEvent {
  final String productId;
  IncrementQty(this.productId);
  @override
  List<Object?> get props => [productId];
}

class DecrementQty extends CartEvent {
  final String productId;
  DecrementQty(this.productId);
  @override
  List<Object?> get props => [productId];
}

class ClearCart extends CartEvent {}

class CartState extends Equatable {
  final List<CartItem> items;
  const CartState({this.items = const []});

  int get totalItems => items.fold(0, (sum, i) => sum + i.qty);
  int get sellingPrice => items.fold(0, (sum, i) => sum + i.total);
  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  String get formattedSellingPrice =>
      '₹${CommonMethods.formatIndianAmount(sellingPrice)}';

  CartItem? itemById(String id) {
    try {
      return items.firstWhere((i) => i.product.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [items];
}

class SaleCartBloc extends Bloc<CartEvent, CartState> {
  SaleCartBloc() : super(CartState(items: _readPersisted())) {
    on<AddToCart>(_onAdd);
    on<RemoveFromCart>(_onRemove);
    on<IncrementQty>(_onIncrement);
    on<DecrementQty>(_onDecrement);
    on<ClearCart>(_onClear);
  }


  /// Restores the last cart from local storage so items survive app restarts.
  static List<CartItem> _readPersisted() {
    try {
      final raw = CacheHelper.getString(PrefKeys.saleCart);
      if (raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Persists every cart mutation to local storage (fire-and-forget).
  void _persist(List<CartItem> items) {
    try {
      final encoded = jsonEncode(items.map((i) => i.toJson()).toList());
      CacheHelper.setString(PrefKeys.saleCart, encoded);
    } catch (_) {}
  }

  void _onClear(ClearCart event, Emitter<CartState> emit) {
    _persist(const []);
    emit(const CartState());
  }

  @override
  void onChange(Change<CartState> change) {
    super.onChange(change);
    _persist(change.nextState.items);
  }

  void _onAdd(AddToCart e, Emitter<CartState> emit) {
    final existing = state.itemById(e.product.id);
    if (existing != null) {
      final updated = state.items.map((i) {
        if (i.product.id == e.product.id) {
          return CartItem(product: i.product, qty: i.qty + 1);
        }
        return i;
      }).toList();
      emit(CartState(items: updated));
    } else {
      emit(
        CartState(
          items: [
            ...state.items,
            CartItem(product: e.product),
          ],
        ),
      );
    }
  }

  void _onRemove(RemoveFromCart e, Emitter<CartState> emit) {
    emit(
      CartState(
        items: state.items.where((i) => i.product.id != e.productId).toList(),
      ),
    );
  }

  void _onIncrement(IncrementQty e, Emitter<CartState> emit) {
    final updated = state.items.map((i) {
      if (i.product.id == e.productId) {
        return CartItem(product: i.product, qty: i.qty + 1);
      }
      return i;
    }).toList();
    emit(CartState(items: updated));
  }

  void _onDecrement(DecrementQty e, Emitter<CartState> emit) {
    final item = state.itemById(e.productId);
    if (item == null) return;
    if (item.qty <= 1) {
      _onRemove(RemoveFromCart(e.productId), emit);
      return;
    }
    final updated = state.items.map((i) {
      if (i.product.id == e.productId) {
        return CartItem(product: i.product, qty: i.qty - 1);
      }
      return i;
    }).toList();
    emit(CartState(items: updated));
  }
}
