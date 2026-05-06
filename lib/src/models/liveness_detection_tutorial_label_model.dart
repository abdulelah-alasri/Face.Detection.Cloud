class LivenessDetectionTutorialLabelModel {
  String? title;
  String? startButton;
  List<LivenessDetectionTutorialInstruction> instructions;

  LivenessDetectionTutorialLabelModel({
    this.title,
    this.startButton,
    List<LivenessDetectionTutorialInstruction>? instructions,
  }) : instructions = instructions ?? [];
}

class LivenessDetectionTutorialInstruction {
  final String? title;
  final String? description;

  const LivenessDetectionTutorialInstruction({this.title, this.description});
}
