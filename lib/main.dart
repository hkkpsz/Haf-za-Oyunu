import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final Color seed = const Color(0xFF2EC5FF);
    return MaterialApp(
      title: 'Hafıza Oyunu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontWeight: FontWeight.w700),
        ),
        useMaterial3: true,
      ),
      home: const MemoryGamePage(),
    );
  }
}

class MemoryCardModel {
  MemoryCardModel({required this.id, required this.value});

  final int id; // unique id per card instance
  final String value; // emoji or asset key
  bool isFlipped = false;
  bool isMatched = false;
}

class MemoryGamePage extends StatefulWidget {
  const MemoryGamePage({super.key});

  @override
  State<MemoryGamePage> createState() => _MemoryGamePageState();
}

enum Difficulty { easy, medium, hard }

class _MemoryGamePageState extends State<MemoryGamePage> {
  Difficulty _difficulty = Difficulty.medium;
  int get gridSize => switch (_difficulty) {
    Difficulty.easy => 4,
    Difficulty.medium => 6,
    Difficulty.hard => 8,
  };
  static const Duration flipBackDelay = Duration(seconds: 1);

  // You can customize the card faces here (emojis or asset keys)
  final List<String> _faces = const [
    '😀',
    '🐶',
    '🍎',
    '⚽',
    '🚗',
    '🌈',
    '🎵',
    '⭐',
    '🐱',
    '🐻',
    '🦊',
    '🐼',
    '🦄',
    '🐸',
    '🐨',
    '🐯',
    '🍇',
    '🍉',
    '🍓',
    '🍒',
    '🍍',
    '🥝',
    '🥑',
    '🌟',
    '🎲',
    '🎯',
    '🎮',
    '🎧',
    '🚀',
    '🛵',
    '✈️',
    '🚢',
  ];

  late List<MemoryCardModel> _cards;
  int _moves = 0;
  bool _lockBoard = false; // prevent taps during delay

  @override
  void initState() {
    super.initState();
    _resetGame();
  }

  void _resetGame() {
    final List<String> pool = List<String>.from(_faces)..shuffle();
    final List<String> selected =
        pool.take((gridSize * gridSize) ~/ 2).toList();
    final List<String> duplicated = [...selected, ...selected]..shuffle();

    _cards = List<MemoryCardModel>.generate(
      duplicated.length,
      (int index) => MemoryCardModel(id: index, value: duplicated[index]),
    );
    _moves = 0;
    _lockBoard = false;
    setState(() {});
  }

  void _setDifficulty(Difficulty difficulty) {
    if (_lockBoard) return;
    setState(() => _difficulty = difficulty);
    _resetGame();
  }

  List<MemoryCardModel> get _flippedNotMatched =>
      _cards.where((c) => c.isFlipped && !c.isMatched).toList();

  Future<void> _onCardTap(int index) async {
    if (_lockBoard) return;
    final MemoryCardModel card = _cards[index];
    if (card.isMatched || card.isFlipped) return;

    setState(() => card.isFlipped = true);

    final List<MemoryCardModel> opened = _flippedNotMatched;
    if (opened.length == 2) {
      _lockBoard = true;
      _moves += 1;
      final MemoryCardModel a = opened[0];
      final MemoryCardModel b = opened[1];
      if (a.value == b.value) {
        setState(() {
          a.isMatched = true;
          b.isMatched = true;
        });
        _lockBoard = false;
        _checkWin();
      } else {
        await Future<void>.delayed(flipBackDelay);
        setState(() {
          a.isFlipped = false;
          b.isFlipped = false;
        });
        _lockBoard = false;
      }
    }
  }

