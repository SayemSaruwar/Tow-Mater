import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../core/config/app_config.dart';
import '../data/providers/providers.dart';
import '../data/repositories/repositories.dart';

List<SingleChildWidget> buildAppProviders() {
  // Currently only mock repositories exist; AppConfig.isMockMode gates future backends.
  assert(AppConfig.isMockMode || !AppConfig.isMockMode);

  return [
    Provider<AssessmentRepository>(
      create: (_) => MockAssessmentRepository(),
    ),
    Provider<OfferRepository>(
      create: (_) => MockOfferRepository(),
    ),
    Provider<OrderRepository>(
      create: (_) => MockOrderRepository(),
    ),
    Provider<HandlerRepository>(
      create: (_) => MockHandlerRepository(),
    ),
    Provider<MarketplaceRepository>(
      create: (_) => MockMarketplaceRepository(),
    ),
    Provider<QuestionnaireRepository>(
      create: (_) => MockQuestionnaireRepository(),
    ),
    Provider<ProfileRepository>(
      create: (_) => MockProfileRepository(),
    ),
    ChangeNotifierProvider<AssessmentProvider>(
      create: (context) =>
          AssessmentProvider(context.read<AssessmentRepository>())..load(),
    ),
    ChangeNotifierProvider<OfferProvider>(
      create: (context) => OfferProvider(context.read<OfferRepository>()),
    ),
    ChangeNotifierProvider<OrderProvider>(
      create: (context) => OrderProvider(context.read<OrderRepository>())..load(),
    ),
    ChangeNotifierProvider<HandlerProvider>(
      create: (context) =>
          HandlerProvider(context.read<HandlerRepository>())..load(),
    ),
    ChangeNotifierProvider<MarketplaceProvider>(
      create: (context) =>
          MarketplaceProvider(context.read<MarketplaceRepository>())..load(),
    ),
    ChangeNotifierProvider<QuestionnaireProvider>(
      create: (context) =>
          QuestionnaireProvider(context.read<QuestionnaireRepository>()),
    ),
    ChangeNotifierProvider<ProfileProvider>(
      create: (context) =>
          ProfileProvider(context.read<ProfileRepository>()),
    ),
  ];
}
