/// A successful answer from the API.
class ApiResponse {
  const ApiResponse({this.data, this.total});

  final dynamic data;

  /// How many results there are in all pages. Only for lists.
  final int? total;
}
