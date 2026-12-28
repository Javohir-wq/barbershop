import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../services/content_repo.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final _searchController = TextEditingController();
  bool _searching = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _searchController.clear();
        _query = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          if (_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      onChanged: (value) => setState(() => _query = value),
                      style: TextStyle(color: context.textColor, fontSize: 14),
                      cursorColor: AppColors.red,
                      decoration: InputDecoration(
                        hintText: context.tr('services_search_hint'),
                        hintStyle: TextStyle(color: context.muted, fontSize: 14),
                        filled: true,
                        fillColor: context.card,
                        prefixIcon:
                            Icon(Icons.search, color: context.muted, size: 20),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: context.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: AppColors.red),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleIconButton(
                    icon: Icons.close_rounded,
                    onTap: _toggleSearch,
                  ),
                ],
              ),
            )
          else
            ScreenHeader(
              title: context.tr('nav_services'),
              onBack: Navigator.canPop(context)
                  ? () => Navigator.of(context).pop()
                  : null,
              trailing: CircleIconButton(
                icon: Icons.search_rounded,
                onTap: _toggleSearch,
              ),
            ),
          Expanded(
            child: ListenableBuilder(
              listenable: contentRepo,
              builder: (context, _) {
                final filtered = contentRepo.services
                    .where((s) => context
                        .tr(s.name)
                        .toLowerCase()
                        .contains(_query.toLowerCase()))
                    .toList();
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      context.tr('service_not_found'),
                      style: TextStyle(color: context.muted, fontSize: 14),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final service = filtered[index];
                    return ServiceListTile(
                      service: service,
                      onTap: () => showServiceSheet(context, service),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
