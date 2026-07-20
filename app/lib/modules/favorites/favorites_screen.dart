import 'package:app/app/routes.dart';
import 'package:app/core/favorites_store.dart';
import 'package:app/core/models/article.dart';
import 'package:app/core/models/favorite_article.dart';
import 'package:flutter/material.dart';

class FavoritesScreen extends StatelessWidget {
  final VoidCallback onMenuTap;

  const FavoritesScreen({super.key, required this.onMenuTap});

  Future<void> _openArticle(BuildContext context, Article article) async {
    debugPrint('[Favorites] push ${AppRoutes.article} id=${article.id}');
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.article, arguments: article);
    debugPrint('[Favorites] back from ${AppRoutes.article}');
  }

  Future<void> _editNote(BuildContext context, FavoriteArticle fav) async {
    final controller = TextEditingController(text: fav.note);
    final String? result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Anotação'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Escreva uma nota sobre esta notícia...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (result != null) {
      await favoritesStore.updateNote(fav.id, result);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Anotação atualizada')));
      }
    }
  }

  Future<void> _remove(BuildContext context, FavoriteArticle fav) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover favorito'),
        content: Text('Remover "${fav.title}" dos favoritos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await favoritesStore.remove(fav.id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Removido dos favoritos')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Menu',
          onPressed: onMenuTap,
        ),
      ),
      body: ListenableBuilder(
        listenable: favoritesStore,
        builder: (context, _) {
          final favorites = favoritesStore.items;
          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nenhuma notícia salva ainda',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(10),
            itemCount: favorites.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final fav = favorites[index];
              return _FavoriteCard(
                favorite: fav,
                onTap: () => _openArticle(context, fav.toArticle()),
                onEditNote: () => _editNote(context, fav),
                onRemove: () => _remove(context, fav),
              );
            },
          );
        },
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final FavoriteArticle favorite;
  final VoidCallback onTap;
  final VoidCallback onEditNote;
  final VoidCallback onRemove;

  const _FavoriteCard({
    required this.favorite,
    required this.onTap,
    required this.onEditNote,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                favorite.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${favorite.author} • ${favorite.postedAt}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              if (favorite.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.sticky_note_2_outlined,
                        size: 16,
                        color: Colors.deepPurple.shade300,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          favorite.note,
                          style: const TextStyle(fontSize: 13, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: onEditNote,
                    icon: const Icon(Icons.edit_note, size: 20),
                    label: Text(
                      favorite.note.isEmpty ? 'Anotar' : 'Editar nota',
                    ),
                  ),
                  IconButton(
                    onPressed: onRemove,
                    icon: const Icon(Icons.delete_outline),
                    color: Colors.red.shade400,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Remover',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
