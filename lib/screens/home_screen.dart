import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/auth_bloc.dart';
import '../blocs/calculator_bloc.dart';
import '../models/user_model.dart';
import '../repositories/trip_repository.dart';

class HomeScreen extends StatelessWidget {
  final User user;

  const HomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CalculatorBloc(
        tripRepository: context.read<TripRepository>(),
      )..add(LoadWeeklyTrips(user.mobileNumber)),
      child: HomeScreenContent(user: user),
    );
  }
}

class HomeScreenContent extends StatefulWidget {
  final User user;
  const HomeScreenContent({super.key, required this.user});

  @override
  State<HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<HomeScreenContent> {
  final _earningsController = TextEditingController();
  final _cashController = TextEditingController();
  final _tollsController = TextEditingController();
  final _ridesController = TextEditingController();
  final _ratesController = TextEditingController();

  @override
  void dispose() {
    _earningsController.dispose();
    _cashController.dispose();
    _tollsController.dispose();
    _ridesController.dispose();
    _ratesController.dispose();
    super.dispose();
  }

  void _onInputChanged(BuildContext context) {
    context.read<CalculatorBloc>().add(InputsChanged(
          totalEarnings: double.tryParse(_earningsController.text),
          cashCollected: double.tryParse(_cashController.text),
          totalTolls: double.tryParse(_tollsController.text),
          totalRides: int.tryParse(_ridesController.text),
          ridesRates: double.tryParse(_ratesController.text),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Rent Calc'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
            },
          ),
        ],
      ),
      body: BlocConsumer<CalculatorBloc, CalculatorState>(
        listener: (context, state) {
          if (state.status == CalculatorStatus.saved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Record saved successfully!')),
            );
            // Clear inputs if needed, or keep them
            _earningsController.clear();
            _cashController.clear();
            _tollsController.clear();
            _ridesController.clear();
            _ratesController.clear();
            // Reset bloc state inputs? Or just let the clear trigger change?
            // The clear triggers listeners? No, controllers don't auto-trigger bloc unless we add listeners.
            // I'll manually reset bloc inputs if I want to clear UI state.
            context.read<CalculatorBloc>().add(const InputsChanged(
              totalEarnings: 0,
              cashCollected: 0,
              totalTolls: 0,
              totalRides: 0,
              ridesRates: 0,
            ));
          } else if (state.status == CalculatorStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'Error saving')),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildWeeklyCard(state.weeklyTrips),
                const SizedBox(height: 16),
                _buildInputSection(context),
                const SizedBox(height: 24),
                _buildResultsSection(state),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: state.status == CalculatorStatus.saving
                      ? null
                      : () {
                          context
                              .read<CalculatorBloc>()
                              .add(SaveRecord(widget.user.mobileNumber));
                        },
                  icon: const Icon(Icons.save),
                  label: state.status == CalculatorStatus.saving
                      ? const Text('Saving...')
                      : const Text('Save Daily Record'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeeklyCard(int trips) {
    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Weekly Total Trips',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              '$trips',
              style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue),
            ),
            const Text('(Resets Sunday 4 AM)',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildInputSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTextField(
                _earningsController, 'Total Earnings', Icons.attach_money, context),
            const SizedBox(height: 12),
            _buildTextField(
                _cashController, 'Cash Collected', Icons.money, context),
            const SizedBox(height: 12),
            _buildTextField(_tollsController, 'Total Tolls', Icons.commute, context),
            const SizedBox(height: 12),
            _buildTextField(
                _ridesController, 'Total Rides', Icons.directions_car, context,
                isInt: true),
            const SizedBox(height: 12),
            _buildTextField(
                _ratesController, 'Rides Rates', Icons.trending_up, context),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      IconData icon, BuildContext context,
      {bool isInt = false}) {
    return TextField(
      controller: controller,
      keyboardType:
          isInt ? TextInputType.number : const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      onChanged: (_) => _onInputChanged(context),
    );
  }

  Widget _buildResultsSection(CalculatorState state) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildResultCard(
                'Excess Cash',
                state.excessCash,
                Colors.green,
                Icons.account_balance_wallet,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildResultCard(
                'Service Fees',
                state.serviceFees,
                Colors.orange,
                Icons.percent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResultCard(
      String title, double value, Color color, IconData icon) {
    return Card(
      elevation: 4,
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(title,
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(
              value.toStringAsFixed(2),
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
