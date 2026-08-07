import SwiftUI

struct ComposerView: View {
    let controller: FlightController
    let watcher: CalendarWatcher
    let dismiss: () -> Void

    @AppStorage("announceMeetings") private var announceMeetings = false
    @AppStorage("message") private var message = ""
    @AppStorage("style") private var styleRaw = PlaneStyle.classic.rawValue
    @AppStorage("sound") private var sound = false
    @AppStorage("allScreens") private var allScreens = true

    @FocusState private var messageFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Toggle("Announce meetings 5 minutes before", isOn: $announceMeetings)
                .toggleStyle(.switch)
                .controlSize(.small)
                .onChange(of: announceMeetings) { _, enabled in
                    if enabled {
                        Task {
                            if await !watcher.enable() {
                                announceMeetings = false
                            }
                        }
                    } else {
                        watcher.disable()
                    }
                }

            Divider()

            TextField("Or fly anything…", text: $message)
                .textFieldStyle(.roundedBorder)
                .focused($messageFocused)
                .onSubmit(fly)

            Picker("Plane", selection: $styleRaw) {
                ForEach(PlaneStyle.allCases, id: \.rawValue) { style in
                    Text(style.label).tag(style.rawValue)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            VStack(alignment: .leading, spacing: 8) {
                Toggle("Engine sound", isOn: $sound)
                Toggle("All displays", isOn: $allScreens)
            }
            .toggleStyle(.checkbox)

            HStack {
                Button("Quit") {
                    NSApp.terminate(nil)
                }
                Spacer()
                if controller.isFlying {
                    Button("Land") {
                        controller.stop()
                    }
                }
                Button("Fly") {
                    fly()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
                .disabled(message.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(16)
        .frame(width: 300)
        .task {
            messageFocused = true
        }
    }

    private func fly() {
        let trimmed = message.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        var configuration = FlybyConfiguration.fromDefaults()
        configuration.message = trimmed
        configuration.loops = false
        controller.start(configuration)
        dismiss()
    }
}
