/// The sound options a user can choose from. Android fixes a notification's
/// sound at the channel level, so each option has its own channel.
/// The "_v1" suffix lets us create fresh channels later if we ever need to.
enum NotificationSound {
  standard(
    label: 'Notification',
    channelId: 'sound_default_v1',
    channelName: 'Default sound',
  ),
  
  alarm(
    label: 'Alarm',
    channelId: 'sound_alarm_v1',
    channelName: 'Alarm sound',
  ),

  azan(
  label: 'Azan 1',
  channelId: 'sound_azan_v1',
  channelName: 'Azan 1 sound',
  ),
  azan2(
    label: 'Azan 2',
    channelId: 'sound_azan2_v1',
    channelName: 'Azan 2 sound',
  ),
  azan3(
    label: 'Azan 3',
    channelId: 'sound_azan3_v1',
    channelName: 'Azan 3 sound',
  ),
  azan4(
    label: 'Azan 4',
    channelId: 'sound_azan4_v1',
    channelName: 'Azan 4 sound',
  ),
  azan5(
    label: 'Azan 5',
    channelId: 'sound_azan5_v1',
    channelName: 'Azan 5 sound',
  );

  const NotificationSound({
    required this.label,
    required this.channelId,
    required this.channelName,
  });

  final String label;
  final String channelId;
  final String channelName;

  static const String channelDescription = 'Prayer and reminder notifications';
    /// The sound every new alert starts with.
  static const NotificationSound defaultChoice = alarm;

  /// Used later when saving the user's choice.
  static NotificationSound fromName(String? name) {
    for (final s in values) {
      if (s.name == name) return s;
    }
    return defaultChoice;
  }
}