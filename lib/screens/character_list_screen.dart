import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/character.dart';
import '../models/episode.dart';
import '../services/rick_and_morty_api.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/character_card.dart';
import '../widgets/message_view.dart';
import 'character_detail_screen.dart';

class CharacterListScreen extends StatefulWidget {
  const CharacterListScreen({super.key, required this.api});

  final RickAndMortyApi api;

  @override
  State<CharacterListScreen> createState() => _CharacterListScreenState();
}

class _CharacterListScreenState extends State<CharacterListScreen> {
  /// Distancia (px) al final de la lista a la que se pide la siguiente página.
  static const double _loadMoreThreshold = 800;

  final List<Character> _characters = [];

  /// Caché de episodios por id (para "Primera aparición").
  final Map<int, Episode> _episodes = {};

  int _nextPage = 1;
  bool _hasMore = true;
  bool _isLoading = false;
  Object? _error;
  int? _totalCount;

  /// Se incrementa al refrescar para descartar respuestas viejas.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _loadNextPage();
  }

  Future<void> _loadNextPage() async {
    if (_isLoading || !_hasMore) return;

    final generation = _generation;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final page = await widget.api.fetchCharacters(_nextPage);
      final episodes = await _fetchFirstEpisodes(page.characters);
      if (!mounted || generation != _generation) return;

      setState(() {
        _characters.addAll(page.characters);
        _episodes.addAll(episodes);
        _hasMore = page.hasNext;
        _totalCount = page.totalCount;
        _nextPage++;
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      debugPrint('Error al cargar la página $_nextPage: $e');
      setState(() => _error = e);
      if (_characters.isNotEmpty) {
        _showError('No se pudieron cargar más personajes.');
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _refresh() async {
    final generation = ++_generation;

    try {
      final page = await widget.api.fetchCharacters(1);
      final episodes = await _fetchFirstEpisodes(page.characters);
      if (!mounted || generation != _generation) return;

      HapticFeedback.lightImpact();
      setState(() {
        _characters
          ..clear()
          ..addAll(page.characters);
        _episodes.addAll(episodes);
        _hasMore = page.hasNext;
        _totalCount = page.totalCount;
        _nextPage = 2;
        _error = null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      debugPrint('Error al refrescar: $e');
      setState(() => _isLoading = false);
      _showError('No se pudo actualizar la lista.');
    }
  }

  /// Los episodios son secundarios: si fallan, la lista se muestra igual.
  Future<Map<int, Episode>> _fetchFirstEpisodes(List<Character> characters) async {
    final ids = characters
        .map((c) => c.firstEpisodeId)
        .whereType<int>()
        .where((id) => !_episodes.containsKey(id));
    try {
      return await widget.api.fetchEpisodes(ids);
    } catch (e) {
      debugPrint('Error al cargar episodios: $e');
      return {};
    }
  }

  void _showError(String message) {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  bool _onScrollNotification(Notification notification) {
    final metrics = switch (notification) {
      ScrollNotification(:final metrics) => metrics,
      ScrollMetricsNotification(:final metrics) => metrics,
      _ => null,
    };
    if (metrics != null &&
        metrics.axis == Axis.vertical &&
        metrics.extentAfter < _loadMoreThreshold &&
        _error == null) {
      _loadNextPage();
    }
    return false;
  }

  void _openCharacter(Character character) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/character/${character.id}'),
        builder: (_) => CharacterDetailScreen(
          character: character,
          api: widget.api,
          firstEpisode: _episodes[character.firstEpisodeId],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = math.max(16.0, (width - 720) / 2);
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Title(
      title: 'Personajes · Rick and Morty',
      color: kPortalGreen,
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: _refresh,
          edgeOffset: 120,
          child: NotificationListener<Notification>(
            onNotification: _onScrollNotification,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverAppBar.large(title: Text('Rick and Morty')),
                ..._buildContent(horizontal),
                SliverToBoxAdapter(child: SizedBox(height: bottomInset + 16)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(double horizontal) {
    // Primer carga fallida: vista completa con reintento.
    if (_characters.isEmpty && _error != null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MessageView(
            icon: Icons.cloud_off_outlined,
            title: 'No pudimos abrir el portal',
            message: 'Revisa tu conexión a Internet e inténtalo de nuevo.',
            actionLabel: 'Reintentar',
            onAction: _loadNextPage,
          ),
        ),
      ];
    }

    // Primer carga en curso: tarjetas de esqueleto.
    if (_characters.isEmpty) {
      return [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 0),
          sliver: SliverList.separated(
            itemCount: 6,
            itemBuilder: (_, __) => const _SkeletonCard(),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(horizontal + 4, 0, horizontal, 12),
        sliver: SliverToBoxAdapter(
          child: Text(
            _totalCount == null
                ? 'Personajes del multiverso'
                : '${formatCount(_totalCount!)} personajes del multiverso',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ),
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: horizontal),
        sliver: SliverList.separated(
          itemCount: _characters.length,
          itemBuilder: (context, index) {
            final character = _characters[index];
            return CharacterCard(
              character: character,
              firstEpisode: _episodes[character.firstEpisodeId],
              onTap: () => _openCharacter(character),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: 12),
        ),
      ),
      SliverToBoxAdapter(child: _buildFooter()),
    ];
  }

  Widget _buildFooter() {
    final theme = Theme.of(context);

    final Widget child;
    if (_error != null) {
      child = Column(
        children: [
          Text(
            'No se pudieron cargar más personajes.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _loadNextPage,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      );
    } else if (_hasMore) {
      child = const SizedBox.square(
        dimension: 28,
        child: CircularProgressIndicator(strokeWidth: 3),
      );
    } else {
      child = Text(
        'Has visto a los ${formatCount(_characters.length)} personajes. ¡Wubba lubba dub dub!',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Center(child: child),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
        );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(160, 18),
                  const SizedBox(height: 10),
                  bar(100, 12),
                  const SizedBox(height: 18),
                  bar(double.infinity, 12),
                  const SizedBox(height: 14),
                  bar(140, 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
