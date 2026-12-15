import AllocatedUnfairLock
import Foundation
import Testing

@testable import DataSource

struct UserDefaultsRepositoryTests {
    private final class Storage: @unchecked Sendable {
        private let lock = NSLock()
        private var values = [String: Any]()

        subscript(key: String) -> Any? {
            get { lock.withLock { values[key] } }
            set { lock.withLock { values[key] = newValue } }
        }
    }

    private func makeClient(_ storage: Storage) -> UserDefaultsClient {
        testDependency(of: UserDefaultsClient.self) {
            $0.data = { storage[$0] as? Data }
            $0.set = { storage[$1] = $0 }
            $0.removeObject = { storage[$0] = nil }
        }
    }

    @Test
    func init_registers_notifiesNewRunners_as_enabled() throws {
        let registeredValue = AllocatedUnfairLock<Bool?>(initialState: nil)
        _ = UserDefaultsRepository(testDependency(of: UserDefaultsClient.self) {
            $0.register = { values in
                let value = values["NOTIFIES_NEW_RUNNERS"] as? Bool
                registeredValue.withLock { $0 = value }
            }
        })
        let notifiesNewRunners = try #require(registeredValue.withLock { $0 })
        #expect(notifiesNewRunners)
    }

    @Test
    func codable_settings_fall_back_to_defaults_when_nothing_is_stored() {
        let sut = UserDefaultsRepository(makeClient(Storage()))
        #expect(sut.ramFillConfiguration == .default)
        #expect(sut.systemMetricsConfiguration == .default)
        #expect(sut.metricsBarConfiguration == .default)
        #expect(sut.customMetricsConfiguration == .empty)
    }

    @Test
    func codable_settings_fall_back_to_defaults_when_stored_data_is_corrupted() {
        let storage = Storage()
        storage[.ramFillConfiguration] = Data("not json".utf8)
        let sut = UserDefaultsRepository(makeClient(storage))
        #expect(sut.ramFillConfiguration == .default)
    }

    @Test
    func ramFillConfiguration_round_trips_through_storage() {
        let storage = Storage()
        let sut = UserDefaultsRepository(makeClient(storage))
        var configuration = RamFillConfiguration.default
        configuration.showsOverloadOnly = true
        configuration.lowThreshold = 40
        configuration.normalColorHex = "#0A84FF"
        sut.ramFillConfiguration = configuration
        #expect(storage[.ramFillConfiguration] is Data)
        #expect(sut.ramFillConfiguration == configuration)
    }

    @Test
    func ramFillConfiguration_normalizes_inverted_stored_thresholds() throws {
        let storage = Storage()
        var stored = RamFillConfiguration.default
        stored.lowThreshold = 90
        stored.highThreshold = 70
        storage[.ramFillConfiguration] = try JSONEncoder().encode(stored)
        let sut = UserDefaultsRepository(makeClient(storage))
        #expect(sut.ramFillConfiguration.lowThreshold == 69)
        #expect(sut.ramFillConfiguration.highThreshold == 70)
    }
}
