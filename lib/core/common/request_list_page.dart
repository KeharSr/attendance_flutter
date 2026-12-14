import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'app_theme.dart';

/// Shared list-first layout for requests and their creation forms.
class RequestListPage extends StatefulWidget {
  const RequestListPage({
    required this.request,
    required this.history,
    required this.onLoad,
    required this.addLabel,
    required this.loading,
    super.key,
  });

  final Widget request;
  final Widget history;
  final VoidCallback onLoad;
  final String addLabel;
  final bool loading;

  @override
  State<RequestListPage> createState() => RequestListPageState();
}

class RequestListPageState extends State<RequestListPage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _adding = false;

  BuildContext? get feedbackContext => _scaffoldKey.currentContext;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onLoad();
    });
  }

  void _addRequest() {
    if (_adding || widget.loading) return;
    setState(() => _adding = true);
  }

  void showHistory() {
    if (_adding) setState(() => _adding = false);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_adding,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop && _adding) showHistory();
    },
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ScaffoldMessenger(
          child: Scaffold(
            key: _scaffoldKey,
            body: _adding
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
                        child: TextButton.icon(
                          onPressed: showHistory,
                          icon: const Icon(LucideIcons.arrowLeft, size: 18),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.muted,
                          ),
                          label: const Text('Back to requests'),
                        ),
                      ),
                      Expanded(child: widget.request),
                    ],
                  )
                : widget.history,
            floatingActionButton: _adding
                ? null
                : FloatingActionButton(
                    heroTag: null,
                    tooltip: widget.addLabel,
                    onPressed: widget.loading ? null : _addRequest,
                    child: const Icon(LucideIcons.plus),
                  ),
          ),
        ),
      ),
    ),
  );
}
