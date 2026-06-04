import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/promotions/domain/entities/offer.dart';
import 'package:eagle_crm/features/promotions/domain/repositories/promotions_repository.dart';
import 'package:injectable/injectable.dart';

// Events
abstract class PromotionsEvent extends Equatable {
  const PromotionsEvent();
  @override
  List<Object?> get props => [];
}

class LoadOffers extends PromotionsEvent {
  final String tenantId;
  const LoadOffers(this.tenantId);
}

// States
abstract class PromotionsState extends Equatable {
  const PromotionsState();
  @override
  List<Object?> get props => [];
}

class PromotionsInitial extends PromotionsState {}
class PromotionsLoading extends PromotionsState {}
class OffersLoaded extends PromotionsState {
  final List<Offer> offers;
  const OffersLoaded(this.offers);
}
class PromotionsFailure extends PromotionsState {
  final String message;
  const PromotionsFailure(this.message);
}

@injectable
class PromotionsBloc extends Bloc<PromotionsEvent, PromotionsState> {
  final PromotionsRepository repository;

  PromotionsBloc(this.repository) : super(PromotionsInitial()) {
    on<LoadOffers>(_onLoadOffers);
  }

  Future<void> _onLoadOffers(LoadOffers event, Emitter<PromotionsState> emit) async {
    emit(PromotionsLoading());
    final result = await repository.getActiveOffers(event.tenantId);
    result.fold(
      (failure) => emit(PromotionsFailure(failure.message)),
      (offers) => emit(OffersLoaded(offers)),
    );
  }
}
