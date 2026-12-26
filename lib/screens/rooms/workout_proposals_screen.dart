
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/room_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/workout_service.dart';

class WorkoutProposalsScreen extends StatefulWidget {
  final RoomModel room;

  const WorkoutProposalsScreen({
    super.key,
    required this.room,
  });

  @override
  State<WorkoutProposalsScreen> createState() =>
      _WorkoutProposalsScreenState();
}

class _WorkoutProposalsScreenState
    extends State<WorkoutProposalsScreen> {
  final WorkoutService _workoutService = WorkoutService();

  List<Map<String, dynamic>> _proposals = [];
  bool _isLoading = true;
  String? _processingId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProposals();
  }

  Future<void> _loadProposals() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final proposals = await _workoutService.getPendingProposals(
        widget.room.roomId,
      );

      if (!mounted) return;

      setState(() {
        _proposals = proposals;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _reviewProposal({
    required String proposalId,
    required bool approve,
  }) async {
    final user = context.read<AuthProvider>().user;

    if (user == null) {
      _showMessage('Please login again.');
      return;
    }

    setState(() {
      _processingId = proposalId;
    });

    try {
      await _workoutService.reviewProposal(
        roomId: widget.room.roomId,
        proposalId: proposalId,
        adminId: user.uid,
        approve: approve,
      );

      if (!mounted) return;

      _showMessage(
        approve
            ? 'Workout proposal approved successfully.'
            : 'Workout proposal rejected.',
      );

      await _loadProposals();
    } catch (e) {
      if (!mounted) return;
      _showMessage('Could not review proposal: $e');
    } finally {
      if (mounted) {
        setState(() {
          _processingId = null;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildProposalCard(Map<String, dynamic> proposal) {
    final proposalId = proposal['id']?.toString() ?? '';
    final days = proposal['days'] is List
        ? proposal['days'] as List
        : [];

    final isProcessing = _processingId == proposalId;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.fitness_center),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Workout Proposal',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const Chip(
                  label: Text('Pending'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Submitted by: ${proposal['createdBy'] ?? 'Unknown'}'),
            Text('Workout days: ${days.length}'),
            const Divider(height: 24),
            ...days.map((day) {
              if (day is! Map) return const SizedBox.shrink();

              final dayName = day['dayName']?.toString() ?? 'Workout Day';
              final muscles = day['muscleGroups'] is List
                  ? (day['muscleGroups'] as List).join(', ')
                  : '';
              final exercises = day['exercises'] is List
                  ? day['exercises'] as List
                  : [];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (muscles.isNotEmpty)
                      Text('Muscles: $muscles'),
                    Text('Exercises: ${exercises.length}'),
                    ...exercises.map((exercise) {
                      if (exercise is! Map) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(
                          left: 12,
                          top: 3,
                        ),
                        child: Text(
                          '• ${exercise['name'] ?? 'Exercise'}',
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
            const Divider(height: 24),
            if (isProcessing)
              const Center(
                child: CircularProgressIndicator(),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _reviewProposal(
                        proposalId: proposalId,
                        approve: false,
                      ),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _reviewProposal(
                        proposalId: proposalId,
                        approve: true,
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Proposals'),
        actions: [
          IconButton(
            onPressed: _loadProposals,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadProposals,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : _proposals.isEmpty
                  ? RefreshIndicator(
                      onRefresh: _loadProposals,
                      child: ListView(
                        children: const [
                          SizedBox(height: 180),
                          Center(
                            child: Text(
                              'No pending workout proposals.',
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadProposals,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _proposals.length,
                        itemBuilder: (context, index) {
                          return _buildProposalCard(
                            _proposals[index],
                          );
                        },
                      ),
                    ),
    );
  }
}
