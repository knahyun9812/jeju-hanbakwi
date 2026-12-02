import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/culture_store.dart';
import '../widgets/state_views.dart';

/// 임시 화면: 서버에서 문화생활 자료를 받았는지만 보여 줍니다. 다음 단계에서 웹과 같은 화면으로 바꿉니다.
class FestivalsScreen extends StatelessWidget {
  const FestivalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).store;
    return SafeArea(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) => switch (store.status) {
          LoadStatus.loading => const LoadingView(message: FestivalText.loading),
          LoadStatus.error => ErrorView(message: FestivalText.loadError, onRetry: store.load),
          LoadStatus.ready => Center(child: Text('문화생활 ${store.festivals.length}곳을 불러왔어요')),
        },
      ),
    );
  }
}
