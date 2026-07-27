import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'features/tracking/data/repositories/tracking_repository_impl.dart';
import 'features/tracking/domain/usecases/get_current_location_usecase.dart';
import 'features/tracking/domain/usecases/find_vehicle_usecase.dart';
import 'features/tracking/domain/usecases/call_vehicle_usecase.dart';
import 'features/tracking/domain/usecases/get_route_points_usecase.dart';
import 'features/tracking/domain/usecases/update_relative_phone_usecase.dart';
import 'features/tracking/domain/usecases/update_owner_phone_usecase.dart';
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
    final trackingRepository = TrackingRepositoryImpl();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => TrackingBloc(
            getCurrentLocationUseCase: GetCurrentLocationUsecase(trackingRepository),
            findVehicleUseCase: FindVehicleUseCase(trackingRepository),
            callVehicleUseCase: CallVehicleUseCase(trackingRepository),
            getRoutePointsUseCase: GetRoutePointsUseCase(trackingRepository),
            updateRelativePhoneUseCase: UpdateRelativePhoneUseCase(trackingRepository),
            updateOwnerPhoneUseCase: UpdateOwnerPhoneUseCase(trackingRepository),
          )..add(FetchLocationPressed()),
        ),
      ],
      child: MaterialApp(
        title: 'Smart Key GPS',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.teal,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
