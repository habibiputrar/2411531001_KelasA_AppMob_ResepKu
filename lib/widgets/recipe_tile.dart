import 'package:resepku/widgets/storage_action.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku/models/recipe.dart';
import 'package:resepku/pages/detail_page.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/widgets/recipe_image.dart';
import 'package:resepku/widgets/recipe_hero.dart';

class RecipeTile extends StatelessWidget {
  const RecipeTile({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    // watch: widget ini ikut rebuild saat daftar favorit berubah
    final isFavorite = context.watch<FavoriteProvider>().isFavorite(recipe);

    return ListTile(
      leading: SizedBox(
        width: 56,
        height: 56,
        child: RecipeHero(
          recipeId: recipe.id,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: RecipeImage(url: recipe.image, cacheWidth: 168),
          ),
        ),
      ),
      title: Text(recipe.name),
      subtitle: Text(
        '${recipe.cuisine} • ${recipe.totalTimeMinutes} menit • ★ ${recipe.rating}',
      ),
      trailing: IconButton(
        tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            key: ValueKey(isFavorite),
            color: isFavorite ? Colors.red : null,
          ),
        ),
        // read: di dalam callback cukup "membaca", tidak perlu listen
        onPressed: () => storageAction(
          context,
          () => context.read<FavoriteProvider>().toggle(recipe),
        ),
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => DetailPage(recipe: recipe)),
      ),
    );
  }
}
