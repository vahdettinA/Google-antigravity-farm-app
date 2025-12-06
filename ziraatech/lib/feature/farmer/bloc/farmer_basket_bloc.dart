// basket_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_basket_event.dart';
import 'package:ziraatech/feature/farmer/bloc/farmer_basket_state.dart';
import 'package:ziraatech/core/service/supabase_farmer_service.dart';

class BasketBloc extends Bloc<BasketEvent, BasketState> {
  final String farmerId;

  BasketBloc(this.farmerId) : super(const BasketState()) {
    on<LoadBasket>((event, emit) async {
      emit(state.copyWith(loading: true));
      final basket = await SupabaseFarmerService().fetchBasket(event.farmerId);
      emit(state.copyWith(items: basket, loading: false));
    });

    on<IncrementQuantity>((event, emit) async {
      final newItems = state.items
          .map(
            (item) => {
              ...item,
              // nested map clone:
              "product_id": item["product_id"],
            },
          )
          .toList();

      newItems[event.index]["quantity"] = newItems[event.index]["quantity"] + 1;

      emit(state.copyWith(items: newItems));

      await SupabaseFarmerService().updateBasket(
        newItems[event.index]["quantity"],
        farmerId,
        newItems[event.index]["product_id"]["id"],
      );
    });

    on<DecrementQuantity>((event, emit) async {
      final newItems = state.items
          .map((item) => {...item, "product_id": item["product_id"]})
          .toList();

      if (newItems[event.index]["quantity"] > 1) {
        newItems[event.index]["quantity"] =
            newItems[event.index]["quantity"] - 1;

        emit(state.copyWith(items: newItems));

        await SupabaseFarmerService().updateBasket(
          newItems[event.index]["quantity"],
          farmerId,
          newItems[event.index]["product_id"]["id"],
        );
      } else {
        add(RemoveItem(event.index));
      }
    });

    on<RemoveItem>((event, emit) async {
      final newItems = state.items
          .map((item) => {...item, "product_id": item["product_id"]})
          .toList();

      final productId = newItems[event.index]["product_id"]["id"];

      newItems.removeAt(event.index);

      emit(state.copyWith(items: newItems));

      await SupabaseFarmerService().deleteBasket(farmerId, productId);
    });
  }
}
