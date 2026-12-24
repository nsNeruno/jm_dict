import 'package:flutter/material.dart';
import 'package:jm_dict/jm_dict.dart';

import 'format.dart';

/// One search result: the word, its reading and its first meanings.
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry, required this.onTap});

  final JMDictEntry entry;
  final VoidCallback onTap;

  /// The number of meanings shown before the rest is summed up.
  static const int _maxSenses = 3;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reading = entry.readingElements.first;
    // Words written in kana only have no kanji element.
    final headword = entry.kanjiElements?.first.element ?? reading.element;
    final senses = entry.senseElements.take(_maxSenses).toList();
    final hidden = entry.senseElements.length - senses.length;
    final partsOfSpeech = entry.senseElements.first.partOfSpeeches;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: headword,
                          style: theme.textTheme.titleLarge,
                        ),
                        if (headword != reading.element)
                          TextSpan(
                            text: '  ${reading.element}',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        TextSpan(
                          text: '  ${reading.romaji}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    locale: japanese,
                  ),
                ),
                if (entry.isCommon) const TagLabel('common', highlighted: true),
              ],
            ),
            if (partsOfSpeech != null) ...[
              const SizedBox(height: 4),
              Text(
                partsOfSpeech.map((part) => part.description).join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 6),
            for (final (index, sense) in senses.indexed)
              Text(
                senses.length == 1
                    ? glossaryLine(sense)
                    : '${index + 1}. ${glossaryLine(sense)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
            if (hidden > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  hidden == 1 ? '1 more meaning' : '$hidden more meanings',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
