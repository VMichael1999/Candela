import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../../domain/repositories/user_repository.dart';

class FavoritesCubit extends HydratedCubit<List<String>> {
  FavoritesCubit(UserRepository userRepository)
      : super(List<String>.from(userRepository.getDefaultFavorites()));

  bool isFavorite(String productId) => state.contains(productId);

  /// Alterna favorito y devuelve `true` si fue agregado o `false` si fue quitado.
  bool toggle(String productId) {
    final next = List<String>.from(state);
    if (next.contains(productId)) {
      next.remove(productId);
      emit(next);
      return false;
    } else {
      next.add(productId);
      emit(next);
      return true;
    }
  }

  void remove(String productId) {
    if (!state.contains(productId)) return;
    final next = List<String>.from(state)..remove(productId);
    emit(next);
  }

  @override
  List<String>? fromJson(Map<String, dynamic> json) {
    final list = json['favs'] as List?;
    if (list == null) return null;
    return list.map((e) => e.toString()).toList();
  }

  @override
  Map<String, dynamic>? toJson(List<String> state) => {
        'favs': state,
      };
}
