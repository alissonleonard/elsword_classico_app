// coverage:ignore-start
import 'package:elsword_classico_app/bloc_observer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> initServices() async {
  Bloc.observer = const AppBlocObserver();
}
// coverage:ignore-end
