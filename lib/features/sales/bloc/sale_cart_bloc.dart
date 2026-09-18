import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

  String get formattedSellingPrice => '₹$sellingPrice';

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
  SaleCartBloc() : super(const CartState()) {
    on<AddToCart>(_onAdd);
    on<RemoveFromCart>(_onRemove);
    on<IncrementQty>(_onIncrement);
    on<DecrementQty>(_onDecrement);
    on<ClearCart>((_, emit) => emit(const CartState()));
  }

  static const maxQty = 20;

  void _onAdd(AddToCart e, Emitter<CartState> emit) {
    final existing = state.itemById(e.product.id);
    if (existing != null) {
      if (existing.qty >= maxQty) return;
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
      if (i.product.id == e.productId && i.qty < maxQty) {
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
