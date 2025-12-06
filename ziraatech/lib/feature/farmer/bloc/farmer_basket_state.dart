// basket_state.dart
import 'package:equatable/equatable.dart';

class BasketState extends Equatable {
  final List<Map<String, dynamic>> items;
  final bool loading;

  const BasketState({this.items = const [], this.loading = false});

  BasketState copyWith({List<Map<String, dynamic>>? items, bool? loading}) {
    return BasketState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [items, loading];
}
