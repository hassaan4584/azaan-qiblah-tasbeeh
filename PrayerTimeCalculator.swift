//
//  PrayerTimeCalculator.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation

enum PrayerTimeCalculator {
    private struct PrayerMoments {
        let fajr: Date
        let sunrise: Date
        let dhuhr: Date
        let asr: Date
        let maghrib: Date
        let isha: Date
    }

    static func schedule(
        for date: Date,
        coordinates: PrayerCoordinates,
        method: PrayerCalculationMethod,
        timeZone: TimeZone = .current
    ) -> DailyPrayerSchedule {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        let startOfDay = calendar.startOfDay(for: date)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? startOfDay.addingTimeInterval(86_400)
        let todayMoments = moments(for: startOfDay, coordinates: coordinates, method: method, timeZone: timeZone)
        let tomorrowMoments = moments(for: tomorrow, coordinates: coordinates, method: method, timeZone: timeZone)

        let windows = [
            PrayerTimeWindow(prayer: .fajr, startTime: todayMoments.fajr, endTime: todayMoments.sunrise),
            PrayerTimeWindow(prayer: .dhuhr, startTime: todayMoments.dhuhr, endTime: todayMoments.asr),
            PrayerTimeWindow(prayer: .asr, startTime: todayMoments.asr, endTime: todayMoments.maghrib),
            PrayerTimeWindow(prayer: .maghrib, startTime: todayMoments.maghrib, endTime: todayMoments.isha),
            PrayerTimeWindow(prayer: .isha, startTime: todayMoments.isha, endTime: tomorrowMoments.fajr)
        ]

        return DailyPrayerSchedule(date: startOfDay, timeZone: timeZone, windows: windows)
    }

    private static func moments(
        for date: Date,
        coordinates: PrayerCoordinates,
        method: PrayerCalculationMethod,
        timeZone: TimeZone
    ) -> PrayerMoments {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        let startOfDay = calendar.startOfDay(for: date)
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: startOfDay) ?? 1
        let gamma = 2.0 * Double.pi / 365.0 * (Double(dayOfYear) - 1.0)
        let equationOfTime = 229.18 * (
            0.000075
            + 0.001868 * cos(gamma)
            - 0.032077 * sin(gamma)
            - 0.014615 * cos(2.0 * gamma)
            - 0.040849 * sin(2.0 * gamma)
        )
        let declination = 0.006918
            - 0.399912 * cos(gamma)
            + 0.070257 * sin(gamma)
            - 0.006758 * cos(2.0 * gamma)
            + 0.000907 * sin(2.0 * gamma)
            - 0.002697 * cos(3.0 * gamma)
            + 0.00148 * sin(3.0 * gamma)

        let timeZoneOffsetMinutes = Double(timeZone.secondsFromGMT(for: startOfDay)) / 60.0
        let solarNoonMinutes = 720.0 - (4.0 * coordinates.longitude) - equationOfTime + timeZoneOffsetMinutes
        let sunriseSunsetAngle = -0.833
        let sunriseOffset = hourAngleMinutes(
            forSolarAltitude: sunriseSunsetAngle,
            latitude: coordinates.latitude,
            declination: declination
        )
        let fajrOffset = hourAngleMinutes(
            forSolarAltitude: -method.fajrAngle,
            latitude: coordinates.latitude,
            declination: declination
        )
        let dhuhrMinutes = solarNoonMinutes + 1.0
        let asrAltitude = asrSolarAltitude(
            latitude: coordinates.latitude,
            declination: declination,
            shadowFactor: method.asrShadowFactor
        )
        let asrOffset = hourAngleMinutes(
            forSolarAltitude: asrAltitude,
            latitude: coordinates.latitude,
            declination: declination
        )

        let maghribMinutes = solarNoonMinutes + sunriseOffset
        let ishaMinutes: Double
        if let interval = method.ishaIntervalMinutes {
            ishaMinutes = maghribMinutes + interval
        } else {
            let ishaOffset = hourAngleMinutes(
                forSolarAltitude: -(method.ishaAngle ?? 17.0),
                latitude: coordinates.latitude,
                declination: declination
            )
            ishaMinutes = solarNoonMinutes + ishaOffset
        }

        return PrayerMoments(
            fajr: Self.date(fromMinutesAfterMidnight: solarNoonMinutes - fajrOffset, startOfDay: startOfDay, calendar: calendar),
            sunrise: Self.date(fromMinutesAfterMidnight: solarNoonMinutes - sunriseOffset, startOfDay: startOfDay, calendar: calendar),
            dhuhr: Self.date(fromMinutesAfterMidnight: dhuhrMinutes, startOfDay: startOfDay, calendar: calendar),
            asr: Self.date(fromMinutesAfterMidnight: solarNoonMinutes + asrOffset, startOfDay: startOfDay, calendar: calendar),
            maghrib: Self.date(fromMinutesAfterMidnight: maghribMinutes, startOfDay: startOfDay, calendar: calendar),
            isha: Self.date(fromMinutesAfterMidnight: ishaMinutes, startOfDay: startOfDay, calendar: calendar)
        )
    }

    private static func hourAngleMinutes(forSolarAltitude altitude: Double, latitude: Double, declination: Double) -> Double {
        let latitudeRadians = degreesToRadians(latitude)
        let altitudeRadians = degreesToRadians(altitude)
        let cosineHourAngle = (
            sin(altitudeRadians) - sin(latitudeRadians) * sin(declination)
        ) / (cos(latitudeRadians) * cos(declination))
        let hourAngle = acos(cosineHourAngle.clamped(to: -1.0...1.0))
        return radiansToDegrees(hourAngle) * 4.0
    }

    private static func asrSolarAltitude(latitude: Double, declination: Double, shadowFactor: Double) -> Double {
        let latitudeRadians = degreesToRadians(latitude)
        let angle = atan(1.0 / (shadowFactor + tan(abs(latitudeRadians - declination))))
        return radiansToDegrees(angle)
    }

    private static func date(fromMinutesAfterMidnight minutes: Double, startOfDay: Date, calendar: Calendar) -> Date {
        let seconds = Int((minutes * 60.0).rounded())
        return calendar.date(byAdding: .second, value: seconds, to: startOfDay) ?? startOfDay.addingTimeInterval(TimeInterval(seconds))
    }

    private static func degreesToRadians(_ degrees: Double) -> Double {
        degrees * .pi / 180.0
    }

    private static func radiansToDegrees(_ radians: Double) -> Double {
        radians * 180.0 / .pi
    }
}

private extension Comparable {
    func clamped(to limits: ClosedRange<Self>) -> Self {
        min(max(self, limits.lowerBound), limits.upperBound)
    }
}
