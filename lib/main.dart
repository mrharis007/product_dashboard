import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:product_dashboard/features/product/presentation/blocs/product_event.dart';
import 'core/routes/app_router.dart';
import 'core/theme/theme_cubit.dart';
import 'features/product/data/repositories/product_repository.dart';
import 'features/product/presentation/blocs/product_bloc.dart';

void main() {
  runApp(const ProductDashboardApp());
}

class ProductDashboardApp extends StatelessWidget {
  const ProductDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()),
        BlocProvider(
          create: (_) => ProductBloc(ProductRepository())..add(FetchProducts()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeData>(
        builder: (context, theme) {
          return MaterialApp.router(
            title: 'Product Dashboard',
            debugShowCheckedModeBanner: false,
            theme: theme,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}