import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";

/// 등장 애니메이션을 할지: OS의 동작 줄이기 설정이면 false.
bool useAppEntrance() => !MediaQuery.disableAnimationsOf(useContext());
