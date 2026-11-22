import CoreAudio
import Foundation

public struct AudioDeviceInfo: Identifiable, Equatable, Hashable, Sendable {
    public let id: AudioDeviceID
    public let uid: String
    public let name: String
    public let manufacturer: String
    public let inputChannels: Int
    public let outputChannels: Int
    public let sampleRate: Double
    public let isVirtual: Bool
    public let transportType: UInt32

    public init(
        id: AudioDeviceID,
        uid: String,
        name: String,
        manufacturer: String,
        inputChannels: Int,
        outputChannels: Int,
        sampleRate: Double,
        isVirtual: Bool,
        transportType: UInt32 = 0
    ) {
        self.id = id
        self.uid = uid
        self.name = name
        self.manufacturer = manufacturer
        self.inputChannels = inputChannels
        self.outputChannels = outputChannels
        self.sampleRate = sampleRate
        self.isVirtual = isVirtual
        self.transportType = transportType
    }

    public var isBlackHole: Bool {
        name.localizedCaseInsensitiveContains("BlackHole") ||
        uid.localizedCaseInsensitiveContains("BlackHole")
    }

    public var isAppLoopbackVirtualDevice: Bool {
        name.localizedCaseInsensitiveContains("Microsoft Teams") ||
        uid.localizedCaseInsensitiveContains("MSTeams") ||
        name.localizedCaseInsensitiveContains("ZoomAudioDevice") ||
        uid.localizedCaseInsensitiveContains("ZoomAudio") ||
        name.localizedCaseInsensitiveContains("Steam Streaming")
    }

    public var isLikelyHeadphones: Bool {
        let headphoneWords = ["Headphone", "Headset", "AirPods", "EarPods", "Earbuds", "Beats", "Buds", "WH-", "WF-", "QC", "Bose"]
        if headphoneWords.contains(where: { name.localizedCaseInsensitiveContains($0) || uid.localizedCaseInsensitiveContains($0) }) {
            return true
        }
        if transportType == kAudioDeviceTransportTypeBluetooth || transportType == kAudioDeviceTransportTypeBluetoothLE {
            return !name.localizedCaseInsensitiveContains("Speaker")
        }
        return false
    }

    /// True when the output plays into open room air (built-in laptop speakers, HDMI/DisplayPort monitors, AirPlay),
    /// where live mic monitoring would cause delayed self-echo and acoustic feedback.
    public var isOpenSpeaker: Bool {
        guard outputChannels > 0, !isBlackHole, !isAppLoopbackVirtualDevice else { return false }
        if isLikelyHeadphones { return false }
        if name.localizedCaseInsensitiveContains("Speaker") || uid.localizedCaseInsensitiveContains("Speaker") {
            return true
        }
        if transportType == kAudioDeviceTransportTypeHDMI ||
           transportType == kAudioDeviceTransportTypeDisplayPort ||
           transportType == kAudioDeviceTransportTypeAirPlay ||
           transportType == kAudioDeviceTransportTypeBuiltIn {
            return true
        }
        return false
    }

    public var isExternalPhysicalMic: Bool {
        inputChannels > 0 &&
        !isVirtual &&
        !isBlackHole &&
        !isAppLoopbackVirtualDevice &&
        !name.localizedCaseInsensitiveContains("MacBook") &&
        !name.localizedCaseInsensitiveContains("iPhone")
    }
}
