import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/brand.dart';

/// The guide avatar; a pulsing ring loops behind it while the guide talks.
class TalkingGuide extends StatelessWidget {
  const TalkingGuide({super.key, required this.speaking});

  final bool speaking;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 64,
    child: Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        if (speaking)
          OverflowBox(
            maxWidth: 88,
            maxHeight: 88,
            child: ExcludeSemantics(child: Lottie.asset('assets/lottie/guide_talking.json', width: 88, height: 88)),
          ),
        const GuideAvatar(),
      ],
    ),
  );
}
