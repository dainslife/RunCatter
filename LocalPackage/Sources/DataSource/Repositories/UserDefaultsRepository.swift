/*
 UserDefaultsRepository.swift
 DataSource

 Created by Takuto Nakamura on 2026/05/05.
 Copyright 2026 Kyome22 (Takuto Nakamura)

 Licensed under the Apache License, Version 2.0 (the "License");
 you may not use this file except in compliance with the License.
 You may obtain a copy of the License at

 http://www.apache.org/licenses/LICENSE-2.0

 Unless required by applicable law or agreed to in writing, software
 distributed under the License is distributed on an "AS IS" BASIS,
 WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 See the License for the specific language governing permissions and
 limitations under the License.
 */

import Foundation

public struct UserDefaultsRepository: Sendable {
    private var userDefaultsClient: UserDefaultsClient

    public var runnerID: Runner.ID {
        get { userDefaultsClient.string(.runnerID) ?? RunnerKind.cat.id }
        nonmutating set { userDefaultsClient.set(newValue, .runnerID) }
    }

    public var speedDecreasesUnderLoad: Bool {
        get { userDefaultsClient.bool(.speedDecreasesUnderLoad) }
        nonmutating set { userDefaultsClient.set(newValue, .speedDecreasesUnderLoad) }
    }

    public var isFlippedHorizontally: Bool {
        get { userDefaultsClient.bool(.isFlippedHorizontally) }
        nonmutating set { userDefaultsClient.set(newValue, .isFlippedHorizontally) }
    }

    public var usesAccentColor: Bool {
        get { userDefaultsClient.bool(.usesAccentColor) }
        nonmutating set { userDefaultsClient.set(newValue, .usesAccentColor) }
    }

    public var updateInterval: UpdateInterval {
        get { UpdateInterval(rawValue: userDefaultsClient.integer(.updateInterval)) ?? .default }
        nonmutating set { userDefaultsClient.set(newValue.rawValue, .updateInterval) }
    }

    public var systemMetricsConfiguration: SystemMetricsConfiguration {
        get { decodedValue(.systemMetricsConfiguration) ?? .default }
        nonmutating set { setEncodedValue(newValue, .systemMetricsConfiguration) }
    }

    public var hasShownOnboarding: Bool {
        get { userDefaultsClient.bool(.hasShownOnboarding) }
        nonmutating set { userDefaultsClient.set(newValue, .hasShownOnboarding) }
    }

    public var showsMetricsBar: Bool {
        get { userDefaultsClient.bool(.showsMetricsBar) }
        nonmutating set { userDefaultsClient.set(newValue, .showsMetricsBar) }
    }

    public var metricsBarConfiguration: MetricsBarConfiguration {
        get { decodedValue(.metricsBarConfiguration) ?? .default }
        nonmutating set { setEncodedValue(newValue, .metricsBarConfiguration) }
    }

    public var customMetricsConfiguration: CustomMetricsConfiguration {
        get { decodedValue(.customMetricsConfiguration) ?? .empty }
        nonmutating set { setEncodedValue(newValue, .customMetricsConfiguration) }
    }

    public var ramFillConfiguration: RamFillConfiguration {
        get { (decodedValue(.ramFillConfiguration) ?? RamFillConfiguration.default).normalized() }
        nonmutating set { setEncodedValue(newValue, .ramFillConfiguration) }
    }

    public var notifiesNewRunners: Bool {
        get { userDefaultsClient.bool(.notifiesNewRunners) }
        nonmutating set { userDefaultsClient.set(newValue, .notifiesNewRunners) }
    }

    public var latestKnownRunnerReleasedDate: Date? {
        get { userDefaultsClient.object(.latestKnownRunnerReleasedDate) as? Date }
        nonmutating set { userDefaultsClient.set(newValue, .latestKnownRunnerReleasedDate) }
    }

    public init(_ userDefaultsClient: UserDefaultsClient) {
        self.userDefaultsClient = userDefaultsClient
        if ProcessInfo.needsResetUserDefaults {
            userDefaultsClient.removePersistentDomain(Bundle.main.bundleIdentifier!)
        }
        userDefaultsClient.register([
            .runnerID: RunnerKind.cat.id,
            .speedDecreasesUnderLoad: false,
            .isFlippedHorizontally: false,
            .usesAccentColor: false,
            .updateInterval: UpdateInterval.default.rawValue,
            .notifiesNewRunners: true,
        ])
        if ProcessInfo.needsShowAllData {
            showAllData()
        }
    }

    private func showAllData() {
        guard let dict = userDefaultsClient.persistentDomain(Bundle.main.bundleIdentifier!) else {
            return
        }
        for (key, value) in dict.sorted(by: { $0.0 < $1.0 }) {
            Swift.print("\(key) => \(value)")
        }
    }

    private func decodedValue<Value: Decodable>(_ key: String) -> Value? {
        guard let data = userDefaultsClient.data(key) else { return nil }
        return try? JSONDecoder().decode(Value.self, from: data)
    }

    private func setEncodedValue<Value: Encodable>(_ value: Value, _ key: String) {
        if let data = try? JSONEncoder().encode(value) {
            userDefaultsClient.set(data, key)
        } else {
            userDefaultsClient.removeObject(key)
        }
    }
}
