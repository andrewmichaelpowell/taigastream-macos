//  Taiga Stream (macOS)
//  github.com/andrewmichaelpowell

import Foundation
import SwiftUI

struct StreamOptionsSheet: View {
	let index: Int
	@Binding var isPresented: Bool
	@Binding var showingSearch: Bool
	@Binding var showingManualEntry: Bool
	@Binding var manualUrl: String
	@Binding var manualName: String
	@EnvironmentObject var streamInfo: StreamInfo
	@State private var confirmingClear = false

	var station: RadioStation { streamInfo.station(at: index) }

	private var stationName: String {
		let trimmed = station.name.trimmingCharacters(in: .whitespaces)
		return trimmed.isEmpty
			? String(localized: "Stream \(index + 1)") : trimmed
	}

	var body: some View {
		VStack(spacing: 0) {
			VStack(spacing: 8) {
				optionButton("Search") {
					isPresented = false
					DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
						showingSearch = true
					}
				}
				optionButton("Enter URL") {
					manualUrl = station.url
					manualName = station.name
					isPresented = false
					DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
						showingManualEntry = true
					}
				}
				if !station.url.isEmpty {
					optionButton("Clear", role: .destructive) {
						confirmingClear = true
					}
				}
				optionButton("Cancel") {
					isPresented = false
				}
			}
			.padding()
			.safeAreaInset(edge: .top, spacing: 0) {
				SheetTitle(Text("Stream \(index + 1)"))
			}
		}
		.frame(width: 320)
		.alert("Clear \(stationName)?", isPresented: $confirmingClear) {
			Button("Clear", role: .destructive) {
				streamInfo.clearStation(at: index)
				isPresented = false
			}
			Button("Cancel", role: .cancel) {}
		}
	}

	@ViewBuilder
	private func optionButton(
		_ title: LocalizedStringResource,
		role: ButtonRole? = nil,
		action: @escaping () -> Void
	) -> some View {
		Button(action: action) {
			HStack {
				Spacer()
				Text(title)
					.bold()
					.foregroundColor(
						role == .destructive ? .red : .primary
					)
				Spacer()
			}
			.padding()
			.sheetButtonGlass()
		}
		.buttonStyle(.plain)
	}
}
