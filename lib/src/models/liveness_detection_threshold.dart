abstract class LivenessDetectionThreshold {
  const LivenessDetectionThreshold();
}

class LivenessThresholdSmile extends LivenessDetectionThreshold {
  const LivenessThresholdSmile({this.probability = 0.75});
  final double probability;
}

class LivenessThresholdBlink extends LivenessDetectionThreshold {
  const LivenessThresholdBlink({
    this.leftEyeProbability = 0.25,
    this.rightEyeProbability = 0.25,
  });
  final double leftEyeProbability;
  final double rightEyeProbability;
}

class LivenessThresholdHead extends LivenessDetectionThreshold {
  const LivenessThresholdHead({this.rotationAngle = 45.0});
  final double rotationAngle;
}
