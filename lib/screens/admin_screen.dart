import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../data.dart';
import '../services/content_repo.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _editBanner([BannerItem? item]) async {
    final title = context.tr(item == null ? 'admin_add' : 'admin_edit');
    final result = await showModalBottomSheet<BannerItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorSheet(
        title: title,
        child: _BannerForm(initial: item),
      ),
    );
    if (result == null || !mounted) return;
    await contentRepo.saveBanner(result);
    if (!mounted) return;
    _snack(context.tr('admin_saved'));
  }

  Future<void> _editService([ServiceItem? item]) async {
    final title = context.tr(item == null ? 'admin_add' : 'admin_edit');
    final result = await showModalBottomSheet<ServiceItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorSheet(
        title: title,
        child: _ServiceForm(initial: item),
      ),
    );
    if (result == null || !mounted) return;
    await contentRepo.saveService(result);
    if (!mounted) return;
    _snack(context.tr('admin_saved'));
  }

  Future<void> _editBlog([BlogItem? item]) async {
    final title = context.tr(item == null ? 'admin_add' : 'admin_edit');
    final result = await showModalBottomSheet<BlogItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditorSheet(
        title: title,
        child: _BlogForm(initial: item),
      ),
    );
    if (result == null || !mounted) return;
    await contentRepo.saveBlog(result);
    if (!mounted) return;
    _snack(context.tr('admin_saved'));
  }

  Future<void> _delete(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: dialogContext.card,
        title: Text(
          context.tr('admin_delete_confirm'),
          style: TextStyle(color: dialogContext.textColor, fontSize: 17),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              context.tr('admin_cancel'),
              style: TextStyle(color: dialogContext.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'OK',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    if (_tab == 0) {
      await contentRepo.deleteBanner(id);
    } else if (_tab == 1) {
      await contentRepo.deleteService(id);
    } else {
      await contentRepo.deleteBlog(id);
    }
    if (!mounted) return;
    _snack(context.tr('admin_deleted'));
  }

  void _add() {
    if (_tab == 0) {
      _editBanner();
    } else if (_tab == 1) {
      _editService();
    } else {
      _editBlog();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: context.tr('admin_title'),
              onBack: () => Navigator.of(context).pop(),
              trailing: CircleIconButton(
                icon: Icons.add_rounded,
                onTap: _add,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: context.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: ContentRepo.firebaseReady
                            ? Colors.green
                            : Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr(ContentRepo.firebaseReady
                            ? 'admin_status_online'
                            : 'admin_status_local'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: contentRepo,
                builder: (context, _) {
                  final counts = [
                    contentRepo.banners.length,
                    contentRepo.services.length,
                    contentRepo.blogs.length,
                  ];
                  final keys = [
                    'admin_tab_banners',
                    'admin_tab_services',
                    'admin_tab_blogs',
                  ];
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: Row(
                          children: [
                            for (var i = 0; i < 3; i++) ...[
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => setState(() => _tab = i),
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10),
                                    decoration: BoxDecoration(
                                      color: _tab == i
                                          ? AppColors.red
                                          : context.card,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: _tab == i
                                            ? AppColors.red
                                            : context.border,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${context.tr(keys[i])} (${counts[i]})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: _tab == i
                                              ? Colors.white
                                              : context.textColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (i < 2) const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      Expanded(child: _buildList(context)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    final Widget list;
    if (_tab == 0) {
      list = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: contentRepo.banners.length,
        itemBuilder: (context, i) {
          final item = contentRepo.banners[i];
          return _AdminTile(
            image: item.image,
            title: item.title,
            subtitle: item.accent,
            onEdit: () => _editBanner(item),
            onDelete: () => _delete(item.id),
          );
        },
      );
    } else if (_tab == 1) {
      list = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: contentRepo.services.length,
        itemBuilder: (context, i) {
          final item = contentRepo.services[i];
          return _AdminTile(
            image: item.image,
            title: item.name,
            subtitle: item.priceLabel,
            onEdit: () => _editService(item),
            onDelete: () => _delete(item.id),
          );
        },
      );
    } else {
      list = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        itemCount: contentRepo.blogs.length,
        itemBuilder: (context, i) {
          final item = contentRepo.blogs[i];
          return _AdminTile(
            image: item.image,
            title: item.title,
            subtitle: item.date,
            onEdit: () => _editBlog(item),
            onDelete: () => _delete(item.id),
          );
        },
      );
    }
    final count = _tab == 0
        ? contentRepo.banners.length
        : _tab == 1
            ? contentRepo.services.length
            : contentRepo.blogs.length;
    if (count == 0) {
      return Center(
        child: Text(
          context.tr('admin_empty'),
          style: TextStyle(color: context.muted, fontSize: 14),
        ),
      );
    }
    return list;
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.onEdit,
    required this.onDelete,
  });

  final String image;
  final String title;
  final String subtitle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 54,
              height: 54,
              child: AppImage(path: image),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.textColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: context.muted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined,
                size: 20, color: AppColors.red),
            onPressed: onEdit,
          ),
          IconButton(
            icon: Icon(Icons.delete_outline_rounded,
                size: 20, color: context.muted),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _EditorSheet extends StatelessWidget {
  const _EditorSheet({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: context.textColor,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

InputDecoration _decoration(BuildContext context, String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: context.muted, fontSize: 13),
    filled: true,
    fillColor: context.card2,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: context.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.red),
    ),
  );
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: TextStyle(color: context.textColor, fontSize: 14),
            cursorColor: AppColors.red,
            decoration: _decoration(context, label),
          ),
        ],
      ),
    );
  }
}

class _ImagePicker extends StatelessWidget {
  const _ImagePicker({
    required this.value,
    required this.urlController,
    required this.onChanged,
  });

