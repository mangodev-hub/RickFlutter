import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/character.dart';
import '../models/episode.dart';
import '../services/rick_and_morty_api.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/spanish.dart';
import '../widgets/network_image_box.dart';

class CharacterDetailScreen extends StatefulWidget {
  const CharacterDetailScreen({
    super.key,
    required this.character,
    required this.api,
    this.firstEpisode,
  });

  final Character character;
  final RickAndMortyApi api;

  /// Primer episodio ya conocido por la lista (si lo hay).
  final Episode? firstEpisode;

  @override
  State<CharacterDetailScreen> createState() => _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends State<CharacterDetailScreen> {
  List<Episode>? _episodes;
  bool _isLoading = false;
  bool _hasError = false;

  Character get _character => widget.character;

  @override
  void initState() {
    super.initState();
    _loadEpisodes();
  }

  Future<void> _loadEpisodes() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final byId = await widget.api.fetchEpisodes(_character.episodeIds);
      if (!mounted) return;
      setState(() {
        _episodes = _character.episodeIds.map((id) => byId[id]).whereType<Episode>().toList();
      });
    } catch (e) {
      debugPrint('Error al cargar episodios: $e');
      if (mounted) setState(() => _hasError = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final horizontal = math.max(20.0, (size.width - 720) / 2);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final name = _character.name.orPlaceholder();
    final firstEpisode = (_episodes?.isNotEmpty ?? false) ? _episodes!.first : widget.firstEpisode;

    return Title(
      title: '$name · Rick and Morty',
      color: kPortalGreen,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              stretch: true,
              expandedHeight: math.min(size.width, 420),
              flexibleSpace: FlexibleSpaceBar(
                title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'character-image-${_character.id}',
                      child: NetworkImageBox(url: _character.image),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0, 0.25, 0.55, 1],
                          colors: [Colors.black54, Colors.transparent, Colors.transparent, kBackground],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 0),
              sliver: SliverList.list(
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoChip(
                        label: statusEs(_character),
                        dotColor: statusColor(lifeStatusOf(_character)),
                      ),
                      _InfoChip(label: speciesEs(_character)),
                      _InfoChip(label: genderEs(_character)),
                      if (_character.type.isUsable) _InfoChip(label: _character.type!.trim()),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const _SectionTitle('Descripción'),
                  Text(
                    describeCharacter(_character, firstEpisode: firstEpisode),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 28),
                  const _SectionTitle('Ubicación'),
                  _PlaceTile(
                    icon: Icons.public,
                    label: 'Origen',
                    value: placeEs(_character.originName),
                  ),
                  const SizedBox(height: 10),
                  _PlaceTile(
                    icon: Icons.place_outlined,
                    label: 'Última ubicación conocida',
                    value: placeEs(_character.locationName),
                  ),
                  const SizedBox(height: 28),
                  _SectionTitle(
                    'Episodios en los que aparece (${formatCount(_character.episodeIds.length)})',
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              sliver: _buildEpisodes(),
            ),
            SliverToBoxAdapter(child: SizedBox(height: bottomInset + 24)),
          ],
        ),
      ),
    );
  }

  Widget _buildEpisodes() {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 3)),
          ),
        ),
      );
    }

    if (_hasError) {
      return SliverToBoxAdapter(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              'No se pudieron cargar los episodios.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _loadEpisodes,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    final episodes = _episodes ?? const <Episode>[];
    if (episodes.isEmpty) {
      return SliverToBoxAdapter(
        child: Text(
          'No hay episodios registrados.',
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }

    return SliverList.separated(
      itemCount: episodes.length,
      itemBuilder: (context, index) => _EpisodeTile(episode: episodes[index]),
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, this.dotColor});

  final String label;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(label, style: theme.textTheme.labelLarge),
        ],
      ),
    );
  }
}

class _PlaceTile extends StatelessWidget {
  const _PlaceTile({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: colors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(value, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({required this.episode});

  final Episode episode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 76,
            padding: const EdgeInsets.symmetric(vertical: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              formatEpisodeCode(episode.code),
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(episode.name.orPlaceholder(), style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  episode.airDate.isUsable
                      ? 'Emitido el ${formatAirDate(episode.airDate)}'
                      : 'Fecha de emisión desconocida',
                  style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
