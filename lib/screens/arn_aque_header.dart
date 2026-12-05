import 'package:material_ui/material_ui.dart';

class ArnAqueHeader extends StatelessWidget implements PreferredSizeWidget {
  const ArnAqueHeader({super.key, this.pageTitle, this.actions});

  final String? pageTitle;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(65);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      centerTitle: false,
      titleSpacing: 16,
      title: ArnAqueTitle(pageTitle: pageTitle),
      actions: actions,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: Color(0xFFE1DBD6)),
      ),
    );
  }
}

class ArnAqueTitle extends StatelessWidget {
  const ArnAqueTitle({super.key, this.pageTitle});

  final String? pageTitle;

  @override
  Widget build(BuildContext context) {
    final title = pageTitle;
    final colors = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ARN AQUE',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: title == null ? colors.onSurface : colors.primary,
            fontSize: title == null ? 20 : 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        if (title != null) ...[
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
        ],
      ],
    );
  }
}
