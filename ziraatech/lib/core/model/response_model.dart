class ResponseModel<T> {
  String message;
  T? data;
  ResponseModel({required this.message, this.data});
}
