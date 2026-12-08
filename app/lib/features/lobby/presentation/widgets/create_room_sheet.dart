import 'package:flutter/cupertino.dart';
import 'package:mad_miners_core/mad_miners_core.dart';

import '../../../../app/theme.dart';
import '../../../../app/ui/ui.dart';
import '../../domain/entities/room.dart';
import 'room_visuals.dart';

/// Room setup: mine, mode, match length, how many friends must join before
/// it starts (3+), capacity, bots and privacy.
class CreateRoomSheet extends StatefulWidget {
  const CreateRoomSheet({super.key, this.offline = false});
  final bool offline;

  @override
  State<CreateRoomSheet> createState() => _CreateRoomSheetState();
}

class _CreateRoomSheetState extends State<CreateRoomSheet> {
  MapId _map = MapId.starterMine;
  GameMode _mode = GameMode.treasureHunt;
  int _max = 12;
  bool _private = true;
  bool _bots = true;
  int _seconds = Balance.defaultMatchSeconds;
  int _need = Balance.customRoomMinHumans;

  static const _lengths = {180: '3 min', 360: '6 min', 600: '10 min'};

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.offline ? 'Practice Match' : 'Create Room', style: MMText.title, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            widget.offline
                ? 'You vs 7 miners, on this device.'
                : 'Share the code with friends anywhere. The match starts once $_need people are in.',
            style: MMText.footnote,
            textAlign: TextAlign.center,
          ),
          const SectionHeader('Mine'),
          for (final m in MapId.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _MapOption(map: m, selected: m == _map, onTap: () => setState(() => _map = m)),
            ),
          const SectionHeader('Mode'),
          AppSegmented<GameMode>(
            value: _mode,
            items: {for (final m in GameMode.values) m: m.label},
            onChanged: (v) => setState(() => _mode = v),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(_mode.description, style: MMText.caption),
          ),
          const SectionHeader('Match length'),
          AppSegmented<int>(value: _seconds, items: _lengths, onChanged: (v) => setState(() => _seconds = v)),
          if (!widget.offline) ...[
            const SectionHeader('Start when'),
            AppSegmented<int>(
              value: _need,
              items: {for (var n = Balance.customRoomMinHumans; n <= Balance.customRoomMaxHumans; n++) n: '$n people'},
              onChanged: (v) => setState(() => _need = v),
            ),
            const SectionHeader('Room size'),
            AppSegmented<int>(value: _max, items: {for (var n = 8; n <= 12; n++) n: '$n'}, onChanged: (v) => setState(() => _max = v)),
            const SizedBox(height: 16),
            GroupedList(
              children: [
                ListRow(
                  leading: const IconTile(CupertinoIcons.person_2_fill, color: MMColors.leaf, size: 30),
                  title: 'Fill empty seats with bots',
                  subtitle: 'Bots join once the match starts',
                  trailing: CupertinoSwitch(value: _bots, activeTrackColor: MMColors.gold, onChanged: (v) => setState(() => _bots = v)),
                ),
                ListRow(
                  leading: const IconTile(CupertinoIcons.lock_fill, color: MMColors.blue, size: 30),
                  title: 'Private room',
                  subtitle: 'Only people with the code can join',
                  trailing: CupertinoSwitch(
                    value: _private,
                    activeTrackColor: MMColors.gold,
                    onChanged: (v) => setState(() => _private = v),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          GameButton(
            label: widget.offline ? 'Start Practice' : 'Create Room',
            onPressed: () => Navigator.pop(
              context,
              CreateRoomParams(
                mapId: _map,
                mode: _mode,
                maxPlayers: _max,
                isPrivate: _private,
                fillWithBots: _bots,
                durationSeconds: _seconds,
                minHumans: _need,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapOption extends StatelessWidget {
  const _MapOption({required this.map, required this.selected, required this.onTap});
  final MapId map;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressableScale(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: selected ? MMColors.gold.withValues(alpha: 0.1) : MMColors.surfaceLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? MMColors.gold : MMColors.hairline, width: selected ? 2 : 1),
      ),
      child: Row(
        children: [
          MapThumb(map),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(map.def.name, style: MMText.headline),
                const SizedBox(height: 2),
                Text(map.def.description, style: MMText.caption, maxLines: 2),
              ],
            ),
          ),
          Text('${map.def.height - MapGenerator.surfaceRows}m', style: MMText.footnote),
          const SizedBox(width: 8),
          Icon(
            selected ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
            color: selected ? MMColors.gold : MMColors.faint,
            size: 22,
          ),
        ],
      ),
    ),
  );
}
