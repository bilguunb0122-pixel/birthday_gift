import 'package:audioplayers/audioplayers.dart';

void sfx(String name, {double volume = 1}) {
  final p = AudioPlayer();
  p.onPlayerComplete.listen((_) => p.dispose());
  p.play(AssetSource(name), volume: volume);
}
