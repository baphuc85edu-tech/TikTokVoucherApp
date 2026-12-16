import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/voucher_model.dart';
import '../../data/repositories/voucher_repository.dart';

// Repository Provider
final voucherRepositoryProvider = Provider<VoucherRepository>((ref) {
  return VoucherRepository();
});

// Voucher State Notifier for main feed
class VoucherNotifier extends StateNotifier<AsyncValue<List<VoucherModel>>> {
  final VoucherRepository _repository;

  VoucherNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadVouchers();
  }

  Future<void> loadVouchers() async {
    state = const AsyncValue.loading();
    try {
      List<VoucherModel> vouchers;
      try {
        vouchers = await _repository.fetchVouchersFromApi();
      } catch (_) {
        vouchers = _repository.getMockVouchers();
      }
      state = AsyncValue.data(vouchers);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refreshVouchers() async {
    await loadVouchers();
  }
}

final voucherProvider = StateNotifierProvider<VoucherNotifier, AsyncValue<List<VoucherModel>>>((ref) {
  final repo = ref.watch(voucherRepositoryProvider);
  return VoucherNotifier(repo);
});

// Search and Filter Providers
final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String>((ref) => AppConstants.categoryAll);

// Filtered Vouchers Provider
final filteredVouchersProvider = Provider<AsyncValue<List<VoucherModel>>>((ref) {
  final vouchersAsync = ref.watch(voucherProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  final category = ref.watch(selectedCategoryProvider);

  return vouchersAsync.whenData((vouchers) {
    return vouchers.where((voucher) {
      final matchesCategory = category == AppConstants.categoryAll || voucher.category == category;
      final matchesQuery = query.isEmpty ||
          voucher.code.toLowerCase().contains(query) ||
          voucher.title.toLowerCase().contains(query) ||
          voucher.discountText.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  });
});

// Saved Vouchers Notifier
class SavedVouchersNotifier extends StateNotifier<AsyncValue<List<VoucherModel>>> {
  final VoucherRepository _repository;

  SavedVouchersNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadSavedVouchers();
  }

  Future<void> loadSavedVouchers() async {
    state = const AsyncValue.loading();
    try {
      final saved = await _repository.getSavedVouchers();
      state = AsyncValue.data(saved);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleSave(VoucherModel voucher) async {
    final currentSaved = state.value ?? [];
    final exists = currentSaved.any((v) => v.id == voucher.id);
    if (exists) {
      await _repository.removeSavedVoucher(voucher.id);
    } else {
      await _repository.saveVoucherLocally(voucher);
    }
    await loadSavedVouchers();
  }

  bool isSaved(String voucherId) {
    final currentSaved = state.value ?? [];
    return currentSaved.any((v) => v.id == voucherId);
  }
}

final savedVouchersProvider = StateNotifierProvider<SavedVouchersNotifier, AsyncValue<List<VoucherModel>>>((ref) {
  final repo = ref.watch(voucherRepositoryProvider);
  return SavedVouchersNotifier(repo);
});
