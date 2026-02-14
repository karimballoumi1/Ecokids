import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

/// Widget personnalisé pour afficher les messages formatés en Markdown
/// Supporte: gras, italique, listes, tableaux, code, liens, etc.
class MarkdownMessage extends StatelessWidget {
  final String content;
  final bool isUser;
  final bool isDark;
  final Color textColor;
  final TextDirection textDirection;

  const MarkdownMessage({
    super.key,
    required this.content,
    required this.isUser,
    required this.isDark,
    required this.textColor,
    this.textDirection = TextDirection.ltr,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Style de base pour le texte
    final baseTextStyle = TextStyle(
      color: textColor,
      fontSize: 15,
      height: 1.5,
    );

    // Style pour le code inline
    final codeStyle = TextStyle(
      fontFamily: 'monospace',
      fontSize: 13,
      color: isDark ? Colors.greenAccent.shade200 : Colors.green.shade800,
      backgroundColor: isDark 
          ? Colors.black.withOpacity(0.3) 
          : Colors.grey.shade200,
    );

    // Style pour les blocs de code
    final codeBlockDecoration = BoxDecoration(
      color: isDark ? const Color(0xFF1E1E2E) : const Color(0xFFF5F5F5),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: isDark ? Colors.white12 : Colors.grey.shade300,
      ),
    );

    // Style pour les en-têtes
    final h1Style = baseTextStyle.copyWith(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      height: 1.8,
    );
    final h2Style = baseTextStyle.copyWith(
      fontSize: 19,
      fontWeight: FontWeight.bold,
      height: 1.7,
    );
    final h3Style = baseTextStyle.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      height: 1.6,
    );

    // Style pour les listes
    final listBullet = TextStyle(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.bold,
    );

    // Style pour les liens
    final linkStyle = TextStyle(
      color: isDark ? Colors.lightBlueAccent : Colors.blue.shade700,
      decoration: TextDecoration.underline,
      decorationColor: isDark ? Colors.lightBlueAccent : Colors.blue.shade700,
    );

    // Style pour le texte en gras
    final boldStyle = baseTextStyle.copyWith(
      fontWeight: FontWeight.bold,
    );

    // Style pour le texte en italique
    final italicStyle = baseTextStyle.copyWith(
      fontStyle: FontStyle.italic,
    );

    // Style pour les citations
    final blockquoteDecoration = BoxDecoration(
      border: Border(
        left: BorderSide(
          color: theme.colorScheme.primary.withOpacity(0.5),
          width: 4,
        ),
      ),
    );
    final blockquoteStyle = baseTextStyle.copyWith(
      color: textColor.withOpacity(0.8),
      fontStyle: FontStyle.italic,
    );

    // Style pour les tableaux
    final tableHead = baseTextStyle.copyWith(
      fontWeight: FontWeight.bold,
    );
    final tableBorder = TableBorder.all(
      color: isDark ? Colors.white24 : Colors.grey.shade400,
      width: 1,
    );
    const tableCellPadding = EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 8,
    );

    // Style pour les séparateurs horizontaux
    final horizontalRuleDecoration = BoxDecoration(
      border: Border(
        top: BorderSide(
          color: isDark ? Colors.white24 : Colors.grey.shade400,
          width: 1,
        ),
      ),
    );

    return Directionality(
      textDirection: textDirection,
      child: MarkdownBody(
        data: content,
        selectable: true,
        softLineBreak: true,
        onTapLink: (text, href, title) async {
          if (href != null) {
            final uri = Uri.parse(href);
            if (await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          }
        },
        styleSheet: MarkdownStyleSheet(
          // Texte de base
          p: baseTextStyle,
          pPadding: const EdgeInsets.only(bottom: 8),
          
          // En-têtes
          h1: h1Style,
          h1Padding: const EdgeInsets.only(top: 16, bottom: 8),
          h2: h2Style,
          h2Padding: const EdgeInsets.only(top: 14, bottom: 6),
          h3: h3Style,
          h3Padding: const EdgeInsets.only(top: 12, bottom: 4),
          h4: baseTextStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
          h5: baseTextStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
          h6: baseTextStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
          
          // Code
          code: codeStyle,
          codeblockDecoration: codeBlockDecoration,
          codeblockPadding: const EdgeInsets.all(12),
          
          // Listes
          listBullet: listBullet,
          listIndent: 24,
          listBulletPadding: const EdgeInsets.only(right: 8),
          
          // Liens
          a: linkStyle,
          
          // Citations
          blockquoteDecoration: blockquoteDecoration,
          blockquote: blockquoteStyle,
          blockquotePadding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          
          // Tableaux
          tableHead: tableHead,
          tableBorder: tableBorder,
          tableColumnWidth: const IntrinsicColumnWidth(),
          tableCellsPadding: tableCellPadding,
          tableHeadAlign: TextAlign.center,
          tableBody: baseTextStyle,
          
          // Gras et italique
          strong: boldStyle,
          em: italicStyle,
          
          // Séparateur horizontal
          horizontalRuleDecoration: horizontalRuleDecoration,
          
          // Image
          img: baseTextStyle,
          
          // Checkbox  
          checkbox: TextStyle(
            color: theme.colorScheme.primary,
          ),
          
          // Text barré
          del: baseTextStyle.copyWith(
            decoration: TextDecoration.lineThrough,
          ),
        ),
      ),
    );
  }
}

