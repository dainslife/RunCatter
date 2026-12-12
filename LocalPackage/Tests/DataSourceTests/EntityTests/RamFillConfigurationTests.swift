import Foundation
import Testing

@testable import DataSource

struct RamFillConfigurationTests {
    @Test
    func default_configuration_uses_fifty_eighty_thresholds_with_green_and_red() {
        #expect(RamFillConfiguration.default == RamFillConfiguration(
            lowThreshold: 50,
            highThreshold: 80,
            lowColorHex: "#34C759",
            normalColorHex: nil,
            highColorHex: "#FF3B30"
        ))
    }

    @Test
    func decode_matches_encoded_configuration() throws {
        let configuration = RamFillConfiguration(
            lowThreshold: 40,
            highThreshold: 90,
            lowColorHex: nil,
            normalColorHex: "#00FF00",
            highColorHex: nil
        )
        let data = try JSONEncoder().encode(configuration)
        #expect(try JSONDecoder().decode(RamFillConfiguration.self, from: data) == configuration)
    }

    @Test
    func decode_without_isVisible_defaults_to_visible() throws {
        let data = Data(####"{"lowThreshold":50,"highThreshold":80,"lowColorHex":"#34C759","highColorHex":"#FF3B30"}"####.utf8)
        #expect(try JSONDecoder().decode(RamFillConfiguration.self, from: data).isVisible == true)
    }

    @Test
    func fillLevel_quantizes_memory_usage_in_five_percent_steps() {
        let configuration = RamFillConfiguration.default
        #expect(configuration.fillLevel(usagePercentage: nil) == 0)
        #expect(configuration.fillLevel(usagePercentage: 4.9) == 0)
        #expect(configuration.fillLevel(usagePercentage: 5.0) == 1)
        #expect(configuration.fillLevel(usagePercentage: 50.0) == 10)
        #expect(configuration.fillLevel(usagePercentage: 99.9) == 19)
        #expect(configuration.fillLevel(usagePercentage: 100.0) == 20)
        #expect(configuration.fillLevel(usagePercentage: 120.0) == 20)
    }

    @Test
    func fillLevel_maps_fifty_to_hundred_range_when_focused_on_overload() {
        var configuration = RamFillConfiguration.default
        configuration.showsOverloadOnly = true
        #expect(configuration.fillLevel(usagePercentage: nil) == 0)
        #expect(configuration.fillLevel(usagePercentage: 49.9) == 0)
        #expect(configuration.fillLevel(usagePercentage: 50.0) == 0)
        #expect(configuration.fillLevel(usagePercentage: 75.0) == 10)
        #expect(configuration.fillLevel(usagePercentage: 99.9) == 19)
        #expect(configuration.fillLevel(usagePercentage: 100.0) == 20)
        #expect(configuration.fillLevel(usagePercentage: 120.0) == 20)
    }

    @Test
    func zone_is_low_at_or_below_low_threshold_and_high_from_high_threshold() {
        let configuration = RamFillConfiguration.default
        #expect(configuration.zone(usagePercentage: nil) == .normal)
        #expect(configuration.zone(usagePercentage: 0.0) == .low)
        #expect(configuration.zone(usagePercentage: 50.0) == .low)
        #expect(configuration.zone(usagePercentage: 50.1) == .normal)
        #expect(configuration.zone(usagePercentage: 79.9) == .normal)
        #expect(configuration.zone(usagePercentage: 80.0) == .high)
        #expect(configuration.zone(usagePercentage: 100.0) == .high)
    }
}
