class AgentLog {
  final String agent;
  final String action;
  final String decision;
  final String reasoning;
  final String timestamp;
  final int timeTakenMs;
  final String? step;

  AgentLog({
    required this.agent,
    required this.action,
    required this.decision,
    required this.reasoning,
    required this.timestamp,
    required this.timeTakenMs,
    this.step,
  });

  factory AgentLog.fromJson(Map<String, dynamic> json) {
    return AgentLog(
      agent: json['agent']?.toString() ?? json['agentName']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      decision:
          json['decision']?.toString() ?? json['result']?.toString() ?? '',
      reasoning:
          json['reasoning']?.toString() ?? json['details']?.toString() ?? '',
      timestamp:
          json['timestamp']?.toString() ?? DateTime.now().toIso8601String(),
      timeTakenMs: (json['timeTakenMs'] as num?)?.toInt() ??
          (json['duration'] as num?)?.toInt() ??
          0,
      step: json['step']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'agent': agent,
        'action': action,
        'decision': decision,
        'reasoning': reasoning,
        'timestamp': timestamp,
        'timeTakenMs': timeTakenMs,
        'step': step,
      };
}
