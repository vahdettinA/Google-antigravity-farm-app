// basket_event.dart
abstract class BasketEvent {}

class LoadBasket extends BasketEvent {
  final String farmerId;
  LoadBasket(this.farmerId);
}

class IncrementQuantity extends BasketEvent {
  final int index;
  IncrementQuantity(this.index);
}

class DecrementQuantity extends BasketEvent {
  final int index;
  DecrementQuantity(this.index);
}

class RemoveItem extends BasketEvent {
  final int index;
  RemoveItem(this.index);
}
