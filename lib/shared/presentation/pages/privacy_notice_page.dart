import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:html/dom.dart' as html;
import 'package:html/parser.dart' as html_parser;
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';

class PrivacyNoticePage extends StatefulWidget {
  const PrivacyNoticePage({super.key, required this.loadPublished});

  static const routeName = '/privacy';

  static final _published = Uri.https('gymzas.com', '/privacy.html');
  static const _asset = 'assets/legal/privacy.html';
  final Future<String?> Function(Uri) loadPublished;

  static Future<void> open(BuildContext context) async {
    await Navigator.of(context).pushNamed<void>(routeName);
  }

  @override
  State<PrivacyNoticePage> createState() => _PrivacyNoticePageState();
}

class _PrivacyNoticePageState extends State<PrivacyNoticePage> {
  late Future<html.Document> _notice;

  @override
  void initState() {
    super.initState();
    _notice = rootBundle
        .loadString(PrivacyNoticePage._asset)
        .then(html_parser.parse);
    unawaited(_refreshPublishedNotice());
  }

  Future<void> _refreshPublishedNotice() async {
    try {
      final published = await widget.loadPublished(
        PrivacyNoticePage._published,
      );
      if (published == null) return;

      final document = html_parser.parse(published);
      final body = document.body;
      if (body?.querySelector('h1') == null ||
          body?.querySelector('p') == null) {
        return;
      }

      if (!mounted) return;
      setState(() {
        _notice = Future.value(document);
      });
    } on Exception {
      // La copia incluida se mantiene visible si el servicio no responde.
    }
  }

  Future<void> _openLink(Uri url, List<html.Element> sections) async {
    final published = PrivacyNoticePage._published;
    if (url.host == published.host &&
        url.path == published.path &&
        url.fragment.isNotEmpty) {
      for (final section in sections) {
        if (section.id == url.fragment || section.parent?.id == url.fragment) {
          final target = GlobalObjectKey(section).currentContext;
          if (target != null) await Scrollable.ensureVisible(target);
          return;
        }
      }
    }

    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).privacyOpenError)),
      );
    }
  }

  InlineSpan _inline(
    html.Node node,
    BuildContext context,
    List<html.Element> sections,
  ) {
    if (node is html.Text) {
      return TextSpan(text: node.text.replaceAll(RegExp(r'\s+'), ' '));
    }
    if (node is! html.Element) return const TextSpan();
    switch (node.localName) {
      case 'script':
      case 'style':
        return const TextSpan();
      case 'br':
        return const TextSpan(text: '\n');
      case 'a':
        final relative = Uri.tryParse(node.attributes['href'] ?? '');
        final url = relative == null || relative.toString().isEmpty
            ? null
            : PrivacyNoticePage._published.resolveUri(relative);
        if (url == null || (url.scheme != 'https' && url.scheme != 'mailto')) {
          return TextSpan(text: node.text);
        }
        return WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Semantics(
            link: true,
            child: InkWell(
              onTap: () => _openLink(url, sections),
              child: Text(
                node.text,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        );
      default:
        return TextSpan(
          style: switch (node.localName) {
            'strong' || 'b' => const TextStyle(fontWeight: FontWeight.bold),
            'em' || 'i' => const TextStyle(fontStyle: FontStyle.italic),
            _ => null,
          },
          children: [
            for (final child in node.nodes) _inline(child, context, sections),
          ],
        );
    }
  }

  Widget _section(
    html.Element section,
    BuildContext context,
    List<html.Element> sections,
  ) {
    final theme = Theme.of(context).textTheme;
    final tag = section.localName;
    final heading = tag == 'h1' || tag == 'h2' || tag == 'h3' || tag == 'h4';
    final style = switch (tag) {
      'h1' => theme.headlineSmall,
      'h2' => theme.titleLarge,
      'h3' || 'h4' => theme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      _ => theme.bodyLarge,
    };
    return Padding(
      key: GlobalObjectKey(section),
      padding: EdgeInsets.only(
        top: heading ? AppSpacing.small : 0,
        bottom: AppSpacing.small,
      ),
      child: Semantics(
        header: heading,
        child: Text.rich(
          TextSpan(
            children: [
              if (tag == 'li') const TextSpan(text: '• '),
              for (final node in section.nodes)
                _inline(node, context, sections),
            ],
          ),
          style: style,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicy)),
      body: SafeArea(
        child: FutureBuilder<html.Document>(
          future: _notice,
          builder: (context, snapshot) {
            final body = snapshot.data?.body;
            if (body == null) {
              return Center(
                child: snapshot.hasError
                    ? Text(l10n.privacyOpenError)
                    : GymLoadingStatus(label: l10n.loadingData),
              );
            }
            final sections = body.querySelectorAll('h1, h2, h3, h4, p, li');
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.large),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: SelectionArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final section in sections)
                          _section(section, context, sections),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
