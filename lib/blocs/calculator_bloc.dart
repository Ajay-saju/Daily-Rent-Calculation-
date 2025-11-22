import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../models/daily_record_model.dart';
import '../repositories/trip_repository.dart';

// Events
abstract class CalculatorEvent extends Equatable {
  const CalculatorEvent();
  @override
  List<Object> get props => [];
}

class InputsChanged extends CalculatorEvent {
  final double? totalEarnings;
  final double? cashCollected;
  final double? totalTolls;
  final int? totalRides;
  final double? ridesRates;

  const InputsChanged({
    this.totalEarnings,
    this.cashCollected,
    this.totalTolls,
    this.totalRides,
    this.ridesRates,
  });

  @override
  List<Object> get props => [
        totalEarnings ?? 0,
        cashCollected ?? 0,
        totalTolls ?? 0,
        totalRides ?? 0,
        ridesRates ?? 0,
      ];
}

class SaveRecord extends CalculatorEvent {
  final String mobileNumber;
  const SaveRecord(this.mobileNumber);
}

class LoadWeeklyTrips extends CalculatorEvent {
  final String mobileNumber;
  const LoadWeeklyTrips(this.mobileNumber);
}

// State
enum CalculatorStatus { initial, updated, saving, saved, error }

class CalculatorState extends Equatable {
  final double totalEarnings;
  final double cashCollected;
  final double totalTolls;
  final int totalRides;
  final double ridesRates;
  
  final double excessCash;
  final double serviceFees;
  final int weeklyTrips;
  
  final CalculatorStatus status;
  final String? errorMessage;

  const CalculatorState({
    this.totalEarnings = 0,
    this.cashCollected = 0,
    this.totalTolls = 0,
    this.totalRides = 0,
    this.ridesRates = 0,
    this.excessCash = 0,
    this.serviceFees = 0,
    this.weeklyTrips = 0,
    this.status = CalculatorStatus.initial,
    this.errorMessage,
  });

  CalculatorState copyWith({
    double? totalEarnings,
    double? cashCollected,
    double? totalTolls,
    int? totalRides,
    double? ridesRates,
    double? excessCash,
    double? serviceFees,
    int? weeklyTrips,
    CalculatorStatus? status,
    String? errorMessage,
  }) {
    return CalculatorState(
      totalEarnings: totalEarnings ?? this.totalEarnings,
      cashCollected: cashCollected ?? this.cashCollected,
      totalTolls: totalTolls ?? this.totalTolls,
      totalRides: totalRides ?? this.totalRides,
      ridesRates: ridesRates ?? this.ridesRates,
      excessCash: excessCash ?? this.excessCash,
      serviceFees: serviceFees ?? this.serviceFees,
      weeklyTrips: weeklyTrips ?? this.weeklyTrips,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        totalEarnings,
        cashCollected,
        totalTolls,
        totalRides,
        ridesRates,
        excessCash,
        serviceFees,
        weeklyTrips,
        status,
        errorMessage,
      ];
}

// Bloc
class CalculatorBloc extends Bloc<CalculatorEvent, CalculatorState> {
  final TripRepository tripRepository;

  CalculatorBloc({required this.tripRepository}) : super(const CalculatorState()) {
    on<InputsChanged>(_onInputsChanged);
    on<SaveRecord>(_onSaveRecord);
    on<LoadWeeklyTrips>(_onLoadWeeklyTrips);
  }

  void _onInputsChanged(InputsChanged event, Emitter<CalculatorState> emit) {
    final earnings = event.totalEarnings ?? state.totalEarnings;
    final cash = event.cashCollected ?? state.cashCollected;
    final tolls = event.totalTolls ?? state.totalTolls;
    final rides = event.totalRides ?? state.totalRides;
    final rates = event.ridesRates ?? state.ridesRates;

    // Calculations
    // Excess Cash = Cash Collected - Total Earnings - Tolls
    final excess = cash - earnings - tolls;
    
    // Service Fees = Total Earnings * 14%
    final fees = earnings * 0.14;

    emit(state.copyWith(
      totalEarnings: earnings,
      cashCollected: cash,
      totalTolls: tolls,
      totalRides: rides,
      ridesRates: rates,
      excessCash: excess,
      serviceFees: fees,
      status: CalculatorStatus.updated,
    ));
  }

  Future<void> _onSaveRecord(SaveRecord event, Emitter<CalculatorState> emit) async {
    emit(state.copyWith(status: CalculatorStatus.saving));
    try {
      final record = DailyRecord(
        id: const Uuid().v4(),
        mobileNumber: event.mobileNumber,
        date: DateTime.now(),
        totalEarnings: state.totalEarnings,
        cashCollected: state.cashCollected,
        totalTolls: state.totalTolls,
        totalRides: state.totalRides,
        ridesRates: state.ridesRates,
        excessCash: state.excessCash,
        serviceFees: state.serviceFees,
      );

      await tripRepository.saveDailyRecord(record);
      
      // Reload weekly trips after save
      add(LoadWeeklyTrips(event.mobileNumber));
      
      emit(state.copyWith(status: CalculatorStatus.saved));
    } catch (e) {
      emit(state.copyWith(status: CalculatorStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadWeeklyTrips(LoadWeeklyTrips event, Emitter<CalculatorState> emit) async {
    try {
      final trips = await tripRepository.getWeeklyTrips(event.mobileNumber);
      emit(state.copyWith(weeklyTrips: trips));
    } catch (e) {
      // Handle error silently or show?
      print("Error loading weekly trips: $e");
    }
  }
}
