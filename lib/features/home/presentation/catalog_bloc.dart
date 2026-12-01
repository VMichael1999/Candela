import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/models/burger_product.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../domain/use_cases/filter_menu_use_case.dart';

class CatalogState extends Equatable {
  const CatalogState({
    required this.categories,
    required this.allProducts,
    required this.filteredProducts,
    this.selectedCategoryId = 'todas',
    this.searchQuery = '',
    this.isSkeletonLoading = true,
  });

  final List<BurgerCategory> categories;
  final List<BurgerProduct> allProducts;
  final List<BurgerProduct> filteredProducts;
  final String selectedCategoryId;
  final String searchQuery;
  final bool isSkeletonLoading;

  CatalogState copyWith({
    List<BurgerCategory>? categories,
    List<BurgerProduct>? allProducts,
    List<BurgerProduct>? filteredProducts,
    String? selectedCategoryId,
    String? searchQuery,
    bool? isSkeletonLoading,
  }) {
    return CatalogState(
      categories: categories ?? this.categories,
      allProducts: allProducts ?? this.allProducts,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
      isSkeletonLoading: isSkeletonLoading ?? this.isSkeletonLoading,
    );
  }

  @override
  List<Object?> get props => [
        categories,
        allProducts,
        filteredProducts,
        selectedCategoryId,
        searchQuery,
        isSkeletonLoading,
      ];
}

sealed class CatalogEvent extends Equatable {
  const CatalogEvent();
  @override
  List<Object?> get props => [];
}

class CatalogStarted extends CatalogEvent {
  const CatalogStarted();
}

class CatalogSkeletonFinished extends CatalogEvent {
  const CatalogSkeletonFinished();
}

class CatalogCategorySelected extends CatalogEvent {
  const CatalogCategorySelected(this.categoryId);
  final String categoryId;

  @override
  List<Object?> get props => [categoryId];
}

class CatalogSearchChanged extends CatalogEvent {
  const CatalogSearchChanged(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc({
    required CatalogRepository catalogRepository,
    required FilterMenuUseCase filterMenuUseCase,
    this.skeletonDuration = const Duration(milliseconds: 900),
  })  : _filterMenu = filterMenuUseCase,
        super(
          CatalogState(
            categories: catalogRepository.getCategories(),
            allProducts: catalogRepository.getMenu(),
            filteredProducts: catalogRepository.getMenu(),
            selectedCategoryId: 'todas',
            searchQuery: '',
            isSkeletonLoading: skeletonDuration != Duration.zero,
          ),
        ) {
    on<CatalogStarted>(_onStarted);
    on<CatalogSkeletonFinished>(_onSkeletonFinished);
    on<CatalogCategorySelected>(_onCategorySelected);
    on<CatalogSearchChanged>(_onSearchChanged);
  }

  final FilterMenuUseCase _filterMenu;
  final Duration skeletonDuration;
  Timer? _skeletonTimer;
  bool _hasLoadedOnce = false;

  void _onStarted(CatalogStarted event, Emitter<CatalogState> emit) {
    if (_hasLoadedOnce) {
      emit(state.copyWith(isSkeletonLoading: false));
      return;
    }
    _skeletonTimer?.cancel();
    if (skeletonDuration == Duration.zero) {
      _hasLoadedOnce = true;
      emit(state.copyWith(isSkeletonLoading: false));
      return;
    }
    _skeletonTimer = Timer(skeletonDuration, () {
      if (!isClosed) {
        add(const CatalogSkeletonFinished());
      }
    });
  }

  void _onSkeletonFinished(
    CatalogSkeletonFinished event,
    Emitter<CatalogState> emit,
  ) {
    _hasLoadedOnce = true;
    emit(state.copyWith(isSkeletonLoading: false));
  }

  void _onCategorySelected(
    CatalogCategorySelected event,
    Emitter<CatalogState> emit,
  ) {
    final filtered = _filterMenu(
      categoryId: event.categoryId,
      query: state.searchQuery,
    );
    emit(
      state.copyWith(
        selectedCategoryId: event.categoryId,
        filteredProducts: filtered,
      ),
    );
  }

  void _onSearchChanged(
    CatalogSearchChanged event,
    Emitter<CatalogState> emit,
  ) {
    final filtered = _filterMenu(
      categoryId: state.selectedCategoryId,
      query: event.query,
    );
    emit(
      state.copyWith(
        searchQuery: event.query,
        filteredProducts: filtered,
      ),
    );
  }

  @override
  Future<void> close() {
    _skeletonTimer?.cancel();
    return super.close();
  }
}
