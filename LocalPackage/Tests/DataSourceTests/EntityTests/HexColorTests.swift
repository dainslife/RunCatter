import Testing

@testable import DataSource

struct HexColorTests {
    @Test
    func init_parses_components_with_hash_prefix() throws {
        let color = try #require(HexColor("#FF3B30"))
        #expect(color == HexColor(red: 1.0, green: 59.0 / 255.0, blue: 48.0 / 255.0))
    }

    @Test
    func init_accepts_value_without_hash_prefix() {
        #expect(HexColor("00FF00") == HexColor(red: 0.0, green: 1.0, blue: 0.0))
    }

    @Test
    func init_returns_nil_for_invalid_input() {
        #expect(HexColor("#12345") == nil)
        #expect(HexColor("#GGHHII") == nil)
        #expect(HexColor("") == nil)
    }

    @Test
    func string_formats_uppercase_hex_with_hash_prefix() {
        #expect(HexColor(red: 1.0, green: 59.0 / 255.0, blue: 48.0 / 255.0).string == "#FF3B30")
        #expect(HexColor(red: 0.0, green: 0.0, blue: 0.0).string == "#000000")
    }

    @Test
    func string_round_trips_through_init() throws {
        for value in ["#34C759", "#FF3B30", "#0A84FF", "#FFFFFF"] {
            #expect(try #require(HexColor(value)).string == value)
        }
    }

    @Test
    func init_ignores_surrounding_whitespace() {
        #expect(HexColor(" #00FF00 ") == HexColor(red: 0.0, green: 1.0, blue: 0.0))
    }

    @Test
    func string_clamps_components_outside_the_srgb_range() {
        #expect(HexColor(red: 1.2, green: -0.1, blue: 0.5).string == "#FF0080")
    }

    @Test
    func string_maps_non_finite_components_to_zero() {
        #expect(HexColor(red: .nan, green: .infinity, blue: 1.0).string == "#0000FF")
    }
}
