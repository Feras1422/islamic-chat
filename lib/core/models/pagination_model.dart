import 'package:equatable/equatable.dart';

class PaginationInfo extends Equatable {
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;

  const PaginationInfo({
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  bool get hasNextPage => page < totalPages;
  bool get hasPreviousPage => page > 1;
  int get currentItemCount => (page - 1) * pageSize;
  int get remainingCount => totalCount - currentItemCount;

  @override
  List<Object?> get props => [page, pageSize, totalCount, totalPages];

  @override
  String toString() =>
      'PaginationInfo(page: $page, pageSize: $pageSize, totalCount: $totalCount, hasNextPage: $hasNextPage)';
}

class PaginatedResponse<T> extends Equatable {
  final List<T> data;
  final PaginationInfo pagination;

  const PaginatedResponse({
    required this.data,
    required this.pagination,
  });

  @override
  List<Object?> get props => [data, pagination];
}










