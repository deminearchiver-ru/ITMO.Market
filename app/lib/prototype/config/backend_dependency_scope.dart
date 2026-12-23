import 'dart:async';

import 'package:app/data/api/vending_api_client.dart';
import 'package:app/prototype/blocs/blocs.dart';
import 'package:app/flutter.dart';
import 'package:app/prototype/config/backend_install_coordinator.dart';
import 'package:app/prototype/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class const BackendDependencyScope({
  super.key,
  required final Uri baseUri,
  required final Widget child,
}) extends StatefulWidget {
  @override
  State<BackendDependencyScope> createState() => _BackendDependencyScopeState();
}

class _BackendDependencyScopeState extends State<BackendDependencyScope> {
  late final VendingApiClient _apiClient;
  late final AppRepository _appRepository;
  late final CategoryRepository _categoryRepository;
  late final BuildRepository _buildRepository;
  late final MockPackageInstallRepository _packageInstallRepository;

  @override
  void initState() {
    super.initState();
    _apiClient = VendingApiClient(baseUri: widget.baseUri);
    _appRepository = AppRepository(apiClient: _apiClient);
    _categoryRepository = CategoryRepository(apiClient: _apiClient);
    _buildRepository = BuildRepository(apiClient: _apiClient);
    _packageInstallRepository = MockPackageInstallRepository();
  }

  @override
  void dispose() {
    _apiClient.close();
    unawaited(_packageInstallRepository.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AppRepository>.value(value: _appRepository),
      RepositoryProvider<CategoryRepository>.value(value: _categoryRepository),
      RepositoryProvider<BuildRepository>.value(value: _buildRepository),
      RepositoryProvider<PackageInstallRepository>.value(
        value: _packageInstallRepository,
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider<ServerHealthCubit>(
          create: (context) {
            final cubit = ServerHealthCubit(
              appRepository: context.read<AppRepository>(),
            );
            unawaited(cubit.checkHealth());
            return cubit;
          },
        ),
        BlocProvider<CategoriesCubit>(
          create: (context) {
            final cubit = CategoriesCubit(
              categoryRepository: context.read<CategoryRepository>(),
            );
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider<AppInstallBloc>(
          create: (context) => AppInstallBloc(
            packageInstallRepository: context.read<PackageInstallRepository>(),
            buildRepository: context.read<BuildRepository>(),
          )..add(const AppInstallSubscriptionRequested()),
        ),
      ],
      child: BackendInstallCoordinator(child: widget.child),
    ),
  );
}