  void _checkWin() {
    final bool allMatched = _cards.every((c) => c.isMatched);
    if (!allMatched) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Tebrikler!'),
          content: Text('Tüm kartları eşleştirdin. Hamle: $_moves'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
              child: const Text('Yeniden Başlat'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  colors.primaryContainer.withOpacity(0.35),
                  colors.surface,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _Header(
                        moves: _moves,
                        difficulty: _difficulty,
                        onDifficultyChanged: _setDifficulty,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.surface.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x1A000000),
                                    blurRadius: 25,
                                    offset: Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: _CardGrid(
                                cards: _cards,
                                onTap: _onCardTap,
                                crossAxisCount: gridSize,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _RestartButton(onPressed: _resetGame),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.moves,
    required this.difficulty,
    required this.onDifficultyChanged,
  });
  final int moves;
  final Difficulty difficulty;
  final void Function(Difficulty) onDifficultyChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Hafıza Oyunu',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: colors.primary),
            ),
            const SizedBox(width: 6),
            Icon(Icons.auto_awesome, color: colors.primary),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colors.primaryContainer.withOpacity(0.6),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.touch_app, size: 18),
              const SizedBox(width: 6),
              Text(
                'Hamle: $moves',
                style: TextStyle(color: colors.onPrimaryContainer),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: <Widget>[
            _DifficultyChip(
              label: 'Kolay 4x4',
              selected: difficulty == Difficulty.easy,
              onTap: () => onDifficultyChanged(Difficulty.easy),
            ),
            _DifficultyChip(
              label: 'Orta 6x6',
              selected: difficulty == Difficulty.medium,
              onTap: () => onDifficultyChanged(Difficulty.medium),
            ),
            _DifficultyChip(
              label: 'Zor 8x8',
              selected: difficulty == Difficulty.hard,
              onTap: () => onDifficultyChanged(Difficulty.hard),
            ),
          ],
        ),
      ],
    );
  }
}

class _CardGrid extends StatelessWidget {
  const _CardGrid({
    required this.cards,
    required this.onTap,
    required this.crossAxisCount,
  });
  final List<MemoryCardModel> cards;
  final Future<void> Function(int index) onTap;
  final int crossAxisCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double gridPadding = 16;
        const double spacing = 12;
        final int rows = crossAxisCount; // kare ızgara
        final double availW =
            constraints.maxWidth -
            (2 * gridPadding) -
            ((crossAxisCount - 1) * spacing);
        final double availH =
            constraints.maxHeight - (2 * gridPadding) - ((rows - 1) * spacing);
        final double cellW = availW / crossAxisCount;
        final double cellH = availH / rows;
        final double childAspect = cellW / cellH;

        return GridView.builder(
          padding: const EdgeInsets.all(gridPadding),
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: childAspect,
          ),
          itemCount: cards.length,
          itemBuilder: (BuildContext context, int index) {
            return _MemoryCard(card: cards[index], onTap: () => onTap(index));
          },
        );
      },
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({required this.card, required this.onTap});
  final MemoryCardModel card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    final BoxDecoration backDecoration = BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      color: colors.primary.withOpacity(0.28),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Colors.white.withOpacity(0.35),
          offset: const Offset(-2, -2),
          blurRadius: 6,
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.15),
          offset: const Offset(3, 4),
          blurRadius: 10,
        ),
      ],
    );

    final BoxDecoration frontDecoration = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: colors.primary.withOpacity(card.isMatched ? 0.45 : 0.15),
          blurRadius: card.isMatched ? 22 : 10,
          offset: const Offset(0, 6),
        ),
      ],
      border: Border.all(color: colors.primary.withOpacity(0.2)),
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> anim) {
        return RotationYTransition(turns: anim, child: child);
      },
      child:
          card.isFlipped || card.isMatched
              ? LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  final double size =
                      (c.maxWidth < c.maxHeight ? c.maxWidth : c.maxHeight) *
                      0.6;
                  return Container(
                    key: const ValueKey<String>('front'),
                    decoration: frontDecoration,
                    alignment: Alignment.center,
                    child: Text(
                      card.value,
                      style: TextStyle(
                        fontSize: size,
                        shadows:
                            card.isMatched
                                ? <Shadow>[
                                  Shadow(
                                    color: colors.primary.withOpacity(0.5),
                                    blurRadius: 12,
                                  ),
                                ]
                                : const <Shadow>[],
                      ),
                    ),
                  );
                },
              )
              : InkWell(
                key: const ValueKey<String>('back'),
                onTap: onTap,
                splashColor: colors.primary.withOpacity(0.1),
                highlightColor: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: Container(decoration: backDecoration),
              ),
    );
  }
}

class _RestartButton extends StatelessWidget {
  const _RestartButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          elevation: 3,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.refresh, size: 18),
            SizedBox(width: 8),
            Text('Oyunu Yeniden Başlat'),
          ],
        ),
      ),
    );
  }
}

// Simple Y-axis rotation for flip feel
class RotationYTransition extends StatelessWidget {
  const RotationYTransition({
    required this.turns,
    required this.child,
    super.key,
  });
  final Animation<double> turns;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: turns,
      child: child,
      builder: (BuildContext context, Widget? child) {
        final double angle = (1 - turns.value) * 3.1415926535;
        return Transform(
          transform:
              Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
          alignment: Alignment.center,
          child: child,
        );
      },
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color:
              selected
                  ? colors.primary
                  : colors.primaryContainer.withOpacity(0.5),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : colors.onPrimaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
