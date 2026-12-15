import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/theme/theme.dart";

import "bible_book_tile.dart";

/// 구약 또는 신약 책 이름 칸 3열. [selectedId] 책은 primary 면으로 칠한다.
class BibleBookGrid extends StatelessWidget {
  const BibleBookGrid({
    super.key,
    required this.books,
    required this.selectedId,
    required this.onTap,
  });

  final List<BibleBook> books;

  final int? selectedId;

  final void Function(BibleBook book) onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 52,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
      ),
      itemCount: books.length,
      itemBuilder: (_, i) => BibleBookTile(
        name: books[i].name,
        selected: books[i].id == selectedId,
        onTap: () => onTap(books[i]),
      ),
    );
  }
}