  final String value;
  final TextEditingController urlController;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('field_image'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.textColor,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: assetImages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final img = assetImages[i];
                final selected = value == img;
                return GestureDetector(
                  onTap: () => onChanged(img),
                  child: Container(
                    width: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected ? AppColors.red : context.border,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: AppImage(path: img),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: urlController,
            onChanged: (v) => onChanged(v.trim().startsWith('http') ? v.trim() : ''),
            style: TextStyle(color: context.textColor, fontSize: 13),
            cursorColor: AppColors.red,
            decoration: _decoration(context, context.tr('field_image_url')),
          ),
        ],
      ),
    );
  }
}

class _BannerForm extends StatefulWidget {
  const _BannerForm({this.initial});

  final BannerItem? initial;

  @override
  State<_BannerForm> createState() => _BannerFormState();
}

class _BannerFormState extends State<_BannerForm> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _accent =
      TextEditingController(text: widget.initial?.accent ?? '');
  late final _url = TextEditingController();
  late String _image = widget.initial?.image ?? assetImages.first;

  @override
  void dispose() {
    _title.dispose();
    _accent.dispose();
    _url.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty ||
        _accent.text.trim().isEmpty ||
        _image.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('field_required'))),
      );
      return;
    }
    Navigator.pop(
      context,
      BannerItem(
        id: widget.initial?.id ??
            'b_${DateTime.now().microsecondsSinceEpoch}',
        title: _title.text.trim(),
        accent: _accent.text.trim(),
        image: _image,
        serviceId: widget.initial?.serviceId ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FormField(controller: _title, label: context.tr('field_title')),
        _FormField(controller: _accent, label: context.tr('field_subtitle')),
        _ImagePicker(
          value: _image,
          urlController: _url,
          onChanged: (v) => setState(() {
            if (v.isNotEmpty) _image = v;
          }),
        ),
        const SizedBox(height: 6),
        RedButton(label: context.tr('admin_save'), onTap: _save),
      ],
    );
  }
}

class _ServiceForm extends StatefulWidget {
  const _ServiceForm({this.initial});

  final ServiceItem? initial;

  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<_ServiceForm> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _price = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial!.price}',
  );
  late final _desc =
      TextEditingController(text: widget.initial?.description ?? '');
  late final _url = TextEditingController();
  late String _image = widget.initial?.image ?? assetImages.first;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    _url.dispose();
    super.dispose();
  }

  void _save() {
    final price = int.tryParse(_price.text.replaceAll(' ', ''));
    if (_name.text.trim().isEmpty ||
        _desc.text.trim().isEmpty ||
        _image.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('field_required'))),
      );
      return;
    }
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('field_price_invalid'))),
      );
      return;
    }
    Navigator.pop(
      context,
      ServiceItem(
        id: widget.initial?.id ??
            's_${DateTime.now().microsecondsSinceEpoch}',
        name: _name.text.trim(),
        price: price,
        image: _image,
        description: _desc.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FormField(controller: _name, label: context.tr('field_name')),
        _FormField(
          controller: _price,
          label: context.tr('field_price'),
          keyboardType: TextInputType.number,
        ),
        _FormField(
          controller: _desc,
          label: context.tr('field_description'),
          maxLines: 3,
        ),
        _ImagePicker(
          value: _image,
          urlController: _url,
          onChanged: (v) => setState(() {
            if (v.isNotEmpty) _image = v;
          }),
        ),
        const SizedBox(height: 6),
        RedButton(label: context.tr('admin_save'), onTap: _save),
      ],
    );
  }
}

class _BlogForm extends StatefulWidget {
  const _BlogForm({this.initial});

  final BlogItem? initial;

  @override
  State<_BlogForm> createState() => _BlogFormState();
}

class _BlogFormState extends State<_BlogForm> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _date = TextEditingController(text: widget.initial?.date ?? '');
  late final _excerpt =
      TextEditingController(text: widget.initial?.excerpt ?? '');
  late final _content =
      TextEditingController(text: widget.initial?.content ?? '');
  late final _url = TextEditingController();
  late String _image = widget.initial?.image ?? assetImages.first;

  @override
  void dispose() {
    _title.dispose();
    _date.dispose();
    _excerpt.dispose();
    _content.dispose();
    _url.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty ||
        _date.text.trim().isEmpty ||
        _excerpt.text.trim().isEmpty ||
        _content.text.trim().isEmpty ||
        _image.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('field_required'))),
      );
      return;
    }
    final parts = _date.text.trim().split(RegExp(r'\s+'));
    var day = parts.isNotEmpty ? parts.first : '';
    if (int.tryParse(day) != null) day = day.padLeft(2, '0');
    final month = parts.length > 1 ? parts[1] : '';
    Navigator.pop(
      context,
      BlogItem(
        id: widget.initial?.id ??
            'bl_${DateTime.now().microsecondsSinceEpoch}',
        title: _title.text.trim(),
        day: day,
        month: month.length > 3 ? month.substring(0, 3) : month,
        date: _date.text.trim(),
        image: _image,
        excerpt: _excerpt.text.trim(),
        content: _content.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FormField(controller: _title, label: context.tr('field_title')),
        _FormField(controller: _date, label: context.tr('field_date')),
        _FormField(
          controller: _excerpt,
          label: context.tr('field_excerpt'),
          maxLines: 2,
        ),
        _FormField(
          controller: _content,
          label: context.tr('field_content'),
          maxLines: 5,
        ),
        _ImagePicker(
          value: _image,
          urlController: _url,
          onChanged: (v) => setState(() {
            if (v.isNotEmpty) _image = v;
          }),
        ),
        const SizedBox(height: 6),
        RedButton(label: context.tr('admin_save'), onTap: _save),
      ],
    );
  }
}
