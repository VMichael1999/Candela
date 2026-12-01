import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../app/di.dart';
import '../../../app/theme.dart';
import '../../../domain/repositories/catalog_repository.dart';
import '../../../shared/icons/cd_icon.dart';
import '../../../shared/widgets/cd_bottom_tabs.dart';
import '../../../shared/widgets/cd_burger_art.dart';
import '../../../shared/widgets/cd_button.dart';
import '../../../shared/widgets/cd_nav_bar.dart';
import '../../../shared/widgets/cd_price.dart';
import '../../detail/presentation/burger_detail_cubit.dart';
import 'favorites_cubit.dart';

/// Pantalla `#s-favs`: lista de hamburguesas favoritas (por defecto Doble Brasa y Criolla).
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cd = context.cd;
    final catalog = getIt<CatalogRepository>();

    return Scaffold(
      backgroundColor: cd.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                const CdNavBar(title: 'Favoritos'),
                Expanded(
                  child: BlocBuilder<FavoritesCubit, List<String>>(
                    builder: (context, favIds) {
                      if (favIds.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CdIcon('i-heart', size: 72, color: cd.ink3),
                                const SizedBox(height: 14),
                                Text(
                                  'Sin favoritos',
                                  style: cd.style(19, FontWeight.w700),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Toca el corazón en cualquier hamburguesa.',
                                  textAlign: TextAlign.center,
                                  style:
                                      cd.style(13.5, FontWeight.w400, cd.ink2),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      final products = favIds
                          .map((id) => catalog.getProductById(id))
                          .toList();

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(22, 0, 22, 130),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final m = products[index];
                          return Container(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: cd.line),
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 66,
                                  height: 62,
                                  child: CdBurgerArt(
                                    product: m,
                                    patties: m.basePatties,
                                  ),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.name,
                                        style: cd.style(14.5, FontWeight.w600),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        m.subtitle,
                                        style: cd.style(
                                          11.5,
                                          FontWeight.w400,
                                          cd.ink2,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      CdPrice(amount: m.price),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                CdRoundButton(
                                  icon: 'i-heart',
                                  active: true,
                                  semanticLabel: 'Quitar de favoritos',
                                  onTap: () => context
                                      .read<FavoritesCubit>()
                                      .remove(m.id),
                                ),
                                const SizedBox(width: 10),
                                CdRoundButton(
                                  icon: 'i-chev',
                                  semanticLabel: 'Ver ${m.name}',
                                  onTap: () {
                                    context
                                        .read<BurgerDetailCubit>()
                                        .openProduct(m.id);
                                    context.push('/det/${m.id}');
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 26,
            child: CdBottomTabs(currentTabId: 'favs'),
          ),
        ],
      ),
    );
  }
}
