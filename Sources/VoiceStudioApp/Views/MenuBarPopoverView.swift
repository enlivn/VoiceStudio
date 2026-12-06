import AppKit
import CoreAudio
import SwiftUI
import VoiceStudioCore

struct MenuBarPopoverView: View {
    @ObservedObject var vm: StudioViewModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle()
                    .fill(vm.isEngineRunning ? StudioTheme.accentEmerald : .gray)
                    .frame(width: 8, height: 8)
                Text("VoiceStudio")
                    .font(.system(size: 13, weight: .bold))
                Spacer()
                Button(vm.isEngineRunning ? "Stop" : "Start") {
                    vm.toggleEngine()
                }
                .controlSize(.small)
            }

            HStack(spacing: 6) {
                Button {
                    vm.isMuted.toggle()
                } label: {
                    Label(vm.isMuted ? "Muted" : "Mute", systemImage: vm.isMuted ? "mic.slash.fill" : "mic.fill")
                        .frame(maxWidth: .infinity)
                }
                .tint(vm.isMuted ? .red : nil)

                Button {
                    vm.echoCancellationEnabled.toggle()
                } label: {
                    Label(vm.echoCancellationEnabled ? "AEC On" : "AEC Off", systemImage: "person.wave.2.fill")
                        .frame(maxWidth: .infinity)
                }
                .tint(vm.echoCancellationEnabled ? .green : nil)

                Button {
                    vm.isBypassed.toggle()
                } label: {
                    Label(vm.isBypassed ? "Bypass" : "FX On", systemImage: "waveform")
                        .frame(maxWidth: .infinity)
                }
            }
            .controlSize(.small)

            VStack(spacing: 6) {
                fullWidthMenuRow(
                    title: "Input",
                    value: vm.inputDevices.first(where: { $0.id == vm.selectedInputID })?.name ?? "None"
                ) {
                    ForEach(vm.inputDevices) { d in
                        Button {
                            vm.userChangedInputDevice(d.id)
                        } label: {
                            if d.id == vm.selectedInputID {
                                Label(d.name, systemImage: "checkmark")
                            } else {
                                Text(d.name)
                            }
                        }
                    }
                }

                fullWidthMenuRow(
                    title: "Output",
                    value: vm.outputDevices.first(where: { $0.id == vm.selectedOutputID })?.name ?? "None"
                ) {
                    ForEach(vm.outputDevices) { d in
                        Button {
                            vm.userChangedOutputDevice(d.id)
                        } label: {
                            if d.id == vm.selectedOutputID {
                                Label(d.name, systemImage: "checkmark")
                            } else {
                                Text(d.name)
                            }
                        }
                    }
                }

                fullWidthMenuRow(
                    title: "Preset",
                    value: vm.profile.name
                ) {
                    ForEach(vm.allPresets) { p in
                        Button {
                            vm.selectPreset(p)
                        } label: {
                            if p.id == vm.profile.id {
                                Label(p.name, systemImage: "checkmark")
                            } else {
                                Text(p.name)
                            }
                        }
                    }
                }
            }

            Divider()

            VStack(spacing: 8) {
                quickSlider("Depth", value: $vm.profile.pitchCents, range: -250...150, text: vm.profile.semitonesFormatted)
                quickSlider("Warmth", value: $vm.profile.chestWarmthDb, range: -3...9, text: String(format: "%+.1f dB", vm.profile.chestWarmthDb))
                quickSlider("Crisp", value: $vm.profile.presenceDb, range: -3...9, text: String(format: "%+.1f dB", vm.profile.presenceDb))
                quickSlider("Air", value: $vm.profile.airDb, range: -3...10, text: String(format: "%+.1f dB", vm.profile.airDb))
            }

            Divider()

            HStack {
                Button("Open Full Studio Rack") {
                    NSApp.setActivationPolicy(.regular)
                    NSApp.activate(ignoringOtherApps: true)
                    openWindow(id: "studio-main")
                }
                .controlSize(.small)

                Spacer()

                Button("Quit") {
                    vm.stopEngine()
                    NSApp.terminate(nil)
                }
                .controlSize(.small)
            }
        }
        .padding(14)
        .frame(width: 290)
    }

    private func fullWidthMenuRow<Content: View>(
        title: String,
        value: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 44, alignment: .leading)
            Menu {
                content()
            } label: {
                HStack(spacing: 4) {
                    Text(value)
                        .font(.system(size: 11.5))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .frame(maxWidth: .infinity)
        }
    }

    private func quickSlider(_ label: String, value: Binding<Float>, range: ClosedRange<Float>, text: String) -> some View {
        VStack(spacing: 2) {
            HStack {
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                Spacer()
                Text(text)
                    .font(.system(size: 10.5, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
            Slider(value: value, in: range)
                .controlSize(.mini)
        }
    }
}
