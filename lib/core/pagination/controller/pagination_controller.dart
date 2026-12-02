import 'package:get/get.dart';

abstract class PaginatedController<T> extends GetxController {
  var items = <T>[].obs;
  var isLoading = false.obs;      // For initial loading & refresh
  var isPaging = false.obs;       // For loading next pages
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  var totalItems = 0.obs;
  var isRefreshing = false.obs;

  Future<List<T>> fetchItems(int page);

  Future<void> loadInitial() async {
    currentPage.value = 1;
    items.clear();
    await _loadPage(page: 1);
  }

  DateTime? _lastLoadMoreTime;

  Future<void> loadMore() async {
    final now = DateTime.now();
    if (_lastLoadMoreTime != null &&
        now.difference(_lastLoadMoreTime!).inMilliseconds < 500) {
      return;
    }
    if (currentPage.value < totalPages.value &&
        !isPaging.value &&
        !isLoading.value &&
        !isRefreshing.value) {
      _lastLoadMoreTime = now;
      print(
        "Pagination: loadMore called. Current page: ${currentPage.value}, Total pages: ${totalPages.value}",
      );
      currentPage.value += 1;
      await _loadPage(page: currentPage.value);
    }
  }

  Future<void> loadPrevious() async {
    if (currentPage.value > 1 &&
        !isPaging.value &&
        !isLoading.value &&
        !isRefreshing.value) {
      currentPage.value -= 1;
      await _loadPage(page: currentPage.value);
    }
  }

  Future<void> goToPage(int page) async {
    if (page >= 1 &&
        page <= totalPages.value &&
        !isPaging.value &&
        !isLoading.value &&
        !isRefreshing.value) {
      currentPage.value = page;
      await _loadPage(page: page);
    }
  }

  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      currentPage.value = 1;
      items.clear();
      await _loadPage(page: 1);
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> _loadPage({required int page}) async {
    print("Pagination: _loadPage called for page $page");

    if (page == 1) {
      isLoading.value = true;
    } else {
      isPaging.value = true;
    }

    try {
      final newItems = await fetchItems(page);
      if (page == 1) {
        items.assignAll(newItems);
      } else {
        items.addAll(newItems);
      }
    } catch (e, stackTrace) {
      print("Pagination: Error loading page $page: $e");
    } finally {
      if (page == 1) {
        isLoading.value = false;
      } else {
        isPaging.value = false;
      }
    }
  }

  /// Reset all pagination state (used during account switching / logout)
  void resetPagination() {
    items.clear();
    isLoading.value = false;
    isPaging.value = false;
    isRefreshing.value = false;
    currentPage.value = 1;
    totalPages.value = 1;
    totalItems.value = 0;
  }
}
