import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'features/routing/data/repositories/routing_repository_impl.dart';
import 'features/routing/domain/usecases/get_route_between_points.dart';
import 'features/routing/presentation/bloc/routing_bloc.dart';
import 'features/search/data/repositories/search_repository_impl.dart';
import 'features/search/domain/usecases/search_places_usecase.dart';
import 'features/search/presentation/bloc/search_bloc.dart';
import 'features/tracking/data/repositories/tracking_repository_impl.dart';
import 'features/tracking/domain/usecases/get_current_location_usecase.dart';
import 'features/tracking/presentation/bloc/tracking_bloc.dart';
import 'features/tracking/presentation/bloc/tracking_event.dart';
import 'home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => TrackingBloc(
            getCurrentLocationUseCase: GetCurrentLocationUsecase(TrackingRepositoryImpl()),
          )..add(FetchLocationPressed()),
        ),
        BlocProvider(
          create: (_) => RoutingBloc(
            getRouteUseCase: GetRouteBetweenPointsUseCase(RoutingRepositoryImpl()),
          ),
        ),
        BlocProvider(
          create: (_) => SearchBloc(
            searchPlacesUseCase: SearchPlacesUseCase(SearchRepositoryImpl()),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Smart Key GPS',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        home: const HomeScreen(),
      ),
    );
  }
}
