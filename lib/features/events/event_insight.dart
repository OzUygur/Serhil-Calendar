import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/labels.dart';
import '../../core/utils/date_text.dart';
import '../../data/models/calendar_event.dart';
import '../../data/repositories/providers.dart';
import '../../services/weather_commute_service.dart';

class EventInsight {
  const EventInsight({this.weather, this.commute});
  final HourlyWeather? weather;
  final CommutePlan? commute;
}

/// Weather at the event's place/time + "leave by" time, keyed by
/// (event id, occurrence start).
final eventInsightProvider = FutureProvider.family<EventInsight?, (String, DateTime)>((ref, key) async {
  final event = ref.watch(eventsProvider).where((e) => e.id == key.$1).firstOrNull;
  if (event == null || event.allDay) return null;
  final settings = ref.watch(settingsProvider);
  final now = ref.read(clockProvider)();
  if (key.$2.isBefore(now) || key.$2.difference(now).inDays > 6) return null;
  final lat = event.location?.latitude ?? settings.homeLatitude;
  final lng = event.location?.longitude ?? settings.homeLongitude;
  HourlyWeather? weather;
  try {
    weather = await ref.read(weatherServiceProvider).at(lat, lng, key.$2);
  } catch (_) {
    weather = null; // offline: still show the commute estimate
  }
  final commute = await ref.read(commuteServiceProvider).plan(
        event: event,
        start: key.$2,
        fromLat: settings.homeLatitude,
        fromLng: settings.homeLongitude,
        weather: weather,
      );
  if (weather == null && commute == null) return null;
  return EventInsight(weather: weather, commute: commute);
});

/// Weather + commute chips shown on event cards.
class EventInsightChips extends ConsumerWidget {
  const EventInsightChips({super.key, required this.occurrence});
  final EventOccurrence occurrence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insight = ref.watch(eventInsightProvider((occurrence.event.id, occurrence.start))).value;
    if (insight == null) return const SizedBox.shrink();
    final l = context.l10n;
    final dt = DateText.of(context);
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelSmall;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 10,
        runSpacing: 4,
        children: [
          if (insight.weather != null)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(weatherIcon(insight.weather!.condition), size: 14, color: scheme.secondary),
              const SizedBox(width: 4),
              Text('${insight.weather!.temperatureC.round()}° ${l.weatherLabel(insight.weather!.condition)}', style: style),
            ]),
          if (insight.commute != null)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(travelIcon(occurrence.event.travelMode), size: 14, color: scheme.primary),
              const SizedBox(width: 4),
              Text(
                '${l.leaveBy(dt.time(insight.commute!.leaveAt))} · ${l.travelMinutes(insight.commute!.travel.inMinutes)}',
                style: style?.copyWith(fontWeight: FontWeight.w700),
              ),
            ]),
        ],
      ),
    );
  }
}
