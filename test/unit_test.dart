import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:daily_rent_calc/blocs/calculator_bloc.dart';
import 'package:daily_rent_calc/repositories/trip_repository.dart';

class MockTripRepository extends Mock implements TripRepository {}

void main() {
  group('CalculatorBloc', () {
    late CalculatorBloc calculatorBloc;
    late MockTripRepository mockTripRepository;

    setUp(() {
      mockTripRepository = MockTripRepository();
      calculatorBloc = CalculatorBloc(tripRepository: mockTripRepository);
    });

    tearDown(() {
      calculatorBloc.close();
    });

    test('initial state is correct', () {
      expect(calculatorBloc.state, const CalculatorState());
    });

    blocTest<CalculatorBloc, CalculatorState>(
      'calculates Excess Cash and Service Fees correctly',
      build: () => calculatorBloc,
      act: (bloc) => bloc.add(const InputsChanged(
        totalEarnings: 1000,
        cashCollected: 1500,
        totalTolls: 200,
        totalRides: 10,
        ridesRates: 5,
      )),
      expect: () => [
        const CalculatorState(
          totalEarnings: 1000,
          cashCollected: 1500,
          totalTolls: 200,
          totalRides: 10,
          ridesRates: 5,
          // Excess = 1500 - 1000 - 200 = 300
          excessCash: 300,
          // Fees = 1000 * 0.14 = 140
          serviceFees: 140,
          status: CalculatorStatus.updated,
        ),
      ],
    );

    blocTest<CalculatorBloc, CalculatorState>(
      'updates calculations when only one input changes',
      build: () => calculatorBloc,
      seed: () => const CalculatorState(
        totalEarnings: 1000,
        cashCollected: 1500,
        totalTolls: 200,
        excessCash: 300,
        serviceFees: 140,
      ),
      act: (bloc) => bloc.add(const InputsChanged(
        totalTolls: 300, // Increased tolls by 100
      )),
      expect: () => [
        const CalculatorState(
          totalEarnings: 1000,
          cashCollected: 1500,
          totalTolls: 300,
          // Excess = 1500 - 1000 - 300 = 200
          excessCash: 200,
          serviceFees: 140, // Unchanged
          status: CalculatorStatus.updated,
        ),
      ],
    );
  });
}
